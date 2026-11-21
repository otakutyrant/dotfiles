{
  description = "Private Tyrant skills for Codex";

  inputs = {
    # Match dotfiles/flake.lock nixpkgs so identical packages share
    # store paths. Keep this revision aligned when updating dotfiles. A direct
    # pin avoids a dependency cycle with dotfiles, which consumes this flake.
    nixpkgs.url = "github:NixOS/nixpkgs/cd4ea8d57de16f4810bc5f14207bac45fbf19f67";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      python = pkgs.python3.withPackages (packages: [ packages.pyyaml ]);
      repositoryEntries = builtins.readDir self;
      skillNames = builtins.filter (
        name: repositoryEntries.${name} == "directory" && builtins.pathExists (self + "/${name}/SKILL.md")
      ) (builtins.attrNames repositoryEntries);

      nur = pkgs.stdenvNoCC.mkDerivation {
        pname = "nur";
        version = "0.30.2+0.115.1";

        src = pkgs.fetchurl {
          url = "https://github.com/nur-taskrunner/nur/releases/download/v0.30.2%2B0.115.1/nur-0.30.2%2B0.115.1-x86_64-unknown-linux-gnu.tar.gz";
          hash = "sha256-z3tGydpAvg5uinfmZYH/fr6uB+nok2ajVK77C/tgDV4=";
        };

        sourceRoot = "nur-0.30.2+0.115.1-x86_64-unknown-linux-gnu";
        nativeBuildInputs = [ pkgs.autoPatchelfHook ];
        buildInputs = [ pkgs.stdenv.cc.cc.lib ];

        installPhase = ''
          runHook preInstall
          install -Dm755 nur $out/bin/nur
          runHook postInstall
        '';
      };

      nufmt = pkgs.stdenvNoCC.mkDerivation {
        pname = "nufmt";
        version = "0.1.6";

        src = pkgs.fetchurl {
          url = "https://github.com/nushell/nufmt/releases/download/v0.1.6/nufmt-x86_64-unknown-linux-gnu.tar.xz";
          hash = "sha256-xXIXEwU3D3ZpF6oDeVAy1SICzRHryC4KMyS74jiS9k4=";
        };

        sourceRoot = "nufmt-x86_64-unknown-linux-gnu";
        nativeBuildInputs = [ pkgs.autoPatchelfHook ];
        buildInputs = [ pkgs.stdenv.cc.cc.lib ];

        installPhase = ''
          runHook preInstall
          install -Dm755 nufmt $out/bin/nufmt
          runHook postInstall
        '';
      };

      tyrantSkillsModule =
        { config, lib, ... }:
        let
          # Historical recovery target; the active skill is project-agents-md.
          relativeTarget = ".codex/skills/tyrant-agents";
          target = "${config.home.homeDirectory}/${relativeTarget}";
          backupDirectory = "${config.home.homeDirectory}/.codex/skill-backups";
          backup = "${backupDirectory}/tyrant-agents.pre-directory-symlink";
        in
        {
          # Codex deliberately ignores a symlinked SKILL.md file, but it follows
          # a symlinked skill directory. Move an earlier unmanaged or recursively
          # linked directory aside before Home Manager creates the directory link.
          # Keeping the old tree makes this one-time migration recoverable; place
          # it outside the Codex skills root so Codex cannot discover a legacy copy.
          home.activation.migrateTyrantAgentsDirectory = lib.hm.dag.entryBefore [ "linkGeneration" ] ''
            if [[ -d ${lib.escapeShellArg target} && ! -L ${lib.escapeShellArg target} ]]; then
              if [[ -e ${lib.escapeShellArg backup} || -L ${lib.escapeShellArg backup} ]]; then
                echo "Cannot migrate ${target}: backup already exists at ${backup}" >&2
                exit 1
              fi

              run mkdir -p -- ${lib.escapeShellArg backupDirectory}
              run mv -- ${lib.escapeShellArg target} ${lib.escapeShellArg backup}
            fi
          '';

          # Every top-level directory containing SKILL.md is part of the
          # installed product. Discovery keeps packaging synchronized with the
          # repository without another hand-maintained skill inventory.
          home.file = builtins.listToAttrs (
            map (skillName: {
              name = ".codex/skills/${skillName}";
              value = {
                # `force` replaces a stale file or symlink after the migration
                # above handles the legacy directory case.
                force = true;
                source = "${self}/${skillName}";
              };
            }) skillNames
          );
        };

      homeManagerCheck = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          tyrantSkillsModule
          {
            home = {
              username = "tyrant-skills-check";
              homeDirectory = "/home/tyrant-skills-check";
              stateVersion = "26.05";
            };
          }
        ];
      };
    in
    {
      devShells.${system}.default = pkgs.mkShellNoCC {
        packages = with pkgs; [
          cargo
          rustc
          rustfmt
          stdenv.cc
          nodejs_24
          pnpm
          uv
          deadnix
          gitMinimal
          nixfmt
          nu-lint
          nushell
          nufmt
          prettier
          python
          statix
          nur
        ];
      };

      checks.${system} = {
        home-manager = homeManagerCheck.activationPackage;
        source =
          pkgs.runCommand "tyrant-skills-source-check"
            {
              nativeBuildInputs = with pkgs; [
                deadnix
                nixfmt
                nu-lint
                nufmt
                prettier
                statix
              ];
            }
            ''
              cp -R ${self} source
              chmod -R u+w source
              cd source
              nixfmt --check flake.nix
              statix check flake.nix
              deadnix --fail flake.nix
              if [[ -f nurfile ]]; then
                nufmt --dry-run --shebang nurfile
                nu-lint --stdin < nurfile
              fi
              prettier --check "**/*.md"
              touch $out
            '';
      };

      formatter.${system} = pkgs.nixfmt-tree;

      homeManagerModules = {
        default = tyrantSkillsModule;
        tyrant-skills = tyrantSkillsModule;
        # Preserve the legacy collection-module output name for existing consumers.
        tyrant-agents = tyrantSkillsModule;
      };
    };
}
