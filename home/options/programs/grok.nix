{
  config,
  lib,
  pkgs,
  ...
}:

let
  # xAI's stable channel has 1.0.98, while the pinned nixpkgs-unstable recipe
  # still supplies 1.0.92. Keep the upstream package phases and update only
  # the fixed binary until nixpkgs catches up.
  grokBuild = pkgs.unstable.grok-build.overrideAttrs (_previous: {
    version = "1.0.98";
    src = pkgs.fetchurl {
      url = "https://x.ai/cli/grok-1.0.98-linux-x86_64";
      hash = "sha256-YOmumvvg8G7RVId1k6MaJkYLa8YTdOurHsEAkmHFsKo=";
    };
  });
in
{
  # Grok Build defaults to ~/.grok. Keep its configuration, credentials, and
  # sessions in one XDG location that grok-sandbox can mount explicitly.
  home.sessionVariables.GROK_HOME = "${config.xdg.configHome}/grok";
  xdg.configFile."grok/AGENTS.md".source = ../../files/AGENTS.md;

  # Keep the coding agent on the pinned unstable package set.
  home.packages = [ grokBuild ];
  home.file.".local/bin/grok" = {
    source = pkgs.replaceVars ../../files/libexec/confirm-agent.nu {
      pkcheck = lib.getExe' pkgs.polkit "pkcheck";
      action = "org.otakutyrant.agent-launch.grok";
      executable = lib.getExe grokBuild;
    };
    executable = true;
  };
}
