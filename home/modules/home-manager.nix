{
  pkgs,
  ...
}:

{
  # Core tools used by Home Manager itself and by the user's login environment.
  home.packages = [
    pkgs.bash # Interactive fallback for occasional Bash commands.
    # #WORKAROUND: Install the Home Manager CLI explicitly in both standalone and integrated configurations.
    # Date: 2026-12-18
    # Status: https://github.com/nix-community/home-manager/issues/3211 The pinned module exposes its CLI in both modes, but the enable toggle only installs it in standalone mode. Keep the explicit package entry until integrated installation is supported.
    # The pinned module installs its CLI only outside integrated submodule mode.
    # Do not replace this package entry with the enable toggle alone.
    pkgs.home-manager
  ];
}
