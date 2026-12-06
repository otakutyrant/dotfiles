{ config, pkgs, ... }:

let
  noNetwork = pkgs.callPackage ../../../lib/no-network.nix { };
  withFcitxQt = pkgs.callPackage ../../../lib/wrap-with-fcitx-qt.nix { };
  # Home Manager calls Anki's withAddons function after reading this package.
  # Wrap that final package so the add-on and Fcitx wrappers are both retained.
  ankiWithFcitx = pkgs.anki.overrideAttrs (oldAttrs: {
    passthru = (oldAttrs.passthru or { }) // {
      withAddons =
        addons:
        withFcitxQt {
          package = pkgs.anki.withAddons addons;
          executables = [
            "anki"
            "ankiw"
          ];
        };
    };
  });
in
{
  # Programs that only need Home Manager's default configuration belong here;
  # programs with additional settings live in focused sibling modules.
  programs.anki = {
    enable = true;
    package = ankiWithFcitx;
  };
  programs.btop.enable = true; # System monitor; show the host's network interfaces.
  programs.calibre = {
    enable = true;
    package = withFcitxQt {
      package = pkgs.calibre;
      executables = [
        "calibre"
        "ebook-edit"
        "ebook-viewer"
        "lrfviewer"
      ];
    };
  };
  programs.fd = {
    enable = true;
    package = noNetwork pkgs.fd;
  }; # Friendly alternative to find.
  programs.google-chrome.enable = true;
  programs.firefox.enable = true;
  programs.obs-studio = {
    enable = true;
    package = withFcitxQt {
      package = pkgs.obs-studio;
      executables = [ "obs" ];
      # OBS 32.1.2 crashes in its Wayland keyboard modifier handler under Sway,
      # including in Safe Mode. XWayland allows normal startup with Fcitx input.
      extraWrapperArgs = [
        "--set"
        "QT_QPA_PLATFORM"
        "xcb"
      ];
    };
  };
  programs.ripgrep = {
    enable = true;
    package = noNetwork pkgs.ripgrep;
  }; # Grep alternative.
  programs.yt-dlp.enable = true; # YouTube downloader.

  # Anki's module owns this file through home.file, so merge force through that
  # same option while deriving its target from XDG_DATA_HOME.
  home.file."${config.xdg.dataHome}/Anki2/prefs21.db".force = true;
}
