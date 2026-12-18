{ hostname, ... }:

{
  # DECLARATION: Pin the internal Wi-Fi adapter to the name used by
  # interface-scoped rules and services, even if systemd's default naming
  # policy changes later.
  systemd.network.links."10-internal-wifi" = {
    matchConfig.Path = "pci-0000:07:00.0";
    linkConfig.Name = "wlp7s0";
  };

  networking = {
    hostName = hostname;
    networkmanager = {
      enable = true;
      # DECLARATION: Clash Verge TUN mode handles DNS interception more
      # reliably than the router-provided resolver, so NetworkManager must
      # not replace this list.
      dns = "none";
    };
    # DECLARATION: SSH and LocalSend need their ports only on the Wi-Fi LAN;
    # keep them closed on Docker, Clash's TUN interface, and any future
    # links.
    firewall.interfaces.wlp7s0 = {
      allowedTCPPorts = [
        22
        53317
      ];
      allowedUDPPorts = [ 53317 ];
    };
    nameservers = [
      # EXPLANATION: Try AliDNS, DNSPod and Baidu first. Google and
      # Cloudflare may require Clash in mainland China.
      "223.5.5.5"
      "223.6.6.6"
      "119.29.29.29"
      "180.76.76.76"
      "8.8.8.8"
      "1.1.1.1"
    ];
  };
}
