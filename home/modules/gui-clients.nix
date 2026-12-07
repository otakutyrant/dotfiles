{
  config,
  pkgs,
  ...
}:

let
  noNetwork = pkgs.callPackage ../../lib/no-network.nix { };
  withFcitxQt = pkgs.callPackage ../../lib/wrap-with-fcitx-qt.nix { };
  # Keep the released BGR888 stride fix and Nushell completion until both are
  # available from the pinned nixpkgs package.
  wayshot = pkgs.wayshot.overrideAttrs (previous: {
    version = "1.7.1";
    src = pkgs.fetchFromGitHub {
      owner = "waycrate";
      repo = "wayshot";
      rev = "v1.7.1-wayshot";
      hash = "sha256-UXDOK3GD1v+ZiNQ98Q22TnU+bSLAliiskAj4iCThRFY=";
    };
    cargoHash = "sha256-abkedmr1tbrPVa1yp8mIlOciVbmAqN3A6Tz7HVGn5SY=";
    # no-bash-allow: Nix stdenv runs the completion installation phase through its shell interface.
    postInstall = (previous.postInstall or "") + ''
      installShellCompletion --cmd wayshot \
        --nushell <($out/bin/wayshot --completions nushell)
    '';
  });
in
{
  # GUI applications that do not belong to the GNOME client group.
  home.packages = [
    config.programs.kitty.package # GPU-accelerated terminal emulator.
    pkgs.rofi # Wayland application launcher and dmenu-compatible picker.
    (withFcitxQt {
      package = pkgs.wpsoffice-cn;
      executables = [
        "et"
        "wpp"
        "wps"
        "wpspdf"
      ];
    }) # Qt office suite; Sway needs Fcitx's Qt input module.
    (noNetwork pkgs.local.wkeys) # On-screen Wayland keyboard, Rust-powered.
    (withFcitxQt {
      package = pkgs.wechat;
      executables = [ "wechat" ];
      # The AppImage runs in an FHS sandbox, where it cannot discover the
      # desktop cursor theme.  Set the complete cursor configuration on the
      # executable so it precisely matches Sway without needing a logout.
      extraWrapperArgs = [
        "--set"
        "XCURSOR_PATH"
        "${config.home.pointerCursor.package}/share/icons"
        "--set"
        "XCURSOR_THEME"
        config.home.pointerCursor.name
        "--set"
        "XCURSOR_SIZE"
        (toString config.home.pointerCursor.size)
      ];
    }) # WeChat bundles the Fcitx Qt plugin but only enables it via QT_IM_MODULE.
    pkgs.ticktick # Time management client.
    pkgs.typora # Markdown editor and reader; includes its desktop entry.
    (withFcitxQt {
      package = pkgs.qt6Packages.fcitx5-configtool;
      executables = [
        "fcitx5-config-qt"
        "fcitx5-migrator"
        "kbd-layout-viewer5"
      ];
    }) # Qt configuration interfaces need the same Sway-specific override.
    pkgs.local.nutstore # Sync client.
    (noNetwork pkgs.waytrogen) # Wallpaper chooser, Rust-powered.
    (noNetwork pkgs.pwvucontrol) # Graphical mixer for PipeWire, Rust-powered.
    (noNetwork pkgs.photocraft) # Rust image editor with layered PSD support.
    pkgs.networkmanagerapplet # NetworkManager tray applet and its nm-signal icons.
    pkgs.local.nmrs # GTK4 NetworkManager frontend.
    pkgs.local.omasend # Trial LocalSend-compatible client; launch it only while LocalSend is stopped.
    pkgs.qbittorrent # Bittorrent client.

    # Wayland
    pkgs.ironbar # GTK4 panel; sliding tray submenus rely on Sway 1.12.
    pkgs.swayidle # Idle timeout manager used by the Home Manager service.
    # Keep swaylock outside noNetwork: pam_unix needs setuid unix_chkpwd.
    pkgs.swaylock # Screen locker invoked by Sway key bindings and idle timeouts.
    (noNetwork wayshot)
    # Rust selector used for click-to-monitor and drag-to-region screenshots.
    (noNetwork pkgs.local.waysip)
    # Provides wl-copy/wl-paste and wl-clip, which is similar to xclip on Wayland.
    (noNetwork pkgs.wl-clipboard-rs)
    # Used to send Ctrl+V after selecting a Clipcat item from the menu.
    (noNetwork pkgs.local.wdotool)
    (noNetwork pkgs.awww) # Rust wallpaper daemon used by Waytrogen.
    (noNetwork pkgs.local.nwg-notifications) # Patched notification daemon with readable action buttons.

    # GNOME
    pkgs.nautilus # File manager.
    pkgs.file-roller # GUI archiver.
    pkgs.baobab # Disk analyser.
    pkgs.gnome-system-monitor # System monitor.
    pkgs.gnome-text-editor # GUI editor.
    pkgs.papers # Document viewer.
  ];
}
