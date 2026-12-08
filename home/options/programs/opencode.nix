{ lib, pkgs, ... }:
{
  # OpenCode reads global instructions from its XDG configuration directory.
  # Share the same policy used by Codex, Kimi Code, and Grok Build.
  xdg.configFile."opencode/AGENTS.md".source = ../../files/AGENTS.md;
  home.file.".local/bin/opencode" = {
    source = pkgs.replaceVars ../../files/libexec/confirm-agent.nu {
      pkcheck = lib.getExe' pkgs.polkit "pkcheck";
      action = "org.otakutyrant.agent-launch.opencode";
      executable = lib.getExe pkgs.unstable.opencode;
    };
    executable = true;
  };
}
