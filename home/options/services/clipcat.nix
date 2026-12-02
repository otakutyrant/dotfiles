{ pkgs, ... }:

{
  # Use Home Manager's service modules while keeping the hand-written Clipcat
  # files from the XDG option module authoritative.
  services.clipcat = {
    enable = true;
    # Use the release package for the clipboard history service.
    package = pkgs.clipcat;
    daemonSettings = { };
    ctlSettings = { };
    menuSettings = { };
  };
}
