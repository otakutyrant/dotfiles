{
  config,
  lib,
  pkgs,
  ...
}:

{
  # Editors, language tooling, compilers, and developer services.
  home.packages = [
    ## Editor
    pkgs.neovim
    pkgs.python3Packages.pynvim

    ## Agent
    # Install the locally packaged Kimi Code CLI. It provides the `kimi`
    # command and replaces the legacy Python-based kimi-cli.
    config.programs.codex.package # Codex CLI.
    ((pkgs.chatgpt.override { codex = null; }).overrideAttrs (previous: {
      # GUI launches may lack the shell's CODEX_HOME. Keep the existing
      # Electron profile when switching to the release's ChatGPT package.
      # no-bash-allow: Nix stdenv runs the wrapper phase through its shell interface.
      postFixup = ''
        gappsWrapperArgs+=(--set-default CODEX_HOME ${lib.escapeShellArg config.home.sessionVariables.CODEX_HOME})
        gappsWrapperArgs+=(--set-default CODEX_ELECTRON_USER_DATA_PATH ${lib.escapeShellArg "${config.xdg.configHome}/Codex"})
      ''
      + (previous.postFixup or "");
    })) # ChatGPT desktop app; retain the existing Electron profile.
    pkgs.local.cindy # Cindy desktop agent (international edition).
    # Intentionally use unstable for bleeding-edge OpenCode releases and features.
    pkgs.unstable.opencode # Open AI harness.

    ## Database
    pkgs.postgresql
    pkgs.prisma-engines # Provides Prisma schema-engine for NixOS.
    pkgs.prisma-language-server

    ## Python
    pkgs.python3
    pkgs.uv # Package manager.

    ## TypeScript
    pkgs.typescript
    # Stay on pnpm 10 for Kimi Code compatibility while receiving security fixes.
    pkgs.pnpm_10 # NPM package manager.
    pkgs.typescript-language-server
    pkgs.vscode-langservers-extracted
    pkgs.tailwindcss-language-server

    ## Rust
    pkgs.rustup

    ## C/C++
    pkgs.gcc # Provides `cc` for tools that expect a compiler on PATH.

    ## Lua
    pkgs.lua
    pkgs.stylua
    pkgs.lua-language-server

    ## Nix, note that installing Nix causes conflicts, so it is not included here.
    pkgs.nixd
    pkgs.nixfmt

    ## YAML
    pkgs.prettier # Formats YAML and the other web formats configured in Neovim.
    pkgs.yaml-language-server

    ## TOML
    pkgs.taplo

    ## SAST
    pkgs.codeql # Static analysis for source-code security reviews.

    ## Command sandbox
    # sandbox constructs a minimal filesystem view for untrusted projects.
    pkgs.bubblewrap
  ];
}
