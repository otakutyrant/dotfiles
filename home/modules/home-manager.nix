{
  pkgs,
  ...
}:

{
  # Core tools used by Home Manager itself and by the user's login environment.
  home.packages = [
    pkgs.bash # Interactive fallback for occasional Bash commands.
    # #WORKAROUND: Install the Home Manager CLI explicitly in both standalone and integrated configurations.
    # Date: 2026-12-16
    # Status: https://github.com/nix-community/home-manager/issues/3211 Pinned module confirmed; verify config.programs.home-manager.package in both modes.
    # The pinned module installs its CLI only outside integrated submodule mode.
    # Do not replace this package entry with the enable toggle alone.
    pkgs.home-manager
  ];
}
