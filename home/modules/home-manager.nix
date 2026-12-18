{
  config,
  lib,
  pkgs,
  ...
}:

{
  programs.home-manager.enable = true;
  # KNOWLEDGE: The Home Manager module installs its CLI only in standalone
  # mode. Integrated profiles select the same read-only package option
  # explicitly.
  # https://github.com/nix-community/home-manager/blob/475da2fb56cd614867ca5609822d0423463df245/modules/programs/home-manager.nix
  home.packages = [
    # DECLARATION: Keep Bash available for occasional interactive use.
    pkgs.bash
  ]
  ++ lib.optional config.submoduleSupport.enable config.programs.home-manager.package;
}
