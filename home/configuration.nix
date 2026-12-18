{
  config,
  lib,
  pkgs,
  username,
  ...
}:

let
  home = config.home.homeDirectory;
  importModules = import ../lib/import-modules.nix { inherit lib; };
in
{
  imports = importModules ./modules ++ importModules ./options;

  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "26.05";
  # KNOWLEDGE: Only modules that honor this preference switch to XDG paths.
  home.preferXdgDirectories = true;
  xdg.enable = true;

  # DECLARATION: Desktop launchers need these paths even when Nushell never
  # starts.
  home.sessionPath = [
    "${home}/.local/bin"
    "${config.home.profileDirectory}/bin"
    "${config.xdg.dataHome}/cargo/bin"
    "${config.xdg.dataHome}/go/bin"
  ];

  # KNOWLEDGE: Sway has no desktop settings daemon. Xwayland clients inherit
  # XCURSOR_THEME and XCURSOR_SIZE without legacy theme links.
  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 24;
    gtk.enable = true;
    dotIcons.enable = false;
  };
}
