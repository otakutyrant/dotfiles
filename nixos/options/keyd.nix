# Enable the local tap/hold Space layer on physical keyboards.

{
  services.keyd = {
    enable = true;
    # The NixOS service confines the local daemon to input devices and Unix IPC.
    keyboards.space-chords.extraConfig = builtins.readFile ../files/keyd/space-chords.conf;
  };
}
