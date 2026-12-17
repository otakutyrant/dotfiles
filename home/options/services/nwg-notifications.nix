{ pkgs, ... }:

let
  noNetwork = pkgs.callPackage ../../../lib/no-network.nix { };
in
{
  # #WORKAROUND: Restart the notification daemon if a Wayland output reset ends it during resume.
  # Date: 2026-12-18
  # Status: Pending. Pinned nwg-notifications is 0.7.0. A live suspend/resume test must show that it survives the Wayland output reset before removing supervision.
  # The notification daemon is a background Wayland client. Supervise it so a
  # compositor/output reset during resume cannot leave notifications disabled.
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
