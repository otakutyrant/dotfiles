{
  lib,
  ...
}:

let
  importModules = import ../lib/import-modules.nix { inherit lib; };
in
{
  imports = [ ./hardware-configuration.nix ] ++ importModules ./modules ++ importModules ./options;

  system.stateVersion = "26.05";
}
