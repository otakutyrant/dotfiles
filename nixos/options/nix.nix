{ ... }:

{
  nix.settings = {
    auto-optimise-store = true;
    use-xdg-base-directories = true;
    substituters = [
      "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
      "https://mirrors.ustc.edu.cn/nix-channels/store"
      "https://cache.nixos-cuda.org"
      "https://cache.nixos.org/"
    ];
    trusted-public-keys = [
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
    ];
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    # DECLARATION: Reject Nix's deprecated unquoted URL syntax before it is
    # removed.
    lint-url-literals = "fatal";
    # DECLARATION: The dotfiles are often evaluated while edits are still in
    # progress.
    warn-dirty = false;
  };

  programs.nh = {
    enable = true;
    flake = "/home/otakutyrant/Projects/dotfiles";
  };

  # KNOWLEDGE: The daemon does not inherit the interactive user's proxy
  # environment.
  systemd.services.nix-daemon.environment = rec {
    http_proxy = "http://127.0.0.1:7890";
    https_proxy = http_proxy;
    HTTP_PROXY = http_proxy;
    HTTPS_PROXY = http_proxy;
    all_proxy = "socks5://127.0.0.1:7890";
    ALL_PROXY = all_proxy;
    no_proxy = builtins.concatStringsSep "," [
      "localhost"
      "127.0.0.1"
      "::1"
      "mirrors.tuna.tsinghua.edu.cn"
      "mirrors.ustc.edu.cn"
      "mirror.sjtu.edu.cn"
    ];
    NO_PROXY = no_proxy;
  };

  # KNOWLEDGE: System modules such as Steam and NVIDIA still require unfree
  # packages.
  nixpkgs.config.allowUnfree = true;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
}
