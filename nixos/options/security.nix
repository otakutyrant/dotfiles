{ pkgs, ... }:

{
  # KNOWLEDGE: Install the hook and its system-wide Git setting together.
  # Both /etc files are root-owned, so an ordinary user cannot edit the
  # shared guard in place.
  environment.etc."git-hooks/pre-push" = {
    source = ../files/git-hooks/pre-push;
    mode = "0755";
  };
  environment.etc."gitconfig".source = ../files/gitconfig;

  # DECLARATION: Use systemd's polkit-authenticated run0 and keep password
  # checks enabled. Disable sudo so it is not installed alongside the
  # selected elevation path.
  security.run0.enable = true;
  security.run0.wheelNeedsPassword = true;
  security.sudo.enable = false;
  security.polkit.enable = true;
  security.pam.services.swaylock = { };

  # EXPLANATION: Give supported game controllers the device permissions
  # expected by games.
  services.udev.packages = [ pkgs.game-devices-udev-rules ];
  # DECLARATION: Grant the dedicated group access only to wdotool's virtual
  # input device.
  users.groups.uinput = { };
  services.udev.extraRules = ''
    KERNEL=="uinput", GROUP="uinput", MODE="0660", OPTIONS+="static_node=uinput"
  '';
}
