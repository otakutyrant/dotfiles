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
      # Status: Pending. Fake-IP DNS produced zero routing nodes in isolated tests. Verify named bootstrap hosts and unbound versus Wi-Fi-bound routing with Clash active in a separately authorized fresh DHT session.
      # Source: https://github.com/ikatson/rqbit/blob/v9.1.0/crates/dht/src/dht.rs#L997-L1018
      # In private rqbit 9.1.0 tests, both default names resolving to real
      # addresses and explicit real addresses learned two Good DHT nodes with
      # and without interface binding. Fake-IP answers reached UDP sinks (two
      # drops, zero nodes) under both modes. Binding alone did not repair DNS.
      # Keep the real bootstrap IPv4 addresses and physical Wi-Fi interface.
      # The synthetic test cannot establish the live Clash TUN route or actual
      # bootstrap reachability; test named servers with real DNS and then
      # default routing in a separately authorized live or equivalent setup.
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
