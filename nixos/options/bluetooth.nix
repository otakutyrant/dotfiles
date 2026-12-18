{ pkgs, ... }:

{
  # Include vendor firmware that Bluetooth and Wi-Fi adapters may require.
  hardware.enableAllFirmware = true;
  # #WORKAROUND: Backport the RTL8821CE device entry so btusb loads firmware for 13d3:3558.
  # Date: 2026-12-18
  # Status: https://github.com/torvalds/linux/commit/ac043b566ac3e7e27a58a6c9a3411e59466a0658 The exact patch applies to pinned 6.18.65 and latest 6.18.68, both missing the device entry. The newer 7.3.9 source also lacks it; the hunk applies to renamed btusb_main.c. Neither active stable queue lists a matching patch. Prior hardware logs confirmed both RTL firmware files loaded. Request stable inclusion for 6.18 and 7.3 by email under https://docs.kernel.org/process/stable-kernel-rules.html#option-2 then retest once the selected kernel ships the entry.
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
