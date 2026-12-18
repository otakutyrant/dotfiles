#!/usr/bin/env nu

def visible-window-boxes [node: record, is_floating: bool = false]: nothing -> list<record<floating: bool, geometry: string>> {

    # KNOWLEDGE: WaySip's region input is ordered by selection priority: it
    # selects the first rectangle containing the pointer.
    # https://github.com/waycrate/waysip/blob/b234585439de04d762ad93018088629f91bdb665/libwaysip/src/dispatch.rs#L418-L429
    # Sway raises a floating container by moving it to the end of its
    # floating list, so visit that list from frontmost to backmost.
    # https://github.com/swaywm/sway/blob/88869399f421d9180dd8b6ed0b5a1f4a3585d252/sway/tree/container.c#L1625-L1637
    let floating = try {
        $node.floating_nodes | reverse
    } catch {
        []
    }
    let tiled = try { $node.nodes } catch { [] }
    let own = try {
        if $node.visible and $node.pid != null and $node.rect.width > 0 and $node.rect.height > 0 {
            [
                {
                    floating: $is_floating
                    geometry: $"($node.rect.x),($node.rect.y) ($node.rect.width)x($node.rect.height)"
                }
            ]
        } else {
            []
        }
    } catch {
        []
    }

    let floating_boxes = $floating | reduce --fold [] {|child, boxes| $boxes | append (visible-window-boxes $child true) }
    $tiled | reduce --fold ($own | append $floating_boxes) {|child, boxes| $boxes | append (visible-window-boxes $child $is_floating) }
}

def main [
    --delay: duration = 0sec # Wait before opening the region selector.
    --full-screen (-f) # Capture all connected outputs without opening a selector.
    --window (-w) # Select one of Sway's visible windows.
] {
    if $delay > 0sec {
        sleep $delay
    }

    let picture_dir = try {
        ^xdg-user-dir PICTURES
    } catch {
        $env.HOME | path join Pictures
    }
    let dir = $env.XDG_SCREENSHOT_DIR? | default ($picture_dir | path join Screenshots)
    mkdir $dir | ignore
    let file = $dir | path join $"(date now | format date '%Y-%m-%d_%H-%M-%S').png"
    if $full_screen {
        # KNOWLEDGE: Wayshot's actionable notification forks a listener that
        # retains Nushell's stdout pipe, so keep this wrapper's capture
        # noninteractive.
        ^wayshot --silent $file
    } else {
        let geometry = try {
            if $window {
                let tree = ^swaymsg -t get_tree -r | from json
                let regions = visible-window-boxes $tree
                # DECLARATION: Floating regions precede tiled ones, even
                # across output workspaces, while retaining Sway's order
                # within each list.
                let boxes = $regions
                | where floating
                | append ($regions | where not floating)
                | get geometry
                if ($boxes | is-empty) {
                    exit 0
                }
                $boxes | str join (char newline) | ^waysip -r
            } else {
                # EXPLANATION: Combined mode captures an output with one
                # click or an arbitrary region by dragging.
                ^waysip -d -o
            }
        } catch {
            exit 0
        }
        try {
            # KNOWLEDGE: Wayshot 1.7 uses -G for a supplied geometry; -g now
            # opens its interactive selector and would ignore WaySip's chosen
            # region.
            ^wayshot --silent $file -G $geometry
        } catch {
            exit 0
        }
    }
    # KNOWLEDGE: Pipe the PNG bytes; Nushell treats `< $file` as literal
    # arguments.
    open --raw $file | ^wl-copy --type image/png
}
