{ config, pkgs, ... }:

let
  home = config.home.homeDirectory;
in
{
  home.file.".local/libexec/image_resize_daemon.nu".source =
    ../../files/libexec/image_resize_daemon.nu;

  systemd.user.services.image-resize-daemon = {
    Unit = {
      Description = "Upscale small images under ${home}";
      After = [ "default.target" ];
    };

    Service = {
      Type = "simple";
      ExecStart = "${pkgs.nushell}/bin/nu ${home}/.local/libexec/image_resize_daemon.nu --root ${home} --target-short-side 800 --interval 5";
      Restart = "always";
      RestartSec = 5;
    };

    Install.WantedBy = [ "default.target" ];
  };
}
