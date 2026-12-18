{ pkgs, ... }:

let
  noNetwork = pkgs.callPackage ../../../lib/no-network.nix { };
in
{
  # Keep the background Wayland client supervised for the graphical session.
  # Restart=always covers clean exits as well as failures, as documented in
  # https://www.freedesktop.org/software/systemd/man/262/systemd.service.html#Restart=
  # Version 0.7.0 continued serving notifications across a private headless
  # output reset while paused, and exited cleanly on SIGTERM.
  systemd.user.services.nwg-notifications = {
    Unit = {
      Description = "NWG notification daemon";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };

    Service = {
      ExecStart = "${noNetwork pkgs.local.nwg-notifications}/bin/nwg-notifications --wm sway";
      Restart = "always";
      RestartSec = 2;
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };
}
