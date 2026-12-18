{ pkgs, ... }:

{
  # Include vendor firmware that Bluetooth and Wi-Fi adapters may require.
  hardware.enableAllFirmware = true;
  # #WORKAROUND: Backport the RTL8821CE device entry so btusb loads firmware for 13d3:3558.
  # Date: 2026-12-18
  # Status: https://docs.kernel.org/process/stable-kernel-rules.html#option-2 Human-led stable backport request needed for 6.18 and 7.3, then retest the selected kernel after the device entry ships.
  # Mainline fix: https://github.com/torvalds/linux/commit/ac043b566ac3e7e27a58a6c9a3411e59466a0658
  # The exact patch applies to 6.18.65 and 6.18.68, both missing the entry.
  # The hunk also applies to renamed btusb_main.c in 7.3.9. Neither stable
  # queue lists it. Prior hardware logs confirmed both RTL firmware files loaded.
  # Human submission guidance: https://docs.kernel.org/process/coding-assistants.html
  # The onboard RTL8821CE (13d3:3558) otherwise uses generic btusb setup,
  # which skips its installed firmware. Keep the stable kernel and backport
  # upstream's device entry; remove this once the selected kernel includes it.
  boot.kernelPatches = [
    {
      name = "btusb-rtl8821ce-13d3-3558";
      patch = pkgs.fetchurl {
        url = "https://github.com/torvalds/linux/commit/ac043b566ac3e7e27a58a6c9a3411e59466a0658.patch";
        hash = "sha256-COIQqIe42LT5MFZGC9EakF4+p9/UrTInpC39bqPzm6w=";
      };
    }
  ];
  # BlueZ provides the Bluetooth daemon used by clients such as Blueman.
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  # Improve support for Xbox-compatible controllers, including 8BitDo XInput.
  hardware.xpadneo.enable = true;
  services.blueman.enable = true;
}
