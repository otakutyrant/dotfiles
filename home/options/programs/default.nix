{ pkgs, ... }:

let
  noNetwork = pkgs.callPackage ../../../lib/no-network.nix { };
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
  programs.obs-studio.enable = true;
  programs.ripgrep = {
    enable = true;
    package = noNetwork pkgs.ripgrep;
  }; # Grep alternative.
  programs.yt-dlp.enable = true; # YouTube downloader.
}
