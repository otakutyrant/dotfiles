{ pkgs, ... }:

{
  programs.direnv = {
    enable = true;
    package = pkgs.direnv;

    enableNushellIntegration = true;

    # KNOWLEDGE: nix-direnv supplies use flake and caches evaluation. The
    # Nushell hook belongs to direnv itself.
    nix-direnv.enable = true;
  };
}
