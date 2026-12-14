#!@nu@ --no-config-file

def collect-quotas [plugin: record] {
    let binary = $plugin.plugin_root | path join bin/usagebar
    let result = (with-env {KIMI_CODE_HOME: "@kimiHome@", GROK_HOME: "@grokHome@"} {
        ^$binary --config-dir "@usageConfig@" collect --all --quotas-only --format v1 --panes '[]' | complete
    })
    if $result.exit_code != 0 { return [] }
    let snapshot = $result.stdout | from json
    if $snapshot.version? == 1 { $snapshot.providers } else { [] }
}

def kimi-expired [providers: list<any>] {
    $providers | any {|provider|
        let expired = ($provider.note? | default "") | str contains "expired or unavailable"
        ($provider.family == "kimi") and ($provider.status == "needs-login") and $expired
    }
}

# The collector reads the stored access token but never refreshes it. Kimi's
# own login path refreshes an existing token through ensureFresh() and owns the
# credential lock and rotation. Put a no-op xdg-open first on PATH so a revoked
# token cannot open a browser from a quota query, and bound the call so the
# device flow cannot hold the command open. Failure stays silent; the collector
# reports the remaining state.
def refresh-kimi [] {
    try {
        with-env {KIMI_CODE_HOME: "@kimiHome@", PATH: (["@xdgShim@"] ++ $env.PATH)} {
            ^"@timeout@" 20 "@kimi@" login | complete | ignore
        }
    } catch { null }
}

def quotas [] {
    let plugins = try { open "@registry@" } catch { return [] }
    let plugin = (
        $plugins
        | where {|entry| $entry.plugin_id == "usagebar" and $entry.enabled }
        | first
    )
    let providers = (collect-quotas $plugin)
    if not (kimi-expired $providers) { return $providers }
    refresh-kimi
    let refreshed = (collect-quotas $plugin)
    if ($refreshed | is-empty) { $providers } else { $refreshed }
}

# The collector reports epoch seconds in UTC; show the reset in local time.
def reset-at [seconds: int] {
    $seconds * (1sec | into int) | into datetime | date to-timezone local | format date '%F %T %Z'
}

# The collector keeps usedPercentage fractional but rounds remainingPercent to
# an integer, so a window can read "1.85% used · 98% remaining". Derive both
# sides from the same ratio and drop trailing zeros.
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

def daily-limit [agent: string] {
    let log = try { open --raw "@opencodeLog@" } catch { return "No daily limit reported" }
    let pattern = if $agent == "deepseek" {
        "Free usage limit reached"
    } else {
        "per day limit exceeded"
    }
    let entry = $log | lines | where {|line| $line | str contains $pattern } | last
    if $entry == null { return "No daily limit reported" }
    let retry = $entry | parse -r 'Please retry in (?P<delay>[0-9hms.]+)' | get -o 0.delay
    if $retry == null {
        return "Exceeded · reset time unavailable"
    }
    let duration = $retry | parse -r '(?:(?P<hours>[0-9.]+)h)?(?:(?P<minutes>[0-9.]+)m)?(?:(?P<seconds>[0-9.]+)s)?' | first
    let seconds = (($duration.hours? | default 0 | into float) * 3600) + (($duration.minutes? | default 0 | into float) * 60) + ($duration.seconds? | default 0 | into float)
    let reset = (date now) + ($seconds * 1sec)
    let local_reset = $reset | date to-timezone local | format date '%F %T %Z'
    $"Exceeded · resets ($local_reset)"
}

def quota-window [windows: list<any>, minutes: int] {
    let window = $windows | where windowMinutes == $minutes | first
    let reset = if $window.resetsAt? != null {
        $" · resets (reset-at $window.resetsAt)"
    } else { "" }
    let used = (percent $window.usedPercentage)
    let remaining = (percent (remaining-percent $window))
    $"($used)% used · ($remaining)% remaining($reset)"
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

# Show quota windows and reset times for the configured agents.
def main [] {
    let providers = try { quotas } catch { [] }
    let rows = [
        ...(describe $providers codex)
        ...(describe $providers kimi)
        {
            Agent: deepseek
            "5-hour quota": null
            "Weekly quota": null
            "Daily quota": (daily-limit deepseek)
            Details: "OpenCode Console · DeepSeek V4.1 Flash Free"
        }
        ...(describe $providers grok false)
        {
            Agent: gemini
            "5-hour quota": null
            "Weekly quota": null
            "Daily quota": (daily-limit gemini)
            Details: "Gemini API usage and rate limits are per project · Google AI Studio"
        }
    ]
    $rows | each {|row|
        [
            $row.Agent
            (if ($row.'5-hour quota'? | default null) == null { null } else { $"  5-hour quota  ($row.'5-hour quota')" })
            (if $row.'Daily quota'? != null { $"  Daily quota  ($row.'Daily quota')" } else { null })
            $"  Weekly quota  ($row.'Weekly quota')"
            $"  ($row.Details)"
        ] | compact | str join (char newline)
    } | str join ((char newline) + (char newline))
}
