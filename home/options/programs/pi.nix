{
  config,
  lib,
  pkgs,
  ...
}:

{
  # Pi defaults to ~/.pi/agent. Keep its mutable configuration, credentials,
  # and sessions in one XDG location while deploying the shared global
  # instructions used by the other coding agents.
  home.sessionVariables.PI_CODING_AGENT_DIR = "${config.xdg.configHome}/pi/agent";
  xdg.configFile."pi/agent/AGENTS.md".source = ../../files/AGENTS.md;

  # Pi releases frequently; keep the coding agent on the pinned unstable set.
  home.packages = [ pkgs.unstable.pi-coding-agent ];
  home.file.".local/bin/pi" = {
    source = pkgs.replaceVars ../../files/libexec/confirm-agent.nu {
      pkcheck = lib.getExe' pkgs.polkit "pkcheck";
      action = "org.otakutyrant.agent-launch.pi";
      executable = lib.getExe pkgs.unstable.pi-coding-agent;
    };
    executable = true;
  };
}
