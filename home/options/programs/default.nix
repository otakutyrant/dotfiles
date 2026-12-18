{ pkgs, ... }:

let
  noNetwork = pkgs.callPackage ../../../lib/no-network.nix { };
in
{
  # DECLARATION: Programs that only need Home Manager's default configuration
  # belong here; programs with additional settings live in focused sibling
  # modules.
  programs.anki.enable = true;
  # DECLARATION: Let btop see the host's network interfaces.
  programs.btop.enable = true;
  programs.calibre.enable = true;
  programs.fd = {
    enable = true;
    package = noNetwork pkgs.fd;
  };
  programs.google-chrome.enable = true;
  programs.firefox.enable = true;
  programs.obs-studio.enable = true;
  programs.ripgrep = {
    enable = true;
    package = noNetwork pkgs.ripgrep;
  };
  programs.yt-dlp.enable = true;
}
