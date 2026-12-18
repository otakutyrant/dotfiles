{
  description = "otakutyrant dotfiles for NixOS and Home Manager";

  # Inputs are pinned in flake.lock so rebuilds remain reproducible.
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    # Track the latest releases of rapidly evolving AI agents and their clients
    # through unstable. Prefer stable for other packages to retain audited
    # versions longer. Review each stable package once per audited identity,
    # and re-audit when an urgent security update changes that identity.
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    # #WORKAROUND: Build Zhongdou Sans from its external Git checkout while nixpkgs lacks it.
    # Date: 2026-12-18
    # Status: https://github.com/NixOS/nixpkgs/blob/master/CONTRIBUTING.md#automationai-policy Await accountable human review of 30a9e695d and maintainer commit d2f48ca20, confirmation of maintainership, and human-written submission prose. The exact patch applies to master 2aba0900f; the stable-pin build passed the upstream install check and matched the selected font bytes plus OFL notice.
    # Earlier PR https://github.com/NixOS/nixpkgs/pull/575190 remains closed without merge. Reuse the reviewed contribution rather than duplicate it.
    # Until Zhongdou Sans lands in nixpkgs, build this machine's Git checkout
    # so the lock records the tested source revision instead of an opaque path
    # snapshot.
    zhongdou-sans = {
      url = "git+file:///home/otakutyrant/Projects/Zhongdou-Sans";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Keep the shared skill collection reproducible through a pinned Git revision.
    tyrant-skills.url = "git+https://github.com/otakutyrant/tyrant-skills?ref=main";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      # Flake input keyword: `follows` makes Home Manager reuse this flake's
      # `nixpkgs` input instead of bringing a separate nixpkgs revision.
      # home-manager depends on nixpkgs so we reuse aforementioned nixpkgs.
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    let
      system = "x86_64-linux";
      username = "otakutyrant";
      hostname = "nixos";
      # Selected tools are only available or fresh enough in the unstable channel.
      unstablePackages = import inputs.nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
      # Expose repository-local packages under `pkgs.local` without replacing
      # similarly named packages from nixpkgs, such as GNU Tree.
      localPackagesOverlay = final: previous: {
        # #WORKAROUND: Backport LocalSend's colored tray icon for light panels.
        # Date: 2026-12-18
        # Status: https://github.com/localsend/localsend/pull/3879 Open. The pinned package remains 1.18.0 and released 1.19.1 still uses the white icon in its Linux tray helper. Wait for the colored-icon change to ship in the selected package and retest the light-panel tray.
        # Backport the colored Linux tray icon until the pinned package includes it.
        # https://github.com/localsend/localsend/pull/3879
        localsend = previous.localsend.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [ ./home/pkgs/localsend-tray-contrast.patch ];
        });
        # Make the secondary package set available through the ordinary `pkgs`
        # argument instead of passing a separate module argument everywhere.
        unstable = unstablePackages;

        local = {
          blobmoji = final.callPackage ./home/pkgs/blobmoji.nix { };
          imageflow = final.callPackage ./home/pkgs/imageflow.nix { };
          # #WORKAROUND: Preserve pending Ironbar monitors when Wayland removes old outputs during S3 resume.
          # Date: 2026-12-18
          # Status: https://github.com/JakeStanger/ironbar/issues/1741#issuecomment-7777923191 Maintainer invited a PR under https://github.com/JakeStanger/ironbar/blob/master/CONTRIBUTING.md#ai-policy. The owner committed to reviewing first. Private review head d71cc6aea on upstream 0e2c997 includes the fix, regression and equivalent Clippy correction. Upstream formatting, no-default-features build, strict default Clippy and focused regression all pass. Obtain genuine review and hand-written submission prose before publication, then package and physically retest S3.
          # GDK can announce replacements before removal of the old outputs. Keep the
          # patch until the pinned release passes physical resume without it.
          ironbar = previous.ironbar.overrideAttrs (old: {
            patches = (old.patches or [ ]) ++ [ ./home/pkgs/ironbar-resume-monitor-pairing.patch ];
          });
          # Keep Kimi's Node.js and pnpm build inputs on the same pinned
          # unstable package set as the application derivation.
          kimi-code = unstablePackages.callPackage ./home/pkgs/kimi-code.nix { };
          nmrs = final.callPackage ./home/pkgs/nmrs.nix { };
          nur = final.callPackage ./home/pkgs/nur.nix { };
          nutstore = final.callPackage ./home/pkgs/nutstore.nix { };
          oximedia = final.callPackage ./home/pkgs/oximedia.nix { };
          sarasa-fixed-sc = final.callPackage ./home/pkgs/sarasa-fixed-sc.nix { };
          tree = final.callPackage ./home/pkgs/tree.nix { };
          waysip = final.callPackage ./home/pkgs/waysip.nix { };
          wdotool = final.callPackage ./home/pkgs/wdotool.nix { };
          wkeys = final.callPackage ./home/pkgs/wkeys.nix { };
          # This temporary input replaces home/pkgs/zhongdou-sans.nix until the
          # package is available directly as pkgs.zhongdou-sans in nixpkgs.
          zhongdou-sans = inputs.zhongdou-sans.packages.${system}.default;

          nwg-notifications = final.callPackage ./home/pkgs/nwg-notifications.nix { };
        };
      };
      # Keep repository tooling separate from the installed Home Manager
      # profile so a checkout can run its checks through `nix develop`.
      developmentPackages = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [ localPackagesOverlay ];
      };
      # Panoptor requires Process Compose 1.122.0 for native file watching.
      panoptorProcessCompose = developmentPackages.process-compose;
      # These arguments are needed by the shared Home Manager module.
      homeSpecialArgs = {
        inherit username;
        tyrantSkills = inputs.tyrant-skills;
      };
    in
    {
      packages.${system} = {
        session-environment-fixtures =
          let
            configs = {
              standalone = inputs.self.homeConfigurations.${username}.config;
              integrated = inputs.self.nixosConfigurations.${hostname}.config.home-manager.users.${username};
            };
            fixtures = name: config: [
              {
                name = "${name}/env.nu";
                path = config.home.file."${config.xdg.configHome}/nushell/env.nu".source;
              }
              {
                name = "${name}/expected.json";
                path = developmentPackages.writeText "${name}-session-environment.json" (
                  builtins.toJSON {
                    XDG_CONFIG_HOME = config.xdg.configHome;
                    XDG_CACHE_HOME = config.xdg.cacheHome;
                    XDG_DATA_HOME = config.xdg.dataHome;
                    XDG_STATE_HOME = config.xdg.stateHome;
                    XCURSOR_PATH = "${config.xdg.dataHome}/icons:${config.home.profileDirectory}/share/icons";
                    XCURSOR_THEME = config.home.pointerCursor.name;
                    XCURSOR_SIZE = toString config.home.pointerCursor.size;
                  }
                );
              }
              {
                name = "${name}/desktop-environment.sh";
                path = config.xdg.configFile."session/environment.sh".source;
              }
              {
                name = "${name}/systemd-cursor.json";
                path = developmentPackages.writeText "${name}-systemd-cursor.json" (
                  builtins.toJSON (
                    builtins.mapAttrs (_: toString) (
                      builtins.intersectAttrs {
                        XCURSOR_PATH = null;
                        XCURSOR_THEME = null;
                        XCURSOR_SIZE = null;
                      } config.systemd.user.sessionVariables
                    )
                  )
                );
              }
              {
                name = "${name}/icons/default/index.theme";
                path = config.xdg.dataFile."icons/default/index.theme".source;
              }
              {
                name = "${name}/icons/${config.home.pointerCursor.name}";
                path = config.xdg.dataFile."icons/${config.home.pointerCursor.name}".source;
              }
            ];
          in
          developmentPackages.linkFarm "dotfiles-session-environment-fixtures" (
            inputs.nixpkgs.lib.concatLists (inputs.nixpkgs.lib.mapAttrsToList fixtures configs)
            ++ [
              {
                name = "nvim";
                path = "${developmentPackages.neovim-unwrapped}/bin/nvim";
              }
              {
                name = "libXcursor.so";
                path = "${developmentPackages.libxcursor}/lib/libXcursor.so.1";
              }
            ]
          );

        # Exercise the actual desktop files selected by both Home Manager modes.
        wps-desktop-entry-fixtures =
          let
            entries = [
              "wps-office-wps.desktop"
              "wps-office-prometheus.desktop"
            ];
            configs = {
              standalone = inputs.self.homeConfigurations.${username}.config;
              integrated = inputs.self.nixosConfigurations.${hostname}.config.home-manager.users.${username};
            };
            fixtures =
              mode: config:
              map (
                name:
                let
                  desktop = config.xdg.dataFile."applications/${name}";
                in
                assert !desktop.force;
                {
                  name = "${mode}/${name}";
                  path = desktop.source;
                }
              ) entries;
          in
          developmentPackages.linkFarm "dotfiles-wps-desktop-entry-fixtures" (
            inputs.nixpkgs.lib.concatLists (inputs.nixpkgs.lib.mapAttrsToList fixtures configs)
            ++ map (name: {
              name = "upstream/${name}";
              path = "${developmentPackages.wpsoffice-cn}/share/applications/${name}";
            }) entries
            ++ [
              {
                name = "executables.json";
                path = developmentPackages.writeText "wps-desktop-executables.json" (
                  builtins.toJSON {
                    env = "${developmentPackages.coreutils}/bin/env";
                    wps = "${developmentPackages.wpsoffice-cn}/bin/wps";
                  }
                );
              }
            ]
          );

        # Validate the same rendered scripts Home Manager installs. This output
        # builds templates only; it does not activate or execute session code.
        workflow-templates =
          let
            homeConfig = inputs.self.homeConfigurations.${username}.config;
            extraEnvText = homeConfig.programs.nushell.extraEnv;
            # builtins.match drops the store-path context, which let linkFarm
            # create a dangling symlink instead of realizing this template.
            extraEnv = inputs.nixpkgs.lib.addContextFrom extraEnvText (
              builtins.elemAt (builtins.match "source-env (.*)" extraEnvText) 0
            );
          in
          developmentPackages.linkFarm "dotfiles-workflow-templates" [
            {
              name = "extra-env.nu";
              path = extraEnv;
            }
            {
              name = "codeql.nu";
              path = homeConfig.home.file.".local/bin/codeql".source;
            }
            {
              name = "gh.nu";
              path = homeConfig.home.file.".local/bin/gh".source;
            }
            {
              name = "sandbox.nu";
              path = homeConfig.home.file.".local/bin/sandbox".source;
            }
            {
              name = "nvidia-settings.nu";
              path = homeConfig.home.file.".local/bin/nvidia-settings".source;
            }
            {
              name = "rqbit-magnet-handler.nu";
              path = homeConfig.home.file.".local/libexec/rqbit-magnet-handler".source;
            }
            {
              name = "launch-kitty.nu";
              path = homeConfig.home.file.".local/libexec/launch-kitty.nu".source;
            }
            {
              name = "herdr-scrollback.nu";
              path = homeConfig.xdg.configFile."herdr/scrollback.nu".source;
            }
          ];
      };

      devShells.${system}.default = developmentPackages.mkShell {
        packages = with developmentPackages; [
          deadnix
          desktop-file-utils
          gitMinimal
          jq
          lua-language-server
          nh
          nixfmt
          nu-lint
          nufmt
          nushell
          panoptorProcessCompose
          prettier
          python3
          local.nur
          ripgrep
          selene
          statix
          stylua
          taplo
          yq-go
        ];
      };

      nixosConfigurations.${hostname} = inputs.nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit
            username
            hostname
            ;
        };
        modules = [
          ./nixos/configuration.nix
          inputs.home-manager.nixosModules.home-manager
          {
            nixpkgs.overlays = [ localPackagesOverlay ];
            home-manager.useGlobalPkgs = true;
            home-manager.extraSpecialArgs = homeSpecialArgs;
            home-manager.users.${username} = {
              imports = [ ./home/configuration.nix ];
            };
          }
        ];
      };

      homeConfigurations.${username} = inputs.home-manager.lib.homeManagerConfiguration {
        # Standalone Home Manager needs unfree packages for this user profile.
        pkgs = import inputs.nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = [ localPackagesOverlay ];
        };
        extraSpecialArgs = homeSpecialArgs;
        modules = [ ./home/configuration.nix ];
      };
    };
}
