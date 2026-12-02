{ ... }:

{
  # Configure the NVIDIA driver at the NixOS module level. This belongs under
  # `options/` rather than `pkgs/` because it sets NixOS options instead of
  # defining a new package derivation. The driver package follows the release's
  # stable branch; only hardware behavior that differs from defaults is set.
  hardware.nvidia = {
    # Use NVIDIA's open kernel modules. User-space libraries are still
    # proprietary, but the kernel module portion uses the open variant.
    open = true;
    # Enable driver-level power management so suspend/resume and GPU power states
    # are handled by NVIDIA's power management support.
    powerManagement.enable = true;
  };
}
