{
  config,
  lib,
  pkgs,
  ...
}:

let
  desktopDefaults = import ../../lib/session-environment.nix {
    cacheHome = config.xdg.cacheHome;
    stateHome = config.xdg.stateHome;
  };
  # Only these public values belong in desktop and service environments. Shell
  # startup may load credentials, proxies and tool hooks that must stay local.
  desktopNames = builtins.attrNames desktopDefaults ++ [
    "XDG_CONFIG_HOME"
    "XDG_CACHE_HOME"
    "XDG_DATA_HOME"
    "XDG_STATE_HOME"
    "XCURSOR_PATH"
    "XCURSOR_THEME"
    "XCURSOR_SIZE"
    "EDITOR"
    "VISUAL"
    "PAGER"
    "CARGO_HOME"
    "RUSTUP_HOME"
    "GOPATH"
    "GOMODCACHE"
    "GOCACHE"
    "TRITON_CACHE_DIR"
    "CODEX_HOME"
    "KIMI_CODE_HOME"
    "NPM_CONFIG_USERCONFIG"
  ];
  desktopEnvironment = lib.getAttrs desktopNames config.home.sessionVariables;
  sessionPath = lib.concatStringsSep ":" config.home.sessionPath;
  environmentFile = "${config.xdg.configHome}/session/environment.sh";
  renderTemplate = import ../../lib/render-template.nix { inherit pkgs; };
in
{
  # Keep standalone Home Manager usable without the NixOS PAM module. The same
  # values feed the login profile, user manager and Nushell; no shell has to
  # run first to repair the graphical environment.
  home.sessionVariables = desktopDefaults // {
    # Default command-line tools used by many programs, not just by Nushell.
    EDITOR = "nvim";
    VISUAL = "nvim";
    PAGER = "page";
    # SHELL comes from the account configuration in nixos/options/users.nix.

    # Let ncurses and Codex find the Kitty database through the standard
    # search path; an empty TERMINFO avoids a stale override taking precedence.
    TERMINFO = "";
    TERMINFO_DIRS = "${pkgs.kitty}/lib/kitty/terminfo";

    # #WORKAROUND: Expose the cursor theme directory to sandboxed GUI clients such as WeChat.
    # Date: 2026-12-18
    # Status: Pending. Pinned WeChat 4.1.13.29 now launches its native binary directly. In private network-isolated Wayland its unset-path run opened 141 Bibata cursor files through XDG data. The XWayland and explicit-path runs did not complete the visual comparison; verify cursor size and both backends before removing the export.
    # Expose the selected cursor directory for GUI clients that fail to resolve
    # the XDG theme and otherwise use a large fallback cursor.
    XCURSOR_PATH = "${config.home.pointerCursor.package}/share/icons";

    # #WORKAROUND: Override Cargo, Rustup, Triton, and Go paths until they use the intended XDG locations.
    # Date: 2026-12-18
    # Status: Pending. Go 1.27.4 uses XDG_CONFIG_HOME for GOENV and GOPATH/bin for GOBIN. Both redundant exports are removed. The remaining defaults differ from the chosen data and cache paths.
    # Keep tool state and caches under XDG locations instead of each tool's
    # default top-level dotdir.
    CARGO_HOME = "${config.xdg.dataHome}/cargo";
    RUSTUP_HOME = "${config.xdg.dataHome}/rustup";
    TRITON_CACHE_DIR = "${config.xdg.cacheHome}/triton";

    # Go's default GOPATH is ~/go. Keep installed tools and persistent Go state
    # under XDG data while treating downloaded modules and build objects as
    # caches with independent lifetimes.
    GOPATH = "${config.xdg.dataHome}/go";
    GOMODCACHE = "${config.xdg.cacheHome}/go/mod";
    GOCACHE = "${config.xdg.cacheHome}/go/build";

    # Bash is installed for Home Manager and is occasionally invoked manually.
    # Keep that fallback shell from recreating ~/.bash_history.
    HISTFILE = "${config.xdg.stateHome}/bash/history";
  };

  # The user manager is not a child of Sway. Its static environment must be
  # available before graphical-session.target starts any launcher services.
  systemd.user.sessionVariables = desktopEnvironment;
  # NixOS's 50-systemd-path.conf replaces PATH after Home Manager's default
  # 10-home-manager.conf. Append personal precedence only after that baseline.
  xdg.configFile."environment.d/90-desktop-path.conf".text = ''
    PATH=${sessionPath}:''${PATH}
  '';

  # Generate only assignments from Nix data. Preserve inherited system paths;
  # source once per process tree so nested login shells do not grow PATH.
  xdg.configFile."session/environment.sh".text = ''
    if [ -z "''${DOTFILES_DESKTOP_ENV_LOADED-}" ]; then
      export DOTFILES_DESKTOP_ENV_LOADED=1
      ${lib.concatStringsSep "\n" (
        lib.mapAttrsToList (
          name: value: "export ${name}=${lib.escapeShellArg (toString value)}"
        ) desktopEnvironment
      )}
      export PATH=${lib.escapeShellArg sessionPath}"''${PATH:+:}$PATH"
    fi
  '';
  # .profile is greetd's fixed protocol entry; the environment itself remains
  # XDG-managed. Home Manager refuses to overwrite an existing unmanaged file.
  home.file.".profile".source = renderTemplate ../files/session/profile {
    inherit environmentFile;
  };
  home.file.".local/libexec/start-desktop-session" = {
    executable = true;
    source = renderTemplate ../files/libexec/start-desktop-session.sh {
      inherit environmentFile;
      environmentNames = lib.escapeShellArgs desktopNames;
      dbusUpdate = "${pkgs.dbus}/bin/dbus-update-activation-environment";
      systemctl = "${pkgs.systemd}/bin/systemctl";
    };
  };

  # #WORKAROUND: Create Bash's XDG history directory because Bash cannot create the parent.
  # Date: 2026-12-18
  # Status: Permanent. An isolated Bash history write fails with a missing parent and succeeds after creating it. Keep the managed parent for the chosen HISTFILE path.
  # Bash cannot create HISTFILE's parent itself. Managing a sentinel keeps the
  # state directory available without treating mutable history as Nix data.
  xdg.stateFile."bash/.keep".text = "";
  # XAUTHORITY is selected before the graphical session starts, so its parent
  # must already exist rather than relying on an X11 client to create it.
  xdg.stateFile."X11/.keep".text = "";
}
