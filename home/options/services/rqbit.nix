{
  config,
  pkgs,
  ...
}:

let
  home = config.home.homeDirectory;
in
{
  # Keep rqbit's HTTP API and torrent session alive for the whole graphical
  # login. The download directory is also rqbit's default output directory.
  systemd.user.services.rqbit = {
    Unit = {
      Description = "rqbit BitTorrent server";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p ${home}/Downloads";
      # #WORKAROUND: Use real bootstrap addresses and bind rqbit to Wi-Fi because Clash disrupts DHT UDP.
      # Date: 2026-12-18
      # Status: Pending. Retain the working local network policy. Verify DHT bootstrap using the named servers and default routing with Clash active before dropping the real addresses or Wi-Fi binding.
      # Clash's fake-IP DNS maps the default DHT bootstrap hostnames into
      # 198.18.0.0/16, where rqbit cannot complete its UDP bootstrap. Use the
      # bootstrap servers' real IPv4 addresses. Bind rqbit to the physical
      # Wi-Fi interface so DHT UDP bypasses Clash's unreliable gVisor TUN path.
      # uTP is still experimental in rqbit, but enabling it allows metadata
      # discovery from peers that do not accept BitTorrent connections over TCP.
      ExecStart = builtins.concatStringsSep " " [
        "${pkgs.rqbit}/bin/rqbit"
        "--bind-device wlp7s0"
        "--experimental-enable-utp-listen"
        "--dht-bootstrap-addrs 185.157.221.247:25401,87.98.162.88:6881,212.129.33.59:6881"
        "server start ${home}/Downloads"
      ];
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
