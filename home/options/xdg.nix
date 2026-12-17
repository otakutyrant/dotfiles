{
  config,
  lib,
  pkgs,
  ...
}:

let
  home = config.home.homeDirectory;
  noNetwork = pkgs.callPackage ../../lib/no-network.nix { };
  # Raw templates keep application-native syntax out of Nix. The shared helper
  # fills in package executables and evaluated XDG paths while building the
  # profile, avoiding hardcoded default locations in deployed configuration.
  renderTemplate = import ../../lib/render-template.nix { inherit pkgs; };
  # #WORKAROUND: Send magnet downloads through rqbit's HTTP API after removal of the submit CLI.
  # Date: 2026-12-18
  # Status: https://github.com/ikatson/rqbit#add-torrent-through-http-api Pinned 9.1.0 exposes stateless download in CLI help and documents HTTP submission. Keep the bridge until a client command can target the existing server.
  # Retire this bridge when a supported CLI can submit to the running server.
  # rqbit 9 no longer has a CLI option for submitting downloads to a running
  # server, so bridge desktop magnet links to its HTTP API. Keep the source
  # template out of PATH and substitute only immutable package paths.
  rqbitMagnetHandler = renderTemplate ../files/libexec/rqbit_magnet_handler.nu {
    curl = "${pkgs.curl}/bin/curl";
    notifySend = "${pkgs.libnotify}/bin/notify-send";
    nu = "${pkgs.nushell}/bin/nu";
    systemctl = "${pkgs.systemd}/bin/systemctl";
  };
  launchKitty = renderTemplate ../files/libexec/launch-kitty.nu {
    herdr = "${pkgs.herdr}/bin/herdr";
    kitty = "${lib.getExe config.programs.kitty.package}";
    swaymsg = "${pkgs.sway}/bin/swaymsg";
  };
in
{
  # libexec holds helpers that are invoked by their owner rather than directly
  # from an interactive shell, so these files do not need to be on PATH.
  home.file.".local/libexec/rqbit-magnet-handler" = {
    source = rqbitMagnetHandler;
    executable = true;
  };
  home.file.".local/libexec/screenshot_delay.nu".source = ../files/libexec/screenshot_delay.nu;
  home.file.".local/libexec/launch-kitty.nu".source = launchKitty;

  # Clipcat has separate configuration files for its clipboard daemon and
  # clients. Keep their Unix socket paths in sync so the menu and CLI can talk
  # to the daemon started by Sway.
  xdg.configFile."clipcat/clipcatd.toml".source =
    renderTemplate ../files/config/clipcat/clipcatd.toml
      {
        historyFile = "${config.xdg.cacheHome}/clipcat/clipcatd-history";
      };
  xdg.configFile."clipcat/clipcatctl.toml".source = ../files/config/clipcat/clipcatctl.toml;
  xdg.configFile."clipcat/clipcat-menu.toml".source = ../files/config/clipcat/clipcat-menu.toml;

  # Source desktop-environment files that do not have a more focused Home
  # Manager option while retaining their standard XDG locations.
  xdg.configFile."mimeapps.list".source = ../files/config/mimeapps.list;
  xdg.configFile."sway/config".source = renderTemplate ../files/config/sway/config {
    cursorTheme = config.home.pointerCursor.name;
    cursorSize = toString config.home.pointerCursor.size;
    launchKitty = "${home}/.local/libexec/launch-kitty.nu";
    flock = "${pkgs.util-linux}/bin/flock";
    nu = "${pkgs.nushell}/bin/nu";
  };
  xdg.configFile."ironbar/config.toml".source = renderTemplate ../files/config/ironbar/config.toml {
    dynamicWallpaper = "${home}/.local/bin/dynamic-wallpaper";
    gpuStatus = "${home}/.local/libexec/gpu_status.nu";
  };
  xdg.configFile."ironbar/style.css".source = ../files/config/ironbar/style.css;
  xdg.configFile."wired" = {
    source = ../files/config/wired;
    recursive = true;
  };

  # #WORKAROUND: Force the user Fcitx Classic UI config so stale settings cannot override the vertical list.
  # Date: 2026-12-18
  # Status: Pending. Fcitx still gives the user Classic UI file precedence. Keep the managed file until a supported migration can preserve the vertical list with existing user settings.
  # Fcitx gives ~/.config precedence over the system-wide configuration from
  # NixOS. Manage the Classic UI preferences here so a stale configtool file
  # cannot restore the wide horizontal candidate row across monitor edges.
  xdg.configFile."fcitx5/conf/classicui.conf" = {
    force = true;
    text = ''
      Vertical Candidate List=True
      WheelForPaging=True
      Font="Sarasa Fixed SC 22"
    '';
  };

  # Start programs through XDG autostart when they have no Home Manager or
  # NixOS service option. Start awww once so it restores its per-monitor cache;
  # Waytrogen 1.0.1 can rewrite its saved wallpaper list to empty on login.
  # The editor entry keeps opening the configured scratchpad file.
  xdg.autostart = {
    enable = true;
    entries = [ "${pkgs.wechat}/share/applications/wechat.desktop" ];
  };
  xdg.configFile."autostart/awww-daemon.desktop".source =
    renderTemplate ../files/config/autostart/awww-daemon.desktop
      {
        awwwDaemon = "${noNetwork pkgs.awww}/bin/awww-daemon";
      };
  xdg.configFile."autostart/gnome-text-editor-scratchpad.desktop".source =
    renderTemplate ../files/config/autostart/gnome-text-editor-scratchpad.desktop
      {
        gnomeTextEditor = "${pkgs.gnome-text-editor}/bin/gnome-text-editor";
        scratchpad = "${home}/Nutstore Files/Nutstore/scratchpad";
      };

  # Register rqbit as the default handler for magnet links. It submits links to
  # the persistent rqbit user service defined in the main Home Manager profile.
  xdg.dataFile."applications/rqbit.desktop".source =
    renderTemplate ../files/applications/rqbit.desktop
      {
        rqbitMagnetHandler = "${home}/.local/libexec/rqbit-magnet-handler";
        systemdRun = "${pkgs.systemd}/bin/systemd-run";
      };

  xdg.dataFile."applications/poweroff.desktop".source = ../files/applications/poweroff.desktop;
  xdg.dataFile."applications/reboot.desktop".source = ../files/applications/reboot.desktop;
  xdg.dataFile."applications/screenshot-all-monitors.desktop".source =
    renderTemplate ../files/applications/screenshot-all-monitors.desktop
      {
        nu = "${pkgs.nushell}/bin/nu";
        screenshotDelay = "${home}/.local/libexec/screenshot_delay.nu";
      };
  xdg.dataFile."applications/screenshot-delay.desktop".source =
    renderTemplate ../files/applications/screenshot-delay.desktop
      {
        nu = "${pkgs.nushell}/bin/nu";
        screenshotDelay = "${home}/.local/libexec/screenshot_delay.nu";
      };
  xdg.dataFile."applications/sleep.desktop".source = ../files/applications/sleep.desktop;

  # #WORKAROUND: Refresh GTK's per-user MIME cache after Home Manager links desktop entries.
  # Date: 2026-12-18
  # Status: Pending. An isolated GIO test found the magnet handler only after rebuilding the per-user MIME cache. Keep the refresh until Home Manager updates that cache after linking entries.
  # Desktop files under ~/.local/share are linked after Home Manager builds its
  # package profile, so refresh the per-user cache once those links are in
  # place. GTK's application chooser otherwise keeps an older mimeinfo.cache
  # and can report that no application supports a newly added URI scheme.
  # no-bash-allow: Home Manager activation requires its shell DAG interface.
  home.activation.updateUserDesktopDatabase = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${noNetwork pkgs.desktop-file-utils}/bin/update-desktop-database ${lib.escapeShellArg "${config.xdg.dataHome}/applications"}
  '';

  # #WORKAROUND: Replace only static Rime config files so activation preserves generated dictionaries.
  # Date: 2026-12-18
  # Status: Pending. Keep managing only the four static files. Verify a supported separate config path preserves customizations and generated dictionaries before dropping the individual links.
  # Rime stores static configuration beside generated databases. Force only
  # these paths so activation does not replace mutable user dictionaries.
  xdg.dataFile."fcitx5/rime/default.custom.yaml" = {
    source = ../files/rime/default.custom.yaml;
    force = true;
  };
  xdg.dataFile."fcitx5/rime/fcitx5.custom.yaml" = {
    source = ../files/rime/fcitx5.custom.yaml;
    force = true;
  };
  xdg.dataFile."fcitx5/rime/terra_pinyin.custom.yaml" = {
    source = ../files/rime/terra_pinyin.custom.yaml;
    force = true;
  };
  xdg.dataFile."fcitx5/rime/terra_pinyin.extended.dict.yaml" = {
    source = ../files/rime/terra_pinyin.extended.dict.yaml;
    force = true;
  };

  # Manage and create the default user directories consumed by applications.
  xdg.userDirs.enable = true;
  xdg.userDirs.createDirectories = true;
  # xdg-user-dirs may create this file before Home Manager manages it.
  xdg.configFile."user-dirs.dirs".force = true;
}
