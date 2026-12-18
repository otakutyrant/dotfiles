{ ... }:

{
  time.timeZone = "Asia/Shanghai";
  services.earlyoom.enable = true;
  # KNOWLEDGE: earlyoom reads host memory/process state and never needs
  # network sockets. Use systemd's network namespace so its process-killing
  # privileges remain intact.
  systemd.services.earlyoom.serviceConfig.PrivateNetwork = true;
}
