{ pkgs, ... }:

let
  noNetwork = pkgs.callPackage ../../lib/no-network.nix { };
in
{
  # DECLARATION: Group tools by language, from runtimes through language
  # servers. Run project tests through their uv or pnpm manifests.
  home.packages = [
    ## Editor
    pkgs.neovim
    pkgs.python3Packages.pynvim

    ## Database
    pkgs.postgresql
    pkgs.prisma-engines
    # KNOWLEDGE: The server can delegate to a project Prisma CLI.
    pkgs.prisma-language-server

    ## Python
    pkgs.python3
    pkgs.uv
    (noNetwork pkgs.python3Packages.vulture)
    (noNetwork pkgs.ruff)
    (noNetwork pkgs.basedpyright)

    ## TypeScript
    (noNetwork pkgs.typescript)
    pkgs.nodejs
    pkgs.pnpm
    (noNetwork pkgs.oxlint)
    pkgs.prettier
    (noNetwork pkgs.typescript-language-server)
    # KNOWLEDGE: These servers fetch JSON schemas over HTTP.
    pkgs.vscode-langservers-extracted
    (noNetwork pkgs.tailwindcss-language-server)

    ## Rust
    # KNOWLEDGE: Rustup supplies proxies for Cargo, Clippy, rustfmt and
    # rust-analyzer.
    pkgs.rustup

    ## C/C++
    pkgs.gcc

    ## Shell
    (noNetwork pkgs.shellcheck)
    (noNetwork pkgs.shfmt)

    ## Lua
    pkgs.lua
    (noNetwork pkgs.selene)
    pkgs.stylua
    (noNetwork pkgs.lua-language-server)

    # KNOWLEDGE: Installing Nix here conflicts with the system installation.
    (noNetwork pkgs.deadnix)
    (noNetwork pkgs.statix)
    (noNetwork pkgs.nixfmt)
    pkgs.nixd

    ## Nushell
    pkgs.nushell
    (noNetwork pkgs.nu-lint)
    (noNetwork pkgs.nufmt)

    ## YAML
    (noNetwork pkgs.yamllint)
    pkgs.prettier
    # KNOWLEDGE: SchemaStore catalogs and schemas require network access.
    pkgs.yaml-language-server

    ## TOML
    (noNetwork pkgs.taplo)

    ## Workflow and desktop files
    (noNetwork pkgs.actionlint)
    (noNetwork pkgs.desktop-file-utils)

    ## Code review
    (noNetwork pkgs.difftastic)

    ## SAST
    pkgs.codeql

    # EXPLANATION: Bubblewrap provides the sandbox launcher's mount
    # isolation.
    pkgs.bubblewrap
  ];
}
