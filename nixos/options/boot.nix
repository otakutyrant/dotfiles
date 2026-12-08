{
  config,
  pkgs,
  ...
}:

let
  # systemd-boot auto-detects the Windows Boot Manager on the shared ESP and
  # names that entry "auto-windows". A single Windows installation keeps the
  # unsuffixed ID, so the launcher never has to parse the boot menu.
  windowsEntry = "auto-windows";

  # Ask logind to arm systemd-boot's one-shot entry instead of writing firmware
  # variables. systemd-boot consumes LoaderEntryOneShot on the next boot, which
  # leaves BootOrder and BootNext untouched. polkit authorizes this from the
  # active local session, so the command needs no sudo rule.
  win11 = pkgs.replaceVarsWith {
    name = "win11";
    src = ../files/boot/win11.nu;
    dir = "bin";
    isExecutable = true;
    replacements = {
      entry = windowsEntry;
      windowsBootManager = "${config.boot.loader.efi.efiSysMountPoint}/EFI/Microsoft/Boot/bootmgfw.efi";
    };
  };
in
{
  boot.loader.systemd-boot.enable = true;
  # Windows shares the ESP with NixOS, so systemd-boot detects it without
  # allowing NixOS to rewrite firmware boot variables.
  boot.loader.efi.canTouchEfiVariables = false;
  environment.systemPackages = [ win11 ];

  boot.initrd.availableKernelModules = [
    "nvidia"
    "nvidia_modeset"
    "nvidia_uvm"
    "nvidia_drm"
  ];
  boot.kernelModules = [
    "nvidia"
    "nvidia_modeset"
    "nvidia_uvm"
    "nvidia_drm"
    # wdotool uses a virtual kernel input device for Wayland key injection.
    "uinput"
  ];
}
