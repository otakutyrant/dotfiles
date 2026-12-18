# Exercise retired desktop workarounds through their actual interfaces.
use std/assert

def checked [result: record, operation: string] {
    if $result.exit_code != 0 {
        error make {msg: $"($operation) failed: ($result.stdout) ($result.stderr)"}
    }
    $result.stdout
}

def eval-config [attribute: string, projection: string] {
    checked (
        ^nix eval --no-update-lock-file --json $attribute --apply $projection
        | complete
    ) $attribute
    | from json
}

# Check actual NixOS portal routing and the service's picker discovery.
def "main config" [] {
    let config = eval-config '.#nixosConfigurations.nixos.config' 'c: {
      inherit (c.xdg.portal.config) sway;
      picker = c.xdg.portal.wlr.settings.screencast;
      pickerPath = c.systemd.user.services.xdg-desktop-portal-wlr.path;
      pickerOutputs = map (p: p.drvPath + "^" + p.outputName) c.systemd.user.services.xdg-desktop-portal-wlr.path;
    }'
    assert equal ($config.sway | get 'org.freedesktop.impl.portal.ScreenCast') wlr
    assert equal ($config.sway | get 'org.freedesktop.impl.portal.Screenshot') wlr
    assert equal $config.picker.chooser_type dmenu
    let picker = $config.picker.chooser_cmd | split row ' ' | first
    checked (
        ^nix build --no-update-lock-file --no-link ...$config.pickerOutputs
        | complete
    ) 'Portal service PATH build' | ignore
    # Resolve the configured executable against the service's own PATH.
    let resolved = if ($picker | path type) == file {
        [$picker]
    } else {
        $config.pickerPath | each {|package| $package | path join bin $picker } | where {|path| $path | path exists }
    }
    assert (($resolved | length) > 0) 'The ScreenCast picker is absent from the service PATH'

    let standalone_obs = eval-config '.#homeConfigurations.otakutyrant' 'h: {
      selected = h.config.programs.obs-studio.package.outPath;
      native = h.pkgs.obs-studio.outPath;
    }'
    let integrated_obs = eval-config '.#nixosConfigurations.nixos' 'n: {
      selected = n.config.home-manager.users.otakutyrant.programs.obs-studio.package.outPath;
      native = n.pkgs.obs-studio.outPath;
    }'
    assert equal $standalone_obs.selected $standalone_obs.native
    assert equal $integrated_obs.selected $integrated_obs.native
}

# Check that desktop consumers find the installed magnet-handler entry even with a stale user cache.
def "main mime" [] {
    let profile = checked (
        ^nix build --no-update-lock-file --no-link --print-out-paths '.#homeConfigurations.otakutyrant.config.home.path'
        | complete
    ) 'Home Manager profile build' | str trim
    checked (
        ^nix build --no-update-lock-file --no-link '.#homeConfigurations.otakutyrant.pkgs.glib.bin'
        | complete
    ) 'GIO build' | ignore
    let glib = eval-config '.#homeConfigurations.otakutyrant' 'h: h.pkgs.glib.bin.outPath'
    let gio = $glib | path join bin gio
    let directory = ^mktemp --directory | str trim
    try {
        let applications = $directory | path join data applications
        let config = $directory | path join config
        mkdir $applications $config
        '[MIME Cache]' | save ($applications | path join 'mimeinfo.cache')
        cp home/files/config/mimeapps.list ($config | path join 'mimeapps.list')
        let output = with-env {
            HOME: $directory
            XDG_DATA_HOME: ($directory | path join data)
            XDG_DATA_DIRS: ($profile | path join share)
            XDG_CONFIG_HOME: $config
            XDG_CONFIG_DIRS: ($directory | path join empty-config)
            LC_ALL: C
        } {
            checked (^$gio mime 'x-scheme-handler/magnet' | complete) 'GIO scheme lookup'
        }
        assert (
            $output
            | str contains 'Default application for “x-scheme-handler/magnet”: rqbit.desktop'
        ) $output
    } catch {|failure|
        rm --recursive $directory
        error make {msg: $failure.msg}
    }
    rm --recursive $directory
}

# Exercise the real screenshot wrapper through deterministic compositor and capture fixtures.
def "main screenshot" [] {
    let directory = ^mktemp --directory | str trim
    try {
        let commands = $directory | path join bin
        mkdir $commands
        let interpreter = which nu | first | get path
        let shebang = $"#!($interpreter) --no-config-file\n"
        let fixture = {
            nodes: [
                {
                    nodes: [
                        {
                            visible: true
                            pid: 1
                            rect: {
                                x: 0
                                y: 0
                                width: 800
                                height: 600
                            }
                        }
                    ]
                }
                {
                    floating_nodes: [
                        {
                            visible: true
                            pid: 2
                            rect: {
                                x: 10
                                y: 10
                                width: 200
                                height: 200
                            }
                        }
                        {
                            nodes: [
                                {
                                    visible: true
                                    pid: 3
                                    rect: {
                                        x: 20
                                        y: 20
                                        width: 200
                                        height: 200
                                    }
                                }
                            ]
                        }
                        {
                            visible: false
                            pid: 4
                            rect: {
                                x: 30
                                y: 30
                                width: 200
                                height: 200
                            }
                        }
                    ]
                }
            ]
        }
        $fixture | to json | save ($directory | path join tree.json)
        let fixture_commands = {
            swaymsg: 'def --wrapped main [...args: string] { open --raw ($env.DESKTOP_TEST_DIR | path join tree.json) | print }'
            waysip: 'def --wrapped main [...args: string] { open --raw /dev/stdin | save ($env.DESKTOP_TEST_DIR | path join regions); print "20,20 200x200" }'
            wayshot: 'def --wrapped main [...args: string] { $args | to json | save ($env.DESKTOP_TEST_DIR | path join capture.json); "fixture-image" | save ($args | get 1) }'
            wl-copy: 'def --wrapped main [...args: string] { open --raw /dev/stdin | save ($env.DESKTOP_TEST_DIR | path join clipboard) }'
            xdg-user-dir: 'def main [directory: string] { print $env.DESKTOP_TEST_DIR }'
        }
        for fixture_command in ($fixture_commands | transpose name body) {
            let destination = $commands | path join $fixture_command.name
            $shebang + $fixture_command.body | save $destination
            ^chmod +x $destination
        }
        with-env { PATH: ($env.PATH | prepend $commands), DESKTOP_TEST_DIR: $directory, HOME: $directory, XDG_SCREENSHOT_DIR: ($directory | path join screenshots) } {
            checked (^nu --no-config-file home/files/libexec/screenshot_delay.nu --window | complete) 'Screenshot wrapper' | ignore
        }
        let regions = open --raw ($directory | path join regions) | lines
        assert equal $regions ['20,20 200x200' '10,10 200x200' '0,0 800x600']
        let capture = open ($directory | path join capture.json)
        assert equal ($capture | last 2) ['-G' '20,20 200x200']
        assert equal (open --raw ($directory | path join clipboard)) 'fixture-image'
    } catch {|failure|
        rm --recursive $directory
        error make {msg: $failure.msg}
    }
    rm --recursive $directory
}

# Exercise the real CSS language server in a private Neovim configuration.
def "main css" [] {
    checked (
        ^nix build --no-update-lock-file --no-link '.#homeConfigurations.otakutyrant.pkgs.neovim' '.#homeConfigurations.otakutyrant.pkgs.vscode-langservers-extracted'
        | complete
    ) 'Neovim and CSS language server build' | ignore
    let tools = eval-config '.#homeConfigurations.otakutyrant' 'h: { nvim = h.pkgs.neovim.outPath; cssls = h.pkgs.vscode-langservers-extracted.outPath; }'
    let nvim = $tools.nvim | path join bin nvim
    let cssls = $tools.cssls | path join bin vscode-css-language-server
    let directory = ^mktemp --directory | str trim
    try {
        let config = $directory | path join config nvim
        mkdir $config
        cp home/files/config/nvim/tailwind-css-data.json $config
        let fixture = $directory | path join fixture.css
        '@theme { --color-demo: red; }
@madeup { color: blue; }
.demo { invalid-property: blue; }
' | save $fixture
        with-env {
            HOME: $directory
            XDG_CONFIG_HOME: ($directory | path join config)
            XDG_STATE_HOME: ($directory | path join state)
            XDG_CACHE_HOME: ($directory | path join cache)
            XDG_DATA_HOME: ($directory | path join data)
            DOTFILES_CSS_FIXTURE: $fixture
            DOTFILES_CSSLS: $cssls
        } {
            checked (^$nvim --headless -u NONE -i NONE -l tasks/test-cssls.lua | complete) 'Tailwind CSS diagnostics' | print -n
        }
    } catch {|failure|
        rm --recursive $directory
        error make {msg: $failure.msg}
    }
    rm --recursive $directory
}

# Exercise the evaluated post-setup migration against a private PostgreSQL cluster.
def "main database" [] {
    let config = eval-config '.#nixosConfigurations.nixos.config' 'c: {
      package = c.services.postgresql.package.outPath;
      migration = c.systemd.services.postgresql-setup.postStart;
      earlyHook = c.systemd.services.postgresql.postStart;
      databases = c.services.postgresql.ensureDatabases;
      users = builtins.map (u: u.name) c.services.postgresql.ensureUsers;
    }'
    assert ('ci_development' in $config.databases and 'ci_test' in $config.databases)
    # The migration must run after database setup, not as the server's postStart.
    assert (not ($config.earlyHook | str contains 'ALTER DATABASE "ci_development"'))
    checked (
        ^nix build --no-update-lock-file --no-link '.#nixosConfigurations.nixos.config.services.postgresql.package'
        | complete
    ) 'PostgreSQL build' | ignore
    let bin = $config.package | path join bin
    let initdb = $bin | path join initdb
    let pg_ctl = $bin | path join pg_ctl
    let psql = $bin | path join psql
    let directory = ^mktemp --directory | str trim
    let data = $directory | path join data
    let socket = $directory | path join socket
    mkdir $socket
    try {
        checked (
            ^$initdb -D $data --auth=trust --username=postgres --no-locale
            | complete
        ) 'Initialize private PostgreSQL' | ignore
        checked (
            ^$pg_ctl -D $data -l ($directory | path join postgres.log) -o $"-k ($socket) -p 5432 -h ''" -w start
            | complete
        ) 'Start private PostgreSQL' | ignore
        with-env {
            PATH: ($env.PATH | prepend $bin)
            PGHOST: $socket
            PGUSER: postgres
            PGDATABASE: postgres
            PGPORT: '5432'
            HOME: $directory
            PSQLRC: /dev/null
        } {
            hide-env --ignore-errors PGSERVICE PGSERVICEFILE PGHOSTADDR PGPASSWORD PGPASSFILE PGOPTIONS PGTARGETSESSIONATTRS
            for user in $config.users {
                # Quote the names from evaluated configuration as SQL identifiers.
                let quoted = $user | str replace --all '"' '""'
                checked (^$psql -X --set ON_ERROR_STOP=1 --command $'CREATE ROLE "($quoted)"' | complete) 'Create configured role' | ignore
            }
            for database in ['ci_development' 'ci_test'] {
                checked (^$psql -X --set ON_ERROR_STOP=1 --command $'CREATE DATABASE "($database)"' | complete) 'Create project database' | ignore
            }
            let query = "SELECT datname,pg_get_userbyid(datdba) FROM pg_database WHERE datname IN ('ci_development','ci_test') ORDER BY datname"
            let before = checked (^$psql -XAt --set ON_ERROR_STOP=1 --command $query | complete) 'Read initial database ownership' | lines
            assert equal $before ['ci_development|postgres' 'ci_test|postgres']
            # Run the exact evaluated migration's commands, which are also valid Nushell.
            for _ in 1..2 {
                # nu-lint-ignore: redundant_nu_subprocess
                checked (^nu --no-config-file -c $config.migration | complete) 'Run the post-setup migration' | ignore
                let after = checked (^$psql -XAt --set ON_ERROR_STOP=1 --command $query | complete) 'Read migrated database ownership' | lines
                let owners = $after | each {|row| $row | split row '|' | last }
                assert (($owners | uniq | length) == 1 and ($owners | first) in $config.users)
            }
        }
    } catch {|failure|
        ^$pg_ctl -D $data -m immediate -w stop | complete | ignore
        rm --recursive $directory
        error make {msg: $failure.msg}
    }
    checked (^$pg_ctl -D $data -m fast -w stop | complete) 'Stop private PostgreSQL' | ignore
    rm --recursive $directory
}

def main [] {
    main config
    main mime
    main screenshot
    main css
    main database
}
