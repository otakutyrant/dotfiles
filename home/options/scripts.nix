{ config, pkgs, ... }:

let
  secretTool = "${pkgs.callPackage ../../lib/no-network.nix { } pkgs.libsecret}/bin/secret-tool";
  renderTemplate = import ../../lib/render-template.nix { inherit pkgs; };
  dynamicWallpaper = renderTemplate ../files/libexec/dynamic_wallpaper.nu {
    mpvpaper = "${pkgs.callPackage ../../lib/no-network.nix { } pkgs.mpvpaper}/bin/mpvpaper";
    nu = "${pkgs.nushell}/bin/nu";
    systemctl = "${pkgs.systemd}/bin/systemctl";
    systemdRun = "${pkgs.systemd}/bin/systemd-run";
    wallpaperDirectory = "${config.home.homeDirectory}/Videos/Dynamic Wallpapers";
  };
in
{
  # Install personal executable scripts explicitly instead of discovering an
  # old Stow directory tree from the main Home Manager configuration.
  home.file.".local/bin" = {
    source = ../files/bin;
    recursive = true;
  };

  # These launchers need evaluated paths; keep their source templates separate
  # from scripts installed verbatim so no profile layout or XDG default leaks
  # into the raw source.
  home.file.".local/bin/gh" = {
    source = pkgs.replaceVars ../files/libexec/gh.nu {
      inherit secretTool;
      nu = "${pkgs.nushell}/bin/nu";
      gh = "${pkgs.gh}/bin/gh";
    };
    executable = true;
  };
  home.file.".local/bin/sandbox" = {
    source = pkgs.replaceVars ../files/libexec/sandbox.nu {
      inherit secretTool;
      python = "${pkgs.python3}/bin/python3";
      credentialHandoff = "${../files/libexec/sandbox_bwrap.py}";
    };
    executable = true;
  };
  home.file.".local/bin/codeql" = {
    source = pkgs.replaceVars ../files/libexec/codeql.nu {
      codeql = "${pkgs.codeql}/bin/codeql";
      cacheHome = config.xdg.cacheHome;
    };
    executable = true;
  };
  home.file.".local/bin/nvidia-settings" = {
    source = pkgs.replaceVars ../files/libexec/nvidia-settings.nu {
      configHome = config.xdg.configHome;
    };
    executable = true;
  };
  home.file.".local/bin/dynamic-wallpaper" = {
    source = dynamicWallpaper;
    executable = true;
  };
}
