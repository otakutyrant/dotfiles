#!@nu@ --no-config-file
# Collect and render agent quota through the installed Agent Usage plugin and OpenCode state.

def collect-provider-quotas [plugin: record, family: string, config_dir: string] {
    let binary = $plugin.plugin_root | path join bin/usagebar
    let result = (with-env {KIMI_CODE_HOME: "@kimiHome@", GROK_HOME: "@grokHome@"} {
        ^$binary --config-dir $config_dir collect --all --quotas-only --format v1 --panes '[]' | complete
    })
    if $result.exit_code != 0 { return [] }
    let snapshot = $result.stdout | from json
    if $snapshot.version? == 1 {
        $snapshot.providers | where family == $family
    } else {
        []
    }
}

# Keep Kimi's credential rotation in its native CLI. If it falls back to device
# login, suppress the browser and bound the wait in this provider's worker.
def collect-kimi-quotas [plugin: record, config_dir: string]: nothing -> list<record> {
    let providers = (collect-provider-quotas $plugin kimi $config_dir)
    let expired = ($providers | any {|provider|
        let note = $provider.note?
        $provider.status == needs-login and $note != null and ($note | str starts-with "Kimi login is expired or unavailable")
    })
    if not $expired { return $providers }

    let _ = try {
        with-env {KIMI_CODE_HOME: "@kimiHome@", PATH: (["@kimiBrowserShim@"] ++ $env.PATH)} {
            ^"@timeout@" --kill-after=1s 10s "@kimi@" login | complete
        }
    }
    let retried = try { collect-provider-quotas $plugin kimi $config_dir } catch { [] }
    if ($retried | is-empty) { $providers } else { $retried }
}

# A stale Kimi credential can delay its own result. Other providers collect
# concurrently with its bounded refresh and retry.
def quotas [] {
    let plugins = try { open "@registry@" } catch { return [] }
    let plugin = (
        $plugins
        | where {|entry| $entry.plugin_id == "usagebar" and $entry.enabled }
        | first
    )
    let configs = "@providerConfigs@" | from json
    [codex kimi grok]
    | par-each {|family|
        let config_dir = $configs | get $family
        if $family == "kimi" {
            collect-kimi-quotas $plugin $config_dir
        } else {
            collect-provider-quotas $plugin $family $config_dir
        }
    }
    | flatten
}

# The collector reports epoch seconds in UTC; show the reset in local time.
def reset-at [seconds: int] {
    $seconds * (1sec | into int) | into datetime | date to-timezone local | format date '%F %T %Z'
}

# Keep fractional remaining percentages when the provider supplies them.
def percent [value: number] {
    let rounded = $value | into float | math round --precision 2
    if $rounded == ($rounded | math floor) {
        $rounded | into int
    } else {
        $rounded
    }
}

def remaining-percent [window: record] {
    if $window.usedPercentage? == null {
        $window.remainingPercent? | default 0
    } else {
        100 - $window.usedPercentage
    }
}

def quota-window [windows: list<any>, minutes: int] {
    let window = $windows | where windowMinutes == $minutes | first
    let reset = if $window.resetsAt? != null {
        $" · resets (reset-at $window.resetsAt)"
    } else { "" }
    let remaining = (percent (remaining-percent $window))
    $"($remaining)% remaining($reset)"
}

def daily-quota [agent: string] {
    if $agent == "deepseek" {
        let record = try {
            open "@opencodeDb@"
            | query db "SELECT json_extract(data, '$.time.created') AS created, json_extract(data, '$.error.retryAfterMs') AS retry FROM session_message WHERE json_extract(data, '$.model.id') = 'deepseek-v4.1-flash-free' AND json_extract(data, '$.error.retryAfterMs') IS NOT NULL ORDER BY created DESC LIMIT 1"
            | first
        } catch { null }
        if $record == null { return "No daily limit reported" }
        let reset = (($record.created + $record.retry) / 1000) | into int
        let now = (date now | into int) / (1sec | into int)
        if $reset <= $now { return "Available" }
        return $"0% remaining · resets (reset-at $reset)"
    }

    let log = try { open --raw "@opencodeLog@" } catch { return "No daily limit reported" }
    let entries = $log | lines | where {|line| $line | str contains "per day limit exceeded" }
    let entry = $entries | last
    if $entry == null { return "No daily limit reported" }
    let retry = $entry | parse -r 'Please retry in (?P<delay>[0-9hms.]+)' | get -o 0.delay
    if $retry == null { return "0% remaining · reset time unavailable" }
    let duration = $retry | parse -r '(?:(?P<hours>[0-9.]+)h)?(?:(?P<minutes>[0-9.]+)m)?(?:(?P<seconds>[0-9.]+)s)?' | first
    let seconds = (($duration.hours? | default 0 | into float) * 3600) + (($duration.minutes? | default 0 | into float) * 60) + ($duration.seconds? | default 0 | into float)
    let reset = ((((date now) + ($seconds * 1sec)) | into int) / (1sec | into int)) | into int
    $"0% remaining · resets (reset-at $reset)"
}

def provider [providers: list<any>, family: string] {
    let selected = $providers | where family == $family
    if ($selected | is-empty) {
        {
            windows: []
            status: "unavailable"
            note: "No reading from the installed Agent Usage collector"
        }
    } else {
        $selected | first
    }
}

def describe [providers: list<any>, family: string, five_hour: bool = true] {
    let selected = $providers | where family == $family
    if ($selected | is-empty) {
        return [
            {
                Agent: $family
                "5-hour quota": (if $five_hour { "Unavailable" } else { null })
                "Weekly quota": "Unavailable"
                Details: "No reading from the installed Agent Usage collector"
            }
        ]
    }
    $selected | each {|provider|
        let windows = $provider.windows? | default []
        let details = [$provider.planType? $provider.source? $provider.status? ($provider.note? | default $provider.action?)]
            | compact | where {|value| $value != "" } | str join " · "
        let other = $windows | where {|window| $window.windowMinutes not-in [300 10080] } | each {|window|
            let remaining = (percent (remaining-percent $window))
            $"($window.tag) ($remaining)% remaining ($window.resetIn)"
        } | str join " · "
        {
            Agent: $family
            "5-hour quota": (if $five_hour { try { quota-window $windows 300 } catch { "Unavailable" } } else { null })
            "Weekly quota": (try { quota-window $windows 10080 } catch { "Unavailable" })
            Details: ([$details $other] | where {|value| $value != "" } | str join " · ")
        }
    }
}

def quota-line [label: string, value: string]: nothing -> string {
    $"  ($label | fill --alignment left --width 14)($value)"
}

# Render one executable command and any quota windows supplied for it.
def render-agent [
    heading: string
    provider: record
    five_hour: bool = true
    weekly: bool = true
] {
    let windows = $provider.windows? | default []
    let details = [
        $provider.planType?
        $provider.source?
        $provider.status?
        ($provider.note? | default $provider.action?)
    ]
    | compact
    | where {|value| $value != "" }
    | str join " · "
    let five_hour_line = if $five_hour {
        quota-line "5-hour quota" (try { quota-window $windows 300 } catch { "Unavailable" })
    } else { null }
    let weekly_line = if $weekly {
        quota-line "Weekly quota" (try { quota-window $windows 10080 } catch { "Unavailable" })
    } else { null }
    [$heading $five_hour_line $weekly_line $"  ($details)"]
    | compact
    | str join (char newline)
}

# Show executable commands with the quota information each provider publishes.
def main [] {
    let providers = try { quotas } catch { [] }
    let codex = provider $providers codex
    let kimi = provider $providers kimi
    let grok = provider $providers grok
    let primary = [
        "luna (gpt-6-luna with high reasoning, cheap and paid Plus-tier quota)"
        "terra (gpt-6.1-terra with medium reasoning, paid Plus-tier quota)"
        (
            render-agent "sol (gpt-6.2-sol with medium reasoning, expensive and paid Plus-tier quota)" $codex
        )
    ] | str join (char newline)
    let others = [
        (
            render-agent "kimi (kimi-code/kimi-for-coding, free and extremely limited quota)" $kimi
        )
        (
            "deepseek (opencode/deepseek-v4.1-flash-free, free and extremely limited quota, slow)" + (char newline) + (quota-line "Daily quota" (daily-quota deepseek)) + (char newline) + "  OpenCode Console · DeepSeek V4.1 Flash Free"
        )
        (render-agent "grok (grok-4.7, paid Plus-tier quota)" $grok false)
        (
            "gemini (gemini-3.8-flash, free and extremely limited quota)" + (char newline) + (quota-line "Daily quota" (daily-quota gemini)) + (char newline) + "  Gemini API usage and rate limits are per project · Google AI Studio"
        )
    ] | str join ((char newline) + (char newline))
    $primary + (char newline) + (char newline) + $others
}
