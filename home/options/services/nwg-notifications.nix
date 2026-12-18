{ pkgs, ... }:

let
  noNetwork = pkgs.callPackage ../../../lib/no-network.nix { };
in
{
  # DECLARATION: Supervise the notification daemon for the full graphical
  # session, including clean exits after output changes.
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
