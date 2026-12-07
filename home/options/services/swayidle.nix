{ pkgs, ... }:

{
  services.swayidle = {
    enable = true;
    events = {
      # Ironbar can remain alive with invalid Wayland surfaces after suspend,
      # which prevents its systemd restart policy from taking effect. Let the
      # compositor restore its outputs first, then recreate the panel.
      after-resume = "${pkgs.coreutils}/bin/sleep 2 && ${pkgs.systemd}/bin/systemctl --user restart ironbar.service";
    };
    # Lock after ten minutes, then power off the displays until input resumes.
    timeouts = [
      {
        timeout = 600;
        # Do not wrap with noNetwork: pam_unix needs setuid unix_chkpwd, which
        # Bubblewrap disables in its user namespace and nosuid mounts.
        command = "${pkgs.swaylock}/bin/swaylock -f";
      }
      {
        timeout = 601;
        command = "${pkgs.sway}/bin/swaymsg 'output * power off'";
        resumeCommand = "${pkgs.sway}/bin/swaymsg 'output * power on'";
      }
    ];
  };
}
