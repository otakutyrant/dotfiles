{
  config,
  lib,
  pkgs,
  ...
}:

let
  preferencesFile = "${config.xdg.dataHome}/org.localsend.localsend_app/shared_preferences.json";
  # #WORKAROUND: Merge the managed LocalSend preference into its writable identity and settings file.
  # Date: 2026-12-18
  # Status: https://github.com/localsend/localsend/blob/main/CONTRIBUTING.md Pinned 1.18.0 and current 1.19.2 source read the mutable close-to-tray preference; --hidden only controls startup. The AI policy permits bug fixes, very small contributions or demonstrated expertise. Keep the idempotent merge until a separate policy input is supported.
  # LocalSend owns mutable state in this JSON file, including its generated
  # identity. Merge the one policy-controlled preference instead of replacing
  # the complete file with a read-only Home Manager link.
  configurePreferences = ../../files/config/localsend/configure-preferences.nu;
in

{
  # Keep LocalSend available in the tray to receive files throughout the
  # graphical session. Restart only failures so an intentional quit is kept.
  systemd.user.services.localsend = {
    Unit = {
      Description = "LocalSend file transfer client";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };

    Service = {
      ExecStartPre = "${pkgs.nushell}/bin/nu ${configurePreferences} ${lib.escapeShellArg preferencesFile}";
      # Home Manager may restart the unit during a switch; keep that restart
      # in the system tray instead of opening LocalSend's main window.
      ExecStart = "${pkgs.localsend}/bin/localsend_app --hidden";
      Restart = "on-failure";
      RestartSec = 5;
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };
}
