{ config, pkgs, ... }:

{
  # Grok Build defaults to ~/.grok. Keep its configuration, credentials, and
  # sessions in one XDG location that grok-sandbox can mount explicitly.
  home.sessionVariables.GROK_HOME = "${config.xdg.configHome}/grok";
  xdg.configFile."grok/AGENTS.md".source = ../../files/AGENTS.md;

  # Keep the coding agent on the pinned unstable package set.
  home.packages = [ pkgs.unstable.grok-build ];
}
