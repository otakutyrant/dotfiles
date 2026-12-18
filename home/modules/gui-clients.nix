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
  home.packages = [
    config.programs.kitty.package
    pkgs.rofi
    pkgs.wpsoffice-cn
    (noNetwork pkgs.local.wkeys)
    pkgs.wechat
    pkgs.ticktick
    pkgs.typora
    pkgs.qt6Packages.fcitx5-configtool
    pkgs.local.nutstore
    (noNetwork pkgs.waytrogen)
    (noNetwork pkgs.pwvucontrol)
    (noNetwork pkgs.pinta)
    # EXPLANATION: The applet package also supplies nm-signal icons.
    pkgs.networkmanagerapplet
    pkgs.local.nmrs

    # Wayland
    pkgs.local.ironbar
    pkgs.swayidle
    # KNOWLEDGE: Keep swaylock outside noNetwork: pam_unix needs setuid
    # unix_chkpwd.
    pkgs.swaylock
    (noNetwork wayshot)
    (noNetwork pkgs.local.waysip)
    (noNetwork pkgs.wl-clipboard-rs)
    # EXPLANATION: Used to send Ctrl+V after selecting a Clipcat item from
    # the menu.
    (noNetwork pkgs.local.wdotool)
    (noNetwork pkgs.awww)
    (noNetwork pkgs.mpvpaper)
    (noNetwork pkgs.local.nwg-notifications)

    # GNOME
    pkgs.nautilus
    pkgs.file-roller
    pkgs.baobab
    pkgs.gnome-system-monitor
    pkgs.gnome-text-editor
    pkgs.papers
  ];
}
