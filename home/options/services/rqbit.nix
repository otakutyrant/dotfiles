{
  config,
  pkgs,
  ...
}:

let
  home = config.home.homeDirectory;
in
{
  # DECLARATION: Keep rqbit's HTTP API and torrent session alive for the
  # whole graphical login. The download directory is also rqbit's default
  # output directory.
  systemd.user.services.rqbit = {
    Unit = {
      Description = "rqbit BitTorrent server";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p ${home}/Downloads";
      # #WORKAROUND: Bind rqbit to Wi-Fi because DHT fails through the Clash TUN route.
      # Date: 2026-12-18
      # Status: Pending. Live rqbit 9.1.0 obtained 90 Good nodes with the corrected named bootstrap DNS and Wi-Fi binding. The unbound Global-mode route obtained zero Good nodes; prior Rule-mode gVisor testing also failed. Recheck an intended unbound route before removing the binding.
      # KNOWLEDGE: Exclude dht.transmissionbt.com and dht.libtorrent.org from
      # Clash fake-IP DNS and use trusted DoH. Verify profiles with nur
      # test-rqbit-dht. Some peers accept only uTP.
      ExecStart = builtins.concatStringsSep " " [
        "${pkgs.rqbit}/bin/rqbit"
        "--bind-device wlp7s0"
        "--experimental-enable-utp-listen"
        "server start ${home}/Downloads"
      ];
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
