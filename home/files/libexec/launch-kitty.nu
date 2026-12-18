# Open a Herdr client in the first Kitty window of this Sway session.

def has-kitty-window []: record -> bool {
    let node = $in
    let app = $node.app_id? | default $node.window_properties?.class?
    if $app in [kitty Kitty] {
        return true
    }

    $node.nodes?
    | default []
    | append ($node.floating_nodes? | default [])
    | any {|child| $child | has-kitty-window }
}

def kitty-is-open []: nothing -> bool {
    let result = (^"@swaymsg@" --raw --type get_tree | complete)
    if $result.exit_code != 0 {
        error make {
            msg: "Could not read the Sway window tree"
            help: ($result.stderr | str trim)
        }
    }
    try {
        $result.stdout | from json | has-kitty-window
    } catch {
        error make {msg: "Sway returned an invalid window tree."}
    }
}

def main []: nothing -> nothing {
    if (kitty-is-open) {
        ^"@swaymsg@" --quiet exec "@kitty@" | ignore
        return
    }

    ^"@swaymsg@" --quiet exec "@kitty@ -- @herdr@" | ignore
    # KNOWLEDGE: Sway starts the child asynchronously. Keep the launch lock
    # until IPC sees the new window so repeated presses agree on which window
    # is first.
    for _ in 1..50 {
        if (kitty-is-open) {
            return
        }
        sleep 100ms
    }
    print --stderr "Kitty did not register a window with Sway after launch."
    exit 1
}
