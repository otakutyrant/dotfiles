#!/usr/bin/env nu

# #WORKAROUND: Pass an explicit NVIDIA Settings XDG config path.
# Date: 2026-12-18
# Status: https://github.com/NVIDIA/nvidia-settings/pull/107 Open. Applied head 92fc719 to pinned 620.73.04 and verified custom absolute XDG, unset XDG and legacy precedence in isolated help-mode traces. The candidate fails to create missing parent directories and accepts relative XDG paths contrary to the base directory specification. Reported both via https://github.com/NVIDIA/nvidia-settings/pull/107#issuecomment-7832573408. Current 620.85.02 retains DEFAULT_RC_FILE. Wait for the corrected change to ship and retest native discovery.
# Run NVIDIA Settings with an explicit XDG configuration path because the
# application otherwise hardcodes ~/.nvidia-settings-rc.
# Use the system executable to stay paired with the active NVIDIA driver.
def --wrapped main [...args: string] {
    let config_home = $env.XDG_CONFIG_HOME? | default "@configHome@"
    let config_file = $config_home | path join "nvidia/settings-rc"
    mkdir ($config_file | path dirname)
    ^/run/current-system/sw/bin/nvidia-settings $"--config=($config_file)" ...$args
}
