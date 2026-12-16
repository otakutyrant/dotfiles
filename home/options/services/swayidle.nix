{ pkgs, ... }:

{
  services.swayidle = {
    enable = true;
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
