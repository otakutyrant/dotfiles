{
  config,
  lib,
  pkgs,
  ...
}:

{
  # Crush reads shared global instructions from the XDG config directory and
  # keeps its mutable application data under XDG_DATA_HOME.
  xdg.configFile."AGENTS.md".source = ../../files/AGENTS.md;
  home.sessionVariables.CRUSH_SKILLS_DIR = "${config.xdg.dataHome}/agents/skills";

  home.packages = [ pkgs.unstable.crush ];
  home.file.".local/bin/crush" = {
    source = pkgs.replaceVars ../../files/libexec/confirm-agent.nu {
      pkcheck = lib.getExe' pkgs.polkit "pkcheck";
      action = "org.otakutyrant.agent-launch.crush";
      executable = lib.getExe pkgs.unstable.crush;
    };
    executable = true;
  };
}
