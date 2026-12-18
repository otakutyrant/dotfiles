{ pkgs, ... }:

{
  hardware.enableAllFirmware = true;
  # #WORKAROUND: Backport the RTL8821CE device entry so btusb loads firmware for 13d3:3558.
  # Date: 2026-12-18
  # Status: https://docs.kernel.org/process/stable-kernel-rules.html#option-2 Human-led stable backport request needed for 6.18 and 7.3, then retest the selected kernel after the device entry ships.
  # KNOWLEDGE: Generic btusb setup skips the installed firmware. The mainline
  # fix is
  # https://github.com/torvalds/linux/commit/ac043b566ac3e7e27a58a6c9a3411e59466a0658
  # and backport requests follow
  # https://docs.kernel.org/process/coding-assistants.html
  boot.kernelPatches = [
    {
      name = "btusb-rtl8821ce-13d3-3558";
      patch = pkgs.fetchurl {
        url = "https://github.com/torvalds/linux/commit/ac043b566ac3e7e27a58a6c9a3411e59466a0658.patch";
        hash = "sha256-COIQqIe42LT5MFZGC9EakF4+p9/UrTInpC39bqPzm6w=";
      };
    }
  ];
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  # EXPLANATION: Improve support for Xbox-compatible controllers, including
  # 8BitDo XInput.
  hardware.xpadneo.enable = true;
  services.blueman.enable = true;
}
