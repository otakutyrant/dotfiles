{
  config,
  lib,
  pkgs,
  ...
}:

{
  # Core tools used by Home Manager itself and by the user's login environment.
  programs.home-manager.enable = true;
  # #WORKAROUND: Install the Home Manager CLI explicitly in integrated configurations.
  # Date: 2026-12-18
  # Status: https://github.com/nix-community/home-manager/issues/3211 Standalone uses the native enable option. Integrated mode still needs the explicit entry; both select the CLI from the pinned Home Manager input.
  home.packages = [
    pkgs.bash # Interactive fallback for occasional Bash commands.
  ]
  ++ lib.optional config.submoduleSupport.enable config.programs.home-manager.package;
}
