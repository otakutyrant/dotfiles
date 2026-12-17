{ pkgs, ... }:

let
  noNetwork = pkgs.callPackage ../../../lib/no-network.nix { };
  # #WORKAROUND: Run OBS through XWayland to avoid its Sway keyboard modifier crash.
  # Date: 2026-12-18
  # Status: https://github.com/obsproject/obs-studio/releases/tag/32.2.2 The pin is newer than the 32.1.2 reproduction. Retest native Wayland keyboard modifiers in Safe Mode and normal mode on Sway before dropping XWayland.
  # Retest native Wayland keyboard input, including the Safe Mode reproducer.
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
}
