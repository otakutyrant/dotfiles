# Exercise native OBS keyboard modifiers in a private headless Sway compositor.
use std/assert

def wait-for [probe: closure, description: string] {
    for _ in 1..120 {
        if (do $probe) { return }
        sleep 100ms
    }
    error make {msg: $description}
}

def stop-job [id: int] {
    if $id in (job list | get id) { job kill $id }
}

def stop-fixture-jobs [existing: list<int>] {
    for id in (
        job list
        | get id
        | where {|id| $id not-in $existing}
        | reverse
    ) { stop-job $id }
}

def main [] {
    let packages = [
        '.#nixosConfigurations.nixos.config.programs.sway.package'
        '.#nixosConfigurations.nixos.config.home-manager.users.otakutyrant.programs.obs-studio.package'
        '.#nixosConfigurations.nixos.pkgs.wtype'
        '.#nixosConfigurations.nixos.pkgs.dbus'
        '.#nixosConfigurations.nixos.pkgs.coreutils'
    ]
    ^nix build --no-update-lock-file --no-link ...$packages
    let paths = ^nix eval --no-update-lock-file --json '.#nixosConfigurations.nixos' --apply 'n: {
      sway = n.config.programs.sway.package.outPath;
      obs = n.config.home-manager.users.otakutyrant.programs.obs-studio.package.outPath;
      inherit (builtins.mapAttrs (_: p: p.outPath) { inherit (n.pkgs) wtype dbus coreutils; }) wtype dbus coreutils;
    }' | from json
    let directory = ^mktemp --directory | str trim
    let runtime = $directory | path join runtime
    let compositor_config = $directory | path join sway.conf
    mkdir $runtime
    ^chmod 700 $runtime
    "output HEADLESS-1 mode 800x600\nxwayland disable\n" | save $compositor_config
    let env_command = $paths.coreutils | path join bin env
    let settings = [
        $"HOME=($directory)"
        $"XDG_RUNTIME_DIR=($runtime)"
        $"XDG_CONFIG_HOME=($directory)/config"
        $"XDG_CACHE_HOME=($directory)/cache"
        $"XDG_DATA_HOME=($directory)/data"
        $"XDG_STATE_HOME=($directory)/state"
        $"XDG_DATA_DIRS=($directory)/empty-share"
        $"XDG_CONFIG_DIRS=($directory)/empty-config"
        $"PATH=($paths.coreutils)/bin:($paths.dbus)/bin"
        'XDG_CURRENT_DESKTOP=sway'
        'XDG_SESSION_TYPE=wayland'
        'WLR_BACKENDS=headless'
        'WLR_HEADLESS_OUTPUTS=1'
        'WLR_RENDERER=pixman'
        'WLR_LIBINPUT_NO_DEVICES=1'
        $"DBUS_SYSTEM_BUS_ADDRESS=unix:path=($runtime)/absent-system-bus"
        $"DBUS_SESSION_BUS_ADDRESS=unix:path=($runtime)/bus"
        'GDK_BACKEND=wayland'
        'QT_QPA_PLATFORM=wayland'
        'LIBGL_ALWAYS_SOFTWARE=1'
    ]
    let dbus = $paths.dbus | path join bin dbus-daemon
    let existing = job list | get id
    job spawn { ^$env_command -i ...$settings $dbus --session --nofork $"--address=unix:path=($runtime)/bus" o+e> ($directory | path join bus.log) } | ignore
    try {
        wait-for { ($runtime | path join bus | path exists) } 'Private D-Bus did not start'
        let sway = $paths.sway | path join bin sway
        job spawn { ^$env_command -i ...$settings $sway --unsupported-gpu --config $compositor_config o+e> ($directory | path join sway.log) } | ignore
        let ipc_pattern = $"($runtime)/sway-ipc.*.sock" | into glob
        let wayland_pattern = $"($runtime)/wayland-*" | into glob
        wait-for { (glob $ipc_pattern | is-not-empty) } 'Private Sway did not start'
        wait-for {
            (
                glob $wayland_pattern
                | where {|file| not ($file | str ends-with '.lock')}
                | is-not-empty
            )
        } 'No private Wayland socket'
        let socket = glob $ipc_pattern | first
        let display = glob $wayland_pattern | where {|file| not ($file | str ends-with '.lock')} | first | path basename
        let graphical_env = $settings ++ [$"SWAYSOCK=($socket)" $"WAYLAND_DISPLAY=($display)"]
        let swaymsg = $paths.sway | path join bin swaymsg
        let obs_binary = $paths.obs | path join bin obs
        let wtype = $paths.wtype | path join bin wtype
        for arguments in [
            [--safe-mode]
            []
        ] {
            let obs = job spawn { ^$env_command -i ...$graphical_env $obs_binary ...$arguments o+e> ($directory | path join obs.log) }
            wait-for {
                let tree = ^$env_command -i ...$graphical_env $swaymsg -t get_tree | complete
                $tree.exit_code == 0 and ($tree.stdout | str contains 'com.obsproject.Studio')
            } 'OBS did not map a native Wayland window'
            let focus = ^$env_command -i ...$graphical_env $swaymsg '[app_id="com.obsproject.Studio"] focus' | complete
            assert equal $focus.exit_code 0 $focus.stderr
            assert ($focus.stdout | from json | all {|result| $result.success}) $focus.stdout
            for modifier in [shift ctrl alt logo] {
                ^$env_command -i ...$graphical_env $wtype -M $modifier -k a -m $modifier
                sleep 300ms
                assert ($obs in (job list | get id)) $"OBS exited after ($modifier) modifier input"
            }
            stop-job $obs
        }
    } catch {|failure|
        stop-fixture-jobs $existing
        error make {msg: $"($failure.msg). Fixture logs: ($directory)"}
    }
    stop-fixture-jobs $existing
    rm --recursive $directory
}
