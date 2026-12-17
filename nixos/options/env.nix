{ ... }:

{
  # #WORKAROUND: Set the PAM session environment so launchers and Sway receive XIM settings.
  # Date: 2026-12-18
  # Status: Permanent. The supported PAM session option supplies XIM settings to greetd and systemd-user before their independent process trees start.
  # Both greetd and systemd-user read the PAM environment before starting their
  # independent process trees. Setting only environment.variables reaches the
  # profile-loaded Sway session but leaves launcher services without XIM.
  environment.sessionVariables = import ../../lib/session-environment.nix {
    cacheHome = "$HOME/.cache";
    stateHome = "$HOME/.local/state";
  };
}
