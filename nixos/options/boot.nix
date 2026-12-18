{
  config,
  pkgs,
  ...
}:

let
  # KNOWLEDGE: systemd-boot auto-detects the Windows Boot Manager on the
  # shared ESP and names that entry "auto-windows". A single Windows
  # installation keeps the unsuffixed ID, so the launcher never has to parse
  # the boot menu.
  windowsEntry = "auto-windows";

  # DECLARATION: Preserve firmware boot order and BootNext by using
  # systemd-boot's one-shot entry through logind.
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
    # KNOWLEDGE: wdotool uses a virtual kernel input device for Wayland key
    # injection.
    "uinput"
  ];
}
