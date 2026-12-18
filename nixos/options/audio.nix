{ ... }:

{
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  # KNOWLEDGE: PipeWire uses rtkit for low-latency real-time scheduling.
  security.rtkit.enable = true;
}
