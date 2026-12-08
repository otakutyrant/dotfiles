{ pkgs, ... }:

{
  # Install the hook and its system-wide Git setting together. Both /etc files
  # are root-owned, so an ordinary user cannot edit the shared guard in place.
  environment.etc."git-hooks/pre-push" = {
    source = ../files/git-hooks/pre-push;
    mode = "0755";
  };
  environment.etc."gitconfig".source = ../files/gitconfig;

  # Keep sudo password-protected and provide polkit for graphical elevation.
  security.sudo.wheelNeedsPassword = true;
  security.polkit.enable = true;
  # These actions authenticate the caller only; the coding agents never run
  # through pkexec or gain another UID. No retained authorization is requested.
  # Polkit discovers actions in the system profile's share/polkit-1 tree.
  environment.systemPackages = [
    (pkgs.linkFarm "agent-launch-polkit-policy" [
      {
        name = "share/polkit-1/actions/org.otakutyrant.agent-launch.policy";
        path = ../files/polkit-1/actions/org.otakutyrant.agent-launch.policy;
      }
    ])
  ];
  # Swaylock and greetd both use Linux-PAM for authentication.
  security.pam.services.swaylock = { };

  # Give supported game controllers the device permissions expected by games.
  services.udev.packages = [ pkgs.game-devices-udev-rules ];
  # Grant the dedicated group access only to wdotool's virtual input device.
  users.groups.uinput = { };
  services.udev.extraRules = ''
    KERNEL=="uinput", GROUP="uinput", MODE="0660", OPTIONS+="static_node=uinput"
  '';
}
