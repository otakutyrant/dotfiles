# Serve key-authenticated SSH for the owner's Herdr iOS connection.

{ username, ... }:

{
  services.openssh = {
    enable = true;
    # The Wi-Fi firewall rule owns LAN exposure; avoid opening every interface.
    openFirewall = false;
    settings = {
      AllowUsers = [ username ];
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };
}
