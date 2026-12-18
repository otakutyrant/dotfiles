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
  # DECLARATION: Only these public values belong in desktop and service
  # environments. Shell startup may load credentials, proxies and tool hooks
  # that must stay local.
  desktopNames = builtins.attrNames desktopDefaults ++ [
    "XDG_CONFIG_HOME"
    "XDG_CACHE_HOME"
    "XDG_DATA_HOME"
    "XDG_STATE_HOME"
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
  desktopEnvironment = lib.getAttrs desktopNames config.home.sessionVariables // {
    XCURSOR_PATH = lib.concatStringsSep ":" config.home.sessionSearchVariables.XCURSOR_PATH;
  };
  sessionPath = lib.concatStringsSep ":" config.home.sessionPath;
  environmentFile = "${config.xdg.configHome}/session/environment.sh";
  renderTemplate = import ../../lib/render-template.nix { inherit pkgs; };
in
{
  # KNOWLEDGE: Standalone Home Manager cannot assume the NixOS PAM module
  # ran.
  home.sessionVariables = desktopDefaults // {
    EDITOR = "nvim";
    VISUAL = "nvim";
    PAGER = "page";
    # KNOWLEDGE: SHELL comes from the account configuration in
    # nixos/options/users.nix.

    # KNOWLEDGE: Let ncurses and Codex find the Kitty database through the
    # standard search path; an empty TERMINFO avoids a stale override taking
    # precedence.
    TERMINFO = "";
    TERMINFO_DIRS = "${pkgs.kitty}/lib/kitty/terminfo";

    CARGO_HOME = "${config.xdg.dataHome}/cargo";
    RUSTUP_HOME = "${config.xdg.dataHome}/rustup";
    TRITON_CACHE_DIR = "${config.xdg.cacheHome}/triton";

    # DECLARATION: Keep installed Go tools in XDG data and disposable modules
    # and build objects in cache.
    GOPATH = "${config.xdg.dataHome}/go";
    GOMODCACHE = "${config.xdg.cacheHome}/go/mod";
    GOCACHE = "${config.xdg.cacheHome}/go/build";

    # KNOWLEDGE: Bash is installed for Home Manager and is occasionally
    # invoked manually. Keep that fallback shell from recreating
    # ~/.bash_history.
    HISTFILE = "${config.xdg.stateHome}/bash/history";
  };

  # KNOWLEDGE: Home Manager installs both the selected theme and
  # default/index.theme in XDG data. Include that directory in its native
  # cursor search path so applications requesting the default theme can
  # resolve the configured one.
  home.sessionSearchVariables.XCURSOR_PATH = lib.mkBefore [ "${config.xdg.dataHome}/icons" ];

  # KNOWLEDGE: The user manager is not a child of Sway. Its static
  # environment must be available before graphical-session.target starts any
  # launcher services.
  systemd.user.sessionVariables = desktopEnvironment;
  # KNOWLEDGE: NixOS's 50-systemd-path.conf replaces PATH after Home
  # Manager's default 10-home-manager.conf. Append personal precedence only
  # after that baseline.
  xdg.configFile."environment.d/90-desktop-path.conf".text = ''
    PATH=${sessionPath}:''${PATH}
  '';

  # KNOWLEDGE: Nested login shells must not append the same paths repeatedly.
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
  # KNOWLEDGE: .profile is greetd's fixed protocol entry; the environment
  # itself remains XDG-managed. Home Manager refuses to overwrite an existing
  # unmanaged file.
  home.file.".profile".source = renderTemplate ../files/session/profile {
    inherit environmentFile;
  };
  home.file.".local/libexec/start-desktop-session" = {
    executable = true;
    source = renderTemplate ../files/libexec/start-desktop-session.sh {
      inherit environmentFile;
      environmentNames = lib.escapeShellArgs (builtins.attrNames desktopEnvironment);
      dbusUpdate = "${pkgs.dbus}/bin/dbus-update-activation-environment";
      systemctl = "${pkgs.systemd}/bin/systemctl";
    };
  };

  # KNOWLEDGE: Bash history is mutable XDG state. Provision the chosen
  # HISTFILE parent with a managed sentinel so Bash can create and update its
  # own history file.
  xdg.stateFile."bash/.keep".text = "";
  # KNOWLEDGE: XAUTHORITY is selected before the graphical session starts, so
  # its parent must already exist rather than relying on an X11 client to
  # create it.
  xdg.stateFile."X11/.keep".text = "";
}
