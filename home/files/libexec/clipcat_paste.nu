#!/usr/bin/env nu

# Restore a Clipcat history item and send the focused Sway client its paste shortcut.

def focused-window [node: record]: nothing -> any {
    if $node.focused {
        return $node
    }

    for child in ($node.nodes | append $node.floating_nodes) {
        let focused = focused-window $child
        if $focused != null {
            return $focused
        }
    }
    null
}

def --wrapped main [
    ...finder_args: string # Rofi arguments supplied by Clipcat in finder mode.
]: nothing -> nothing {
    let marker = $env.CLIPCAT_PASTE_SELECTION_MARKER?
    if $marker != null {
        try {
            let selection = open --raw /dev/stdin | rofi ...$finder_args -only-match | complete
            if $selection.exit_code != 0 or ($selection.stdout | is-empty) {
                exit 1
            }
            "selected" | save --append $marker
            print --no-newline $selection.stdout
        } catch {
            exit 1
        }
        return
    }

    # Clipcat can exit successfully when Rofi is cancelled. The finder records
    # an accepted selection so Escape never pastes the previous clipboard.
    let marker = mktemp --tmpdir clipcat-selection.XXXXXX
    let finder = $env.HOME | path join .local libexec clipcat_paste.nu
    let accepted = try {
        let result = with-env {CLIPCAT_PASTE_SELECTION_MARKER: $marker} {
            clipcat-menu --custom-finder-program-path $finder insert | complete
        }
        $result.exit_code == 0 and (open --raw $marker) == selected
    } catch {
        false
    }
    try { rm $marker } catch {|failure| print --stderr $failure.msg }
    if not $accepted {
        return
    }

    let tree = try {
        swaymsg -t get_tree -r | from json
    } catch {
        return
    }
    let window = focused-window $tree
    if $window == null {
        return
    }
    let is_kitty = $window.app_id? == kitty or $window.window_properties?.class? == kitty
    let shortcut = if $is_kitty {
        let types = wl-paste --list-types | lines
        let has_text = $types | any {|type| ($type | str starts-with text/) or $type in [UTF8_STRING STRING TEXT] }
        let has_image = $types | any {|type| $type | str starts-with image/ }
        # Kitty handles text through its own paste action and forwards Ctrl+V
        # to terminal applications, including Codex's image paste handler.
        if $has_text and not $has_image { "ctrl+shift+v" } else { "ctrl+v" }
    } else {
        "ctrl+v"
    }
    wdotool key --clearmodifiers $shortcut
}
