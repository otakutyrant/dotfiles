{ config, lib, ... }:

let
  cfg = config.programs.anki;
in
{
  options.programs.anki.prefsFile.force = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = ''
      Whether Home Manager may replace an existing Anki preferences database
      at the XDG data directory during activation.
    '';
  };

  # Home Manager's Anki module declares prefs21.db as a managed file without
  # exposing its file attributes. Keep conflict behavior with the Anki options.
  config.home.file."${config.xdg.dataHome}/Anki2/prefs21.db".force = cfg.prefsFile.force;
}
