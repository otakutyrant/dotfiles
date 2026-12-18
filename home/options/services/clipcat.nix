{ pkgs, ... }:

let
  noNetwork = pkgs.callPackage ../../../lib/no-network.nix { };
in
{
  # DECLARATION: Use Home Manager's service modules while keeping the
  # hand-written Clipcat files from the XDG option module authoritative.
  services.clipcat = {
    enable = true;
    package = noNetwork pkgs.clipcat;
    daemonSettings = { };
    ctlSettings = { };
    menuSettings = { };
  };
}
