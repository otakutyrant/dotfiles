{ ... }:

{
  # KNOWLEDGE: NixOS provisions the environment through pam_env early in
  # login. This supplies XIM and XDG defaults to greetd and systemd-user
  # before their independent session process trees start.
  # https://github.com/NixOS/nixpkgs/blob/8ffbc60b79e394393670d18a3c9a6b3d72aac6eb/nixos/modules/config/system-environment.nix
  environment.sessionVariables = import ../../lib/session-environment.nix {
    cacheHome = "$HOME/.cache";
    stateHome = "$HOME/.local/state";
  };
}
