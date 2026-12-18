{
  config,
  lib,
  pkgs,
  ...
}:

let
  home = config.home.homeDirectory;
  noNetwork = pkgs.callPackage ../../lib/no-network.nix { };
  renderTemplate = import ../../lib/render-template.nix { inherit pkgs; };
  # KNOWLEDGE: The download CLI is stateless. Submit magnets to the
  # persistent server through POST /torrents
  # (https://github.com/ikatson/rqbit/pull/403).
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
  # #WORKAROUND: Use WPS independent windows while fused-mode IME focus is unreliable.
  # Date: 2026-12-18
  # Status: https://bbs.wps.cn/topic/104345 Fused mode skipped initial IME events with both IBus and Fcitx, then recovered on refocus. https://bbs.wps.cn/topic/98111 requests native Wayland support.
  # KNOWLEDGE: WPS saves window mode separately. Its bundled Qt defaults to
  # Compose, so both Writer launchers must select Fcitx for Rime input.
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
  home.file.".local/libexec/rqbit-magnet-handler" = {
    source = rqbitMagnetHandler;
    executable = true;
  };
  home.file.".local/libexec/screenshot_delay.nu".source = ../files/libexec/screenshot_delay.nu;
  home.file.".local/libexec/launch-kitty.nu".source = launchKitty;

  # KNOWLEDGE: The menu, CLI and daemon must use the same Unix socket.
  xdg.configFile."clipcat/clipcatd.toml".source =
    renderTemplate ../files/config/clipcat/clipcatd.toml
      {
        historyFile = "${config.xdg.cacheHome}/clipcat/clipcatd-history";
      };
  xdg.configFile."clipcat/clipcatctl.toml".source = ../files/config/clipcat/clipcatctl.toml;
  xdg.configFile."clipcat/clipcat-menu.toml".source = ../files/config/clipcat/clipcat-menu.toml;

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

  # KNOWLEDGE: User settings override system defaults. Force only the Classic
  # UI file because ignoreUserConfig also disables user dictionaries.
  xdg.configFile."fcitx5/conf/classicui.conf" = {
    force = true;
    text = ''
      Vertical Candidate List=True
      WheelForPaging=True
      Font="Sarasa Fixed SC 22"
    '';
  };

  # KNOWLEDGE: Start awww directly to restore its per-monitor cache.
  # Waytrogen 1.0.1 can empty its saved wallpaper list on login.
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

  # KNOWLEDGE: Register rqbit through the profile, whose XDG MIME module
  # builds its desktop database together with the entry.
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

  # KNOWLEDGE: Rime stores generated databases beside static customizations.
  # Manage individual files so user dictionaries stay writable.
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

  xdg.userDirs.enable = true;
  xdg.userDirs.createDirectories = true;
  # KNOWLEDGE: xdg-user-dirs may create this file before Home Manager manages
  # it.
  xdg.configFile."user-dirs.dirs".force = true;
}
