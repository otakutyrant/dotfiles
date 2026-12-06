{ ... }:

{
  time.timeZone = "Asia/Shanghai";
  # Kill runaway processes before the kernel OOM killer freezes the desktop.
  services.earlyoom.enable = true;
  # earlyoom reads host memory/process state and never needs network sockets.
  # Use systemd's network namespace so its process-killing privileges remain intact.
  systemd.services.earlyoom.serviceConfig.PrivateNetwork = true;
}
