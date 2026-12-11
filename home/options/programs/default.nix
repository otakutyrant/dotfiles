{ config, pkgs, ... }:

let
  noNetwork = pkgs.callPackage ../../../lib/no-network.nix { };
  # OBS 32.1.2 crashes in its Wayland keyboard modifier handler under Sway,
  # including in Safe Mode, so force its Qt platform to XWayland.
  obsStudio = pkgs.obs-studio.overrideAttrs (previous: {
    nativeBuildInputs = (previous.nativeBuildInputs or [ ]) ++ [ pkgs.makeWrapper ];
    postFixup = (previous.postFixup or "") + ''
      wrapProgram "$out/bin/obs" --set QT_QPA_PLATFORM xcb
    '';
  });
in
{
  # Programs that only need Home Manager's default configuration belong here;
  # programs with additional settings live in focused sibling modules.
  programs.anki.enable = true;
  programs.btop.enable = true; # System monitor; show the host's network interfaces.
  programs.calibre.enable = true;
  programs.fd = {
    enable = true;
    package = noNetwork pkgs.fd;
  }; # Friendly alternative to find.
  programs.google-chrome.enable = true;
  programs.firefox.enable = true;
  programs.obs-studio = {
    enable = true;
    package = obsStudio;
  };
  programs.ripgrep = {
    enable = true;
    package = noNetwork pkgs.ripgrep;
  }; # Grep alternative.
  programs.yt-dlp.enable = true; # YouTube downloader.

  # Anki's module owns this file through home.file, so merge force through that
  # same option while deriving its target from XDG_DATA_HOME.
  home.file."${config.xdg.dataHome}/Anki2/prefs21.db".force = true;
}
