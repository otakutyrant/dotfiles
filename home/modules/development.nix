{
  config,
  lib,
  pkgs,
  ...
}:

let
  noNetwork = pkgs.callPackage ../../lib/no-network.nix { };
in
{
  # Editors, language tooling, compilers, and developer services. Within each
  # language, list compilers or interpreters, runtimes, package managers,
  # decluttering tools, linters, type checkers, formatters, testers, then
  # language servers. Project test runners stay with their uv or pnpm manifests.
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
    # Intentionally use unstable for the freshest agentic IDE release; the FHS
    # wrapper supplies the linker environment its downloaded agent tooling expects.
    pkgs.unstable.antigravity-ide-fhs # Agentic development platform; ships its own desktop entry.

    ## Database
    pkgs.postgresql
    pkgs.prisma-engines # Provides Prisma schema-engine for NixOS.
    pkgs.prisma-language-server # May delegate to a project Prisma CLI.

    ## Python
    pkgs.python3 # Python interpreter and runtime.
    pkgs.uv # Package manager.
    (noNetwork pkgs.python3Packages.vulture) # Finds unused Python code.
    (noNetwork pkgs.ruff) # Python linter, formatter, and diagnostic language server.
    (noNetwork pkgs.basedpyright) # Python type checker and language server.
    # Project pytest versions run through uv.

    ## TypeScript
    (noNetwork pkgs.typescript) # TypeScript compiler and type checker.
    pkgs.nodejs # JavaScript runtime for TypeScript tooling.
    # Stay on pnpm 10 for Kimi Code compatibility while receiving security fixes.
    pkgs.pnpm_10 # NPM package manager.
    (noNetwork pkgs.oxlint) # JavaScript and TypeScript linter; also serves Neovim diagnostics.
    pkgs.prettier # Shared formatter for TypeScript, JavaScript, and web formats.
    # Project Vitest versions run through pnpm.
    (noNetwork pkgs.typescript-language-server)
    pkgs.vscode-langservers-extracted # JSON schemas can be loaded over HTTP.
    (noNetwork pkgs.tailwindcss-language-server)

    ## Rust
    pkgs.rustup # Rust toolchain manager; provides rustc, Clippy, rustfmt, Cargo test, and rust-analyzer proxies.

    ## C/C++
    pkgs.gcc # Provides `cc` for tools that expect a compiler on PATH.

    ## Shell
    (noNetwork pkgs.shellcheck) # Linter for the remaining POSIX desktop-session script.
    (noNetwork pkgs.shfmt) # Formatter for maintained sh and Bash scripts.

    ## Lua
    pkgs.lua # Lua interpreter and runtime.
    (noNetwork pkgs.selene) # Lua linter.
    pkgs.stylua # Lua formatter.
    (noNetwork pkgs.lua-language-server) # Lua editor diagnostics and completion.

    ## Nix, note that installing Nix causes conflicts, so it is not included here.
    (noNetwork pkgs.deadnix) # Finds unused Nix bindings and arguments for decluttering.
    (noNetwork pkgs.statix) # Linter for suspicious or non-idiomatic Nix expressions.
    (noNetwork pkgs.nixfmt) # Nix formatter.
    pkgs.nixd # Nix language server.

    ## Nushell
    pkgs.nushell # Interpreter also selected by programs.nushell.
    (noNetwork pkgs.nu-lint) # Nushell linter for style and unused code.
    (noNetwork pkgs.nufmt) # Nushell formatter.

    ## YAML
    (noNetwork pkgs.yamllint) # YAML linter.
    pkgs.prettier # Formats YAML and the other web formats configured in Neovim.
    pkgs.yaml-language-server # SchemaStore catalogs and schemas can be downloaded.

    ## TOML
    (noNetwork pkgs.taplo) # TOML linter, formatter, and language server in one package.

    ## Workflow and desktop files
    (noNetwork pkgs.actionlint) # Linter for GitHub Actions workflows.
    (noNetwork pkgs.desktop-file-utils) # Provides desktop-file-validate for launcher entries.

    ## Code review
    (noNetwork pkgs.difftastic) # Provides difft for syntax-aware diffs.

    ## SAST
    pkgs.codeql # Static analysis for source-code security reviews.

    ## Command sandbox
    # sandbox constructs a minimal filesystem view for untrusted projects.
    pkgs.bubblewrap
  ];
}
