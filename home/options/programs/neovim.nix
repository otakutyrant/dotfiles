{
  config,
  lib,
  ...
}:

{
  # Neovim remains installed as an unwrapped package by the development module.
  # Keep its complete Lua configuration as source files so it preserves the
  # normal runtime layout under ~/.config/nvim.
  xdg.configFile."nvim" = {
    source = ../../files/config/nvim;
    recursive = true;
  };

  # #WORKAROUND: Clear cached Neovim bytecode when fixed Nix store timestamps can make it look current.
  # Date: 2026-12-18
  # Status: https://github.com/neovim/neovim/blob/master/CONTRIBUTING.md#ai-assisted-work Local upstream draft 0beed001a435b5de6cedb65ad010286e0dcb4797 in /tmp/neovim-kimi-20261218-loader-cache passed separate-process symlink, replacement and rewrite regressions. Human review and refinement are requested before submission. Keep clearing entries until a fix ships.
  # Clear compiled Lua entries during activation because fixed Nix store mtimes
  # can make stale bytecode appear current.
  #
  # Keep the cache directory itself. Home Manager may activate while Neovim is
  # still open, and vim.loader creates this directory only when the loader is
  # enabled. Removing the directory from beneath that process makes the next
  # lazy Lua load, such as the Markdown filetype plugin, fail with ENOENT when
  # it tries to write new bytecode.
  # no-bash-allow: Home Manager activation requires its shell DAG interface.
  home.activation.clearNvimLuacCache = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    nvim_luac_cache=${lib.escapeShellArg "${config.xdg.cacheHome}/nvim/luac"}
    mkdir -p "$nvim_luac_cache"
    find "$nvim_luac_cache" -mindepth 1 -maxdepth 1 -delete
  '';
}
