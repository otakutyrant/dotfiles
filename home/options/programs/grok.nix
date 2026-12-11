{
  config,
  lib,
  pkgs,
  ...
}:

{
  # Grok Build defaults to ~/.grok. Keep its configuration, credentials, and
  # sessions in one XDG location that grok-sandbox can mount explicitly.
  home.sessionVariables.GROK_HOME = "${config.xdg.configHome}/grok";
  xdg.configFile."grok/AGENTS.md".source = ../../files/AGENTS.md;

  # Keep the coding agent on the pinned unstable package set. Update that flake
  # input to move the version; leave the package source unchanged.
  home.packages = [ pkgs.unstable.grok-build ];
  home.file.".local/bin/grok" = {
    source = pkgs.replaceVars ../../files/libexec/confirm-agent.nu {
      pkcheck = lib.getExe' pkgs.polkit "pkcheck";
      action = "org.otakutyrant.agent-launch.grok";
      executable = lib.getExe pkgs.unstable.grok-build;
    };
    executable = true;
  };
}
