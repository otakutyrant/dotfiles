{
  config,
  lib,
  pkgs,
  ...
}:

let
  # This user-owned checkout is linked in place so plugin edits take effect
  # without rebuilding a copied plugin tree.
  pluginRoot = "${config.home.homeDirectory}/Projects/herdr-continuations";
  herdr = "${pkgs.herdr}/bin/herdr";
in
{
  home.packages = [
    pkgs.herdr
    pkgs.python3
  ];

  # Herdr's link command owns its XDG plugin registry. Run it after Home
  # Manager has installed the profile and created the user's data tree.
  # no-bash-allow: Home Manager activation runs this one-line registration through its required shell interface.
  home.activation.linkHerdrContinuations = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    ${herdr} plugin link ${lib.escapeShellArg pluginRoot} --enabled
  '';

  # Quota resets do not generate an agent event. The status hook arms a wall;
  # this timer delivers only due, unsent continuations while Herdr is open.
  systemd.user.services.herdr-continuations = {
    Unit.Description = "Check Herdr agents waiting for usage limits";
    Service = {
      Type = "oneshot";
      ExecStart = "${herdr} plugin action invoke otakutyrant.continuations.fire";
    };
  };

  systemd.user.timers.herdr-continuations = {
    Unit.Description = "Recheck usage-limited Herdr agents";
    Timer = {
      OnBootSec = "2min";
      OnUnitActiveSec = "2min";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
