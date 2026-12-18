#!/usr/bin/env nu

use std/assert

# Verify the actual desktop entries in both Home Manager modes preserve the
# package's metadata and file placeholders while selecting Fcitx alone.
def main [] {
    let fixtures = (
        ^nix build --no-update-lock-file --no-link --print-out-paths .#wps-desktop-entry-fixtures
        | str trim
    )
    let executables = open ($fixtures | path join executables.json)
    for entry in [
        {name: "wps-office-wps.desktop", argument: "%U"}
        {name: "wps-office-prometheus.desktop", argument: "%F"}
    ] {
        let original = open --raw ($fixtures | path join upstream $entry.name)
        let old_exec = $"Exec=wps ($entry.argument)"
        assert equal (
            $original
            | lines
            | where {|line| $line == $old_exec }
            | length
        ) 1
        let expected = (
            $original
            | str replace $old_exec $"Exec=($executables.env) QT_IM_MODULE=fcitx ($executables.wps) ($entry.argument)"
        )
        for mode in [standalone integrated] {
            let actual = open --raw ($fixtures | path join $mode $entry.name)
            assert equal $actual $expected $"($mode)/($entry.name) changed more than the WPS Fcitx launch command"
        }
    }
}
