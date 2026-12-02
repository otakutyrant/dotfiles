{
  pkgs,
  ...
}:

{
  # Core tools used by Home Manager itself and by the user's login environment.
  home.packages = [
    pkgs.bash # Interactive fallback for occasional Bash commands.
    # I do not know why `programs.home-manager.enable = true` does not work well,
    # so I install it explicitly.
    pkgs.home-manager
  ];
}
