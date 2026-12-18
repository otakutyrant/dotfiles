{
  config,
  pkgs,
  ...
}:

let
  noNetwork = pkgs.callPackage ../../lib/no-network.nix { };
  # #WORKAROUND: Pin Wayshot for the BGR888 stride fix and install its Nushell completion.
  # Date: 2026-12-18
  # Status: https://github.com/NixOS/nixpkgs/pull/600200 Open with approvals from id3v1669 and Guelakais. Its actual 1.7.1 recipe builds against the stable pin with completions enabled and disabled, and the enabled build installs a byte-identical generated Nushell completion. Master and current unstable contain https://github.com/NixOS/nixpkgs/commit/a7a3bbd26eb36423b4b3a202f31ddd39193240ee for the version update, superseding the conflicting https://github.com/NixOS/nixpkgs/pull/586575. Both locked pins and current stable still select 1.6.0. Keep the override until the chosen pin includes both fixes.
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
    # #WORKAROUND: Use local WPS Writer XWayland launchers with IBus to reach Fcitx5 on Sway.
    # Date: 2026-12-18
    # Status: Pending. Pinned WPS 12.1.2.29183 loaded qxcb even with QT_QPA_PLATFORM=wayland, and loaded the IBus plugin on private Sway/Fcitx. Fresh Writer and Prometheus both opened a focused Software License Agreement and Privacy Policy dialog that blocked document testing. A user must review the agreement and verify document composition and focus across integrated and independent windows before changing the launchers.
    # The user-local Writer and Prometheus launchers select IBus and enable its
    # portal. Retest without the Qt input module override when WPS ships native
    # Wayland text input. Direct Fcitx5 also worked in independent window mode.
    # Verify focus changes before adopting integrated mode.
    pkgs.wpsoffice-cn
    (noNetwork pkgs.local.wkeys) # On-screen Wayland keyboard, Rust-powered.
    pkgs.wechat
    pkgs.ticktick # Time management client.
    pkgs.typora # Markdown editor and reader; includes its desktop entry.
    pkgs.qt6Packages.fcitx5-configtool
    pkgs.local.nutstore # Sync client.
    (noNetwork pkgs.waytrogen) # Wallpaper chooser, Rust-powered.
    (noNetwork pkgs.pwvucontrol) # Graphical mixer for PipeWire, Rust-powered.
    (noNetwork pkgs.pinta) # Simple local image editor.
    pkgs.networkmanagerapplet # NetworkManager tray applet and its nm-signal icons.
    pkgs.local.nmrs # GTK4 NetworkManager frontend.

    # Wayland
    pkgs.local.ironbar # GTK4 panel; sliding tray submenus rely on Sway 1.12.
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
    (noNetwork pkgs.mpvpaper) # Video wallpaper renderer used by dynamic-wallpaper.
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
