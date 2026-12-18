{ ... }:

{
  hardware.graphics = {
    enable = true;
    # KNOWLEDGE: Steam and other 32-bit games still need the compatibility
    # drivers.
    enable32Bit = true;
  };
  services.xserver.videoDrivers = [ "nvidia" ];

  environment.etc."nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json".source =
    ../files/nvidia/50-limit-free-buffer-pool-in-wayland-compositors.json;
}
