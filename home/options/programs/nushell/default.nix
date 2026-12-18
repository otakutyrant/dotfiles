{
  config,
  pkgs,
  ...
}:

let
  # EXPLANATION: This template keeps the Nushell environment logic in Nushell
  # while still receiving Home Manager's evaluated session path as a Nushell
  # list literal.
  nushellExtraEnv = pkgs.replaceVars ./extra-env.nu {
    sessionPath = builtins.toJSON config.home.sessionPath;
  };
in

{
  programs.nushell = {
    enable = true;
    package = pkgs.nushell;
    # KNOWLEDGE: Home Manager expands its POSIX session variables before
    # importing them.
    loadSessionVariables = true;
    # KNOWLEDGE: source-env carries changes back to the generated environment
    # file.
    extraEnv = "source-env ${nushellExtraEnv}";
    settings = {
      show_banner = false;
      buffer_editor = "nvim";
    };
    extraConfig = "source ${./extra-config.nu}";
    shellAliases = {
      ll = "ls -al";

      vi = "nvim";

      # DECLARATION: Preserve ripgrep's display formatting through a pager.
      rg = "rg -p";

      # KNOWLEDGE: The -Y option gives remote X11 clients trusted access to
      # the local display.
      ssh = "ssh -Y";

      gss = "git-status-subdirs";

      gps = "git-push-subdirs";

      # KNOWLEDGE: --keep 1 retains at least one generation per Nix profile.
      # --keep-one preserves active direnv GC roots so cleanup does not
      # discard cached project environments and require their packages to be
      # fetched again.
      nhc = "nh clean all --keep 1 --keep-one";

    };
    plugins = with pkgs.nushellPlugins; [
      desktop_notifications
    ];
  };
}
