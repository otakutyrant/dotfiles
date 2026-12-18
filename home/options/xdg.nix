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
  # rqbit's stateful server documents POST /torrents for magnet submission.
  # https://github.com/ikatson/rqbit/blob/v9.1.0/README.md#add-torrent-through-http-api
  # The desktop handler starts the service and uses this supported API; the
  # download CLI is intentionally stateless (https://github.com/ikatson/rqbit/pull/403).
  # Keep the source template out of PATH and substitute immutable package paths.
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
  rqbitDesktopEntry = renderTemplate ../files/applications/rqbit.desktop {
    rqbitMagnetHandler = "${home}/.local/libexec/rqbit-magnet-handler";
    systemdRun = "${pkgs.systemd}/bin/systemd-run";
  };
  # #WORKAROUND: Select the bundled Fcitx Qt input module for WPS Writer on XWayland.
  # Date: 2026-12-18
  # Status: https://bbs.wps.cn/topic/104345 Fused-mode input focus remains inconsistent; https://bbs.wps.cn/topic/98111 requests native Wayland support.
  # WPS 12.1.2.29183 selects Qt Compose without an override. The Fcitx
  # recommendation for bundled Qt on Sway is https://fcitx-im.org/wiki/Using_Fcitx_5_on_Wayland#QT_IM_MODULE.
  # In a private dual-output Sway/Fcitx session, the official Writer launcher
  # with only QT_IM_MODULE=fcitx saved Rime's input before and after two focus
  # cycles. The unmodified launcher saved only Latin input. Fused mode skipped
  # all initial IME events with both IBus and Fcitx, then recovered on refocus.
  # Respect the user's separate WPS window-mode preference and retest native
  # text input after an upstream implementation ships.
  wpsDesktopEntries =
    # no-bash-allow: Nix stdenv requires this generated desktop-entry phase.
    pkgs.runCommand "wps-writer-fcitx-desktop-entries"
      { nativeBuildInputs = [ pkgs.desktop-file-utils ]; }
      ''
        mkdir -p "$out"
        substitute ${pkgs.wpsoffice-cn}/share/applications/wps-office-wps.desktop \
          "$out/wps-office-wps.desktop" \
          --replace-fail 'Exec=wps %U' 'Exec=${pkgs.coreutils}/bin/env QT_IM_MODULE=fcitx ${pkgs.wpsoffice-cn}/bin/wps %U'
        substitute ${pkgs.wpsoffice-cn}/share/applications/wps-office-prometheus.desktop \
          "$out/wps-office-prometheus.desktop" \
          --replace-fail 'Exec=wps %F' 'Exec=${pkgs.coreutils}/bin/env QT_IM_MODULE=fcitx ${pkgs.wpsoffice-cn}/bin/wps %F'
        desktop-file-validate "$out/wps-office-wps.desktop" "$out/wps-office-prometheus.desktop"
      '';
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

  # Fcitx gives ~/.config precedence over the system-wide NixOS defaults.
  # Own just the Classic UI file with Home Manager's supported force option
  # so a stale configtool file cannot restore horizontal candidate rows.
  # https://github.com/nix-community/home-manager/blob/475da2fb56cd614867ca5609822d0423463df245/modules/lib/file-type.nix
  # The Fcitx ignoreUserConfig option also disables user dictionary access.
  # Fcitx 5.1.23 loaded the managed vertical layout after a private restart
  # while preserving sibling user data.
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

  # Register rqbit through the profile, whose XDG MIME module builds its
  # desktop database together with the entry.
  home.packages = [
    (pkgs.linkFarm "rqbit-desktop-entry" [
      {
        name = "share/applications/rqbit.desktop";
        path = rqbitDesktopEntry;
      }
    ])
  ];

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
  xdg.dataFile."applications/wps-office-wps.desktop".source =
    "${wpsDesktopEntries}/wps-office-wps.desktop";
  xdg.dataFile."applications/wps-office-prometheus.desktop".source =
    "${wpsDesktopEntries}/wps-office-prometheus.desktop";

  # Rime stores static customizations beside generated databases in the
  # user_data_dir supplied by https://github.com/fcitx/fcitx5-rime/blob/5.1.16/src/rimeengine.cpp
  # https://github.com/rime/home/wiki/UserData documents this shared directory.
  # Own only the four static files so mutable dictionaries remain writable.
  # With librime 1.17.0, replacing those paths and redeploying preserved
  # a generated user database byte-for-byte and subsequent composition passed.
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
