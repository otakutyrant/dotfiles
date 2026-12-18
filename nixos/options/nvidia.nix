{ ... }:

{
  hardware.nvidia = {
    # KNOWLEDGE: Use NVIDIA's open kernel modules. User-space libraries are
    # still proprietary, but the kernel module portion uses the open variant.
    open = true;
    powerManagement.enable = true;
  };
}
