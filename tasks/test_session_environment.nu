#!/usr/bin/env nu

use std/assert

# Run the real generated startup file in a clean inherited environment.
def test-startup [fixtures: path, directory: path]: nothing -> nothing {
    let mode = $fixtures | path basename
    let generated = $fixtures | path join env.nu
    let expected = open ($fixtures | path join expected.json)
    let inherited = $directory | path join .nix-profile share
    let empty_config = $directory | path join empty.nu
    let nvim = $fixtures | path dirname | path join nvim
    let executable = which nu | get 0.path
    let path = $env.PATH | str join (char esep)
    let commands = r#'
        let actual = $env | select XDG_CONFIG_HOME XDG_CACHE_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_DATA_DIRS XCURSOR_PATH XCURSOR_THEME XCURSOR_SIZE
        let inherited = $env.FIXTURE_SHARE | path join nvim/site/session-environment-fixture
        let lookup = ("lua if vim.fn.globpath(vim.o.runtimepath, 'session-environment-fixture') ~= " + ($inherited | to json --raw) + " then vim.cmd.cquit() end")
        let result = with-env {
            XDG_CONFIG_HOME: ($env.HOME | path join config)
            XDG_CACHE_HOME: ($env.HOME | path join cache)
            XDG_DATA_HOME: ($env.HOME | path join data)
            XDG_STATE_HOME: ($env.HOME | path join state)
        } {
            ^$env.FIXTURE_NVIM --headless -u NONE -i NONE -n --cmd $lookup +qa | complete
        }
        if $result.exit_code != 0 or ($result.stderr | str contains "E79:") or ($result.stderr | str contains "Error detected") {
            error make {msg: $"Neovim runtime lookup failed, exit code ($result.exit_code): ($result.stderr)"}
        }
        let warm = (^$env.FIXTURE_NU --env-config $env.FIXTURE_ENV --config $env.FIXTURE_CONFIG --no-history -c "$env | select XDG_CONFIG_HOME XDG_CACHE_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_DATA_DIRS XCURSOR_PATH XCURSOR_THEME XCURSOR_SIZE | to json --raw" | from json)
        {cold: $actual, warm: $warm} | to json --raw
    '#
    let output = (
        ^env -i $"HOME=($directory)" $"PATH=($path)" $"XDG_DATA_DIRS=($inherited)" $"FIXTURE_SHARE=($inherited)" $"FIXTURE_NVIM=($nvim)" $"FIXTURE_NU=($executable)" $"FIXTURE_ENV=($generated)" $"FIXTURE_CONFIG=($empty_config)" $executable --env-config $generated --config $empty_config --no-history -c $commands
        | complete
    )
    assert equal $output.exit_code 0 $output.stderr
    let result = $output.stdout | from json
    assert equal ($result.cold | reject XDG_DATA_DIRS XCURSOR_PATH) ($expected | reject XCURSOR_PATH)
    let cursor_paths = $expected.XCURSOR_PATH | split row (char esep)
    assert equal (
        $result.cold.XCURSOR_PATH
        | split row (char esep)
        | take ($cursor_paths | length)
    ) $cursor_paths
    let data_dirs = $result.cold.XDG_DATA_DIRS | split row (char esep)
    assert ($inherited in $data_dirs) $"($mode) lost the inherited data directory"
    assert (not ($result.cold.XDG_DATA_DIRS | str contains '${')) $"($mode) imported unexpanded POSIX syntax"
    assert equal $result.warm $result.cold $"($mode) nested startup changed the XDG environment"

    let cursor = $expected | select XCURSOR_PATH XCURSOR_THEME XCURSOR_SIZE
    assert equal (open ($fixtures | path join systemd-cursor.json)) $cursor
    let desktop = open --raw ($fixtures | path join desktop-environment.sh) | lines | each {|line| $line | str trim }
    for value in ($cursor | transpose name value) {
        assert ($"export ($value.name)=($value.value)" in $desktop) $"($mode) desktop login did not publish ($value.name)"
    }
    let default_theme = open --raw ($fixtures | path join icons default index.theme) | lines
    assert ($"Inherits=($cursor.XCURSOR_THEME)" in $default_theme)
    assert (
        $fixtures
        | path join icons $cursor.XCURSOR_THEME cursors left_ptr
        | path exists
    )
    with-env {XCURSOR_PATH: ($fixtures | path join icons)} {
        ^python3 -B tasks/test_cursor_theme.py ($fixtures | path dirname | path join libXcursor.so) $cursor.XCURSOR_THEME $cursor.XCURSOR_SIZE
    }
}

def main [] {
    let fixtures = (
        ^nix build --no-update-lock-file --no-link --print-out-paths .#session-environment-fixtures
        | str trim
    )
    let directory = (^mktemp --directory | str trim)
    try {
        '' | save ($directory | path join empty.nu)
        let runtime = $directory | path join .nix-profile share nvim site
        mkdir $runtime
        '' | save ($runtime | path join session-environment-fixture)
        for mode in [standalone integrated] {
            test-startup ($fixtures | path join $mode) $directory
        }
    } catch {|failure|
        ^rm -r -- $directory
        error make {msg: $failure.msg}
    }
    ^rm -r -- $directory
}
