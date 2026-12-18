#!/usr/bin/env nu

# #WORKAROUND: Pass an explicit NVIDIA Settings XDG config path.
# Date: 2026-12-18
# Status: https://github.com/NVIDIA/nvidia-settings/pull/107 Open. Pinned 620.73.04 and current 620.85.02 use the same DEFAULT_RC_FILE initialization. Retest native XDG and legacy discovery once a release contains the fix.
# Run NVIDIA Settings with an explicit XDG configuration path because the
# application otherwise hardcodes ~/.nvidia-settings-rc.
# Use the system executable to stay paired with the active NVIDIA driver.
def --wrapped main [...args: string] {
    let config_home = $env.XDG_CONFIG_HOME? | default "@configHome@"
    let config_file = $config_home | path join "nvidia/settings-rc"
    mkdir ($config_file | path dirname)
    ^/run/current-system/sw/bin/nvidia-settings $"--config=($config_file)" ...$args
}
