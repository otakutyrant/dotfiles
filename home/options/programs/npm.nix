{ config, ... }:

{
  programs.npm = {
    enable = true;
    settings = {
      # KNOWLEDGE: home.preferXdgDirectories moves npmrc. The cache needs its
      # own setting.
      cache = "${config.xdg.cacheHome}/npm";
      # DECLARATION: Use the USTC registry mirror for faster package metadata
      # and downloads.
      registry = "https://npmreg.proxy.ustclug.org/";
    };
  };

}
