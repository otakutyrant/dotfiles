#!/usr/bin/env nu

# Reboot once into the Windows Boot Manager that systemd-boot detects on the
# shared ESP. systemd-boot consumes its one-shot entry variable on that boot,
# so the firmware boot order and BootNext are never written.
def main [] {
    let boot_manager = "@windowsBootManager@"
    if not ($boot_manager | path exists) {
        error make {
            msg: $"Windows Boot Manager is missing at ($boot_manager); refusing to arm a one-shot entry."
        }
    }
    ^systemctl reboot $"--boot-loader-entry=@entry@"
}
