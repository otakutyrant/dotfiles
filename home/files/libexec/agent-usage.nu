#!@nu@ --no-config-file

def quotas [] {
    let plugins = try { open "@registry@" } catch { return [] }
    let plugin = (
        $plugins
        | where {|entry| $entry.plugin_id == "usagebar" and $entry.enabled }
        | first
    )
    let binary = $plugin.plugin_root | path join bin/usagebar
    let result = (with-env {KIMI_CODE_HOME: "@kimiHome@", GROK_HOME: "@grokHome@"} {
        ^$binary --config-dir "@usageConfig@" collect --all --quotas-only --format v1 --panes '[]' | complete
    })
    if $result.exit_code != 0 { return [] }
    let snapshot = $result.stdout | from json
    if $snapshot.version == 1 { $snapshot.providers } else { [] }
}

# The collector reports epoch seconds in UTC; show the reset in local time.
def reset-at [seconds: int] {
    $seconds * (1sec | into int) | into datetime | date to-timezone local | format date '%F %T %Z'
}

def quota-window [windows: list<any>, minutes: int] {
    let window = $windows | where windowMinutes == $minutes | first
    let reset = if $window.resetsAt? != null {
        $" · resets (reset-at $window.resetsAt)"
    } else { "" }
    $"($window.usedPercentage)% used · ($window.remainingPercent)% remaining($reset)"
}

def describe [providers: list<any>, family: string] {
    let selected = $providers | where family == $family
    if ($selected | is-empty) {
        return [
            {
                Agent: $family
                "5-hour quota": "Unavailable"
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
            $"($window.tag) ($window.remainingPercent)% remaining ($window.resetIn)"
        } | str join " · "
        {
            Agent: $family
            "5-hour quota": (try { quota-window $windows 300 } catch { "Unavailable" })
            "Weekly quota": (try { quota-window $windows 10080 } catch { "Unavailable" })
            Details: ([$details $other] | where {|value| $value != "" } | str join " · ")
        }
    }
}

def main [--usages] {
    if not $usages {
        error make {msg: "Run agent --usages"}
    }
    let providers = try { quotas } catch { [] }
    let rows = [
        ...(describe $providers codex)
        ...(describe $providers kimi)
        {
            Agent: deepseek
            "5-hour quota": "Not published"
            "Weekly quota": "Not published"
            Details: "OpenCode Console · DeepSeek V4.1 Flash Free"
        }
        ...(describe $providers grok)
        {
            Agent: gemini
            "5-hour quota": "Not published"
            "Weekly quota": "Not published"
            Details: "Gemini API usage and rate limits are per project · Google AI Studio"
        }
    ]
    $rows | each {|row|
        [
            $row.Agent
            $"  5-hour quota  ($row.'5-hour quota')"
            $"  Weekly quota  ($row.'Weekly quota')"
            $"  ($row.Details)"
        ] | str join (char newline)
    } | str join ((char newline) + (char newline))
}
