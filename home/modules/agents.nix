{
  config,
  lib,
  pkgs,
  tyrantSkills,
  ...
}:

let
  # Intentionally use unstable for bleeding-edge Codex releases and features.
  inherit (pkgs.unstable) codex;

  # Keep Codex's mutable config.toml under Codex's control while applying
  # repository-owned CLI defaults to every invocation. Route eligible prompts
  # to automatic review within the workspace-write sandbox.
  codexWithFasterScrolling = pkgs.symlinkJoin {
    name = "codex-with-faster-scrolling";
    # #WORKAROUND: Preserve Codex version metadata so Home Manager applies the modern XDG config.
    # Date: 2026-12-18
    # Status: https://github.com/nix-community/home-manager/blob/475da2fb56cd614867ca5609822d0423463df245/modules/programs/codex/default.nix Both configurations evaluate Codex 0.172.0 with CODEX_HOME under XDG config. Removing version metadata makes lib.getVersion return an empty string. Keep forwarding it.
    # Home Manager uses the package version to distinguish modern TOML Codex
    # releases, which support CODEX_HOME, from the legacy YAML client. Preserve
    # it across the wrapper or home.preferXdgDirectories silently has no effect.
    inherit (codex) version;
    paths = [ codex ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    # Sequential audits prepare dedicated checkouts under ~/tmp. The trusted
    # Projects under ~/Projects are user-owned or explicitly trusted and need
    # direct edits from Codex sessions opened in dotfiles. The outer sandbox still
    # enforces a separate Bubblewrap boundary for untrusted repositories.
    # no-bash-allow: Nix stdenv runs this build or wrapper phase through its shell interface.
    postBuild = ''
      wrapProgram $out/bin/codex \
        --add-flags "--config check_for_update_on_startup=false" \
        --add-flags "--config approval_policy=on-request" \
        --add-flags "--config sandbox_mode=workspace-write" \
        --add-flags "--config approvals_reviewer=auto_review" \
        --add-flags "--config tui.mouse_scroll_speed=3.0" \
        --add-flags "--config sandbox_workspace_write.writable_roots='[\"${config.home.homeDirectory}/tmp\",\"${config.home.homeDirectory}/Projects\"]'"

    '';
  };
  # Nix owns agent releases, including when these executables are invoked
  # directly from the profile or from a launcher that clears the environment.
  withoutReleaseCheck =
    package: executable: variable: value:
    pkgs.symlinkJoin {
      name = "${lib.getName package}-without-release-check";
      inherit (package) version;
      paths = [ package ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      # no-bash-allow: Nix stdenv runs this wrapper phase through its shell interface.
      postBuild = ''
        wrapProgram "$out/bin/${executable}" --set ${
          lib.escapeShellArgs [
            variable
            value
          ]
        }
      '';
    };
  opencode = withoutReleaseCheck pkgs.unstable.opencode "opencode" "OPENCODE_DISABLE_AUTOUPDATE" "1";
  pi = withoutReleaseCheck pkgs.unstable.pi-coding-agent "pi" "PI_SKIP_VERSION_CHECK" "1";
  antigravity =
    withoutReleaseCheck pkgs.unstable.antigravity-cli "agy" "AGY_CLI_DISABLE_AUTO_UPDATE"
      "true";
  # #WORKAROUND: Patch out Crush's CLI release check while upstream lacks an opt-out.
  # Date: 2026-12-18
  # Status: https://github.com/charmbracelet/crush/pull/3849 Open. Pinned 0.104.0 and released 1.1.0 still start checkForUpdates in app.go. Wait for a packaged opt-out and test with the release check disabled.
  # Crush's CLI release check has no upstream opt-out. Provider catalog
  # refreshes have their own setting and are unrelated to the CLI release.
  crush = pkgs.unstable.crush.overrideAttrs (previous: {
    patches = (previous.patches or [ ]) ++ [ ../files/patches/crush-no-release-check.patch ];
  });
  agentUsageConfig =
    family:
    pkgs.linkFarm "agent-usage-config-${family}" {
      "config.toml" = pkgs.writeText "agent-usage-config-${family}.toml" (
        builtins.replaceStrings
          [
            "providers = [\"codex\", \"kimi\", \"grok\"]"
            "@codexHome@"
            "@grokHome@"
          ]
          [
            "providers = [\"${family}\"]"
            config.home.sessionVariables.CODEX_HOME
            config.home.sessionVariables.GROK_HOME
          ]
          (builtins.readFile ../files/herdr/command-usage.toml)
      );
    };

  relativeRoot = "agents/skills";
  sharedRoot = "${config.xdg.dataHome}/${relativeRoot}";
  entries = builtins.readDir tyrantSkills;
  # Temporarily disable this skill until the decision is revisited.
  names = builtins.filter (
    name:
    name != "english-writing-teacher"
    && entries.${name} == "directory"
    && builtins.pathExists "${tyrantSkills}/${name}/SKILL.md"
  ) (builtins.attrNames entries);
  # Link complete skill directories so clients can resolve supporting assets.
  discoveryLinks =
    root:
    lib.genAttrs (map (name: "${root}/${name}") names) (target: {
      source = config.lib.file.mkOutOfStoreSymlink "${sharedRoot}/${baseNameOf target}";
    });
  secretTool = "${pkgs.callPackage ../../lib/no-network.nix { } pkgs.libsecret}/bin/secret-tool";
  antigravitySandboxState = "${antigravityState}/sandbox";
  antigravitySandboxCache = "${config.xdg.cacheHome}/antigravity/sandbox";
  sandbox = pkgs.replaceVars ../files/libexec/sandbox.nu {
    inherit
      secretTool
      antigravitySandboxState
      antigravitySandboxCache
      antigravityConfig
      ;
    git = lib.getExe pkgs.gitMinimal;
    gh = lib.getExe pkgs.gh;
    python = "${pkgs.python3}/bin/python3";
    credentialHandoff = "${../files/libexec/sandbox_bwrap.py}";
  };
  geminiModel = "gemini-3.8-flash";
  antigravityState = "${config.xdg.stateHome}/antigravity";

  antigravityConfig = "${config.xdg.configHome}/antigravity";
  antigravityLegacy = "${config.home.homeDirectory}/.gemini";
  codexLaunchers = {
    luna = {
      model = "gpt-6-luna";
      effort = "high";
    };
    terra = {
      model = "gpt-6.1-terra";
      effort = "medium";
    };
    sol = {
      model = "gpt-6.2-sol";
      effort = "medium";
    };
  };
  launchers = {
    kimi = {
      executable = lib.getExe pkgs.local.kimi-code;
      model = "kimi-code/kimi-for-coding";
      effort = "high";
      state = config.home.sessionVariables.KIMI_CODE_HOME;
      stateEnv = "KIMI_CODE_HOME";
      socketDir = "server";
    };
    deepseek = {
      executable = lib.getExe' opencode "opencode";
      model = "opencode/deepseek-v4.1-flash-free";
      xdgRoot = "${config.xdg.dataHome}/opencode-sandbox";
    };
    grok = {
      executable = lib.getExe' pkgs.unstable.grok-build "grok";
      model = "grok-4.7";
      state = config.home.sessionVariables.GROK_HOME;
      stateEnv = "GROK_HOME";
    };
    gemini = {
      executable = lib.getExe' antigravity "agy";
      model = geminiModel;
      antigravitySettings = ../files/antigravity/settings.json;
    };
  };
in
{
  xdg.dataFile =
    lib.genAttrs (map (name: "${relativeRoot}/${name}") names) (target: {
      source = "${tyrantSkills}/${baseNameOf target}";
    })
    // {
      "opencode-sandbox/.keep".text = "";
    };

  xdg.configFile =
    discoveryLinks "codex/skills"
    // discoveryLinks "kimi-code/skills"
    // discoveryLinks "opencode/skills"
    // discoveryLinks "pi/agent/skills"
    // discoveryLinks "grok/skills"
    // discoveryLinks "crush/skills"
    // {
      "codex/ipc/.keep".text = "";
      "kimi-code/AGENTS.md".source = ../files/AGENTS.md;
      "kimi-code/server/.keep".text = "";
      "opencode/AGENTS.md".source = ../files/AGENTS.md;
      "pi/agent/AGENTS.md".source = ../files/AGENTS.md;
      "grok/AGENTS.md".source = ../files/AGENTS.md;
      "AGENTS.md".source = ../files/AGENTS.md;
      "antigravity/shared/AGENTS.md".source = ../files/AGENTS.md;
    };

  xdg.stateFile =
    discoveryLinks "antigravity/antigravity-cli/skills"
    // discoveryLinks "antigravity/sandbox/antigravity-cli/skills"
    // {
      "antigravity/sandbox/config/AGENTS.md".source = ../files/AGENTS.md;
    };

  # Antigravity saves workspace trust in settings.json and can replace the file.
  # Seed the provider default after link cleanup, leaving existing settings writable.
  # no-bash-allow: Home Manager activation requires its shell DAG interface.
  home.activation.importAntigravityConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    for settings in ${
      lib.escapeShellArgs [
        "${antigravityState}/antigravity-cli/settings.json"
        "${antigravitySandboxState}/antigravity-cli/settings.json"
      ]
    }; do
      if [ ! -e "$settings" ] && [ ! -L "$settings" ]; then
        (
          umask 077
          run ${pkgs.coreutils}/bin/cp -T --update=none --no-preserve=mode -- \
            ${../files/antigravity/settings.json} "$settings"
        )
      fi
    done

    # Other Gemini applications still use the original shared config directory.
    if [ ! -e ${lib.escapeShellArg "${antigravityState}/.shared-config-imported"} ]; then
      if [ -d ${lib.escapeShellArg "${antigravityLegacy}/config"} ]; then
        run ${pkgs.coreutils}/bin/cp -a --update=none -- \
          ${lib.escapeShellArg "${antigravityLegacy}/config/."} \
          ${lib.escapeShellArg "${antigravityConfig}/shared"}
      fi
      run ${pkgs.coreutils}/bin/touch ${lib.escapeShellArg "${antigravityState}/.shared-config-imported"}
    fi
  '';

  home.sessionVariables = {
    KIMI_CODE_HOME = "${config.xdg.configHome}/kimi-code";
    GROK_HOME = "${config.xdg.configHome}/grok";
    PI_CODING_AGENT_DIR = "${config.xdg.configHome}/pi/agent";
    CRUSH_SKILLS_DIR = sharedRoot;
  };

  # #WORKAROUND: Run Herdr's install-time Kimi probe against the native binary instead of the checkout-gated launcher.
  # Date: 2026-12-15
  # Status: Permanent. Herdr restricts implementation PRs to maintainers and approved contributors; the owner is not listed. See https://github.com/herdrdev/herdr/blob/master/CONTRIBUTING.md#pull-request-policy.
  # Herdr probes the native Kimi binary during installation. The user-facing
  # launcher requires a verified public checkout even for native CLI flags.
  # no-bash-allow: Home Manager activation uses Herdr's shell installer interface.
  home.activation.installHerdrKimiIntegration = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    PATH=${lib.makeBinPath [ pkgs.local.kimi-code ]}:$PATH \
      KIMI_CODE_HOME=${lib.escapeShellArg config.home.sessionVariables.KIMI_CODE_HOME} \
      ${lib.getExe pkgs.herdr} integration install kimi
  '';

  home.file =
    lib.mapAttrs' (
      name: spec:
      lib.nameValuePair ".local/bin/${name}" {
        source = pkgs.replaceVars ../files/libexec/launch-agent.nu (
          {
            inherit name;
            nu = lib.getExe pkgs.nushell;
            inherit sandbox;
            env = lib.getExe' pkgs.coreutils "env";
            state = "";
            stateEnv = "";
            socketDir = "";
            xdgRoot = "";
            effort = "";
            antigravitySettings = "";
          }
          // spec
        );
        executable = true;
      }
    ) launchers
    // lib.mapAttrs' (
      name: spec:
      lib.nameValuePair ".local/bin/${name}" {
        source = pkgs.replaceVars ../files/libexec/launch-codex.nu (
          spec
          // {
            nu = lib.getExe pkgs.nushell;
            executable = lib.getExe' codexWithFasterScrolling "codex";
          }
        );
        executable = true;
      }
    ) codexLaunchers
    // {
      # Keep project routing outside the global Codex context.
      "Projects/AGENTS.md" = {
        source = ../files/Projects/AGENTS.md;
        force = true;
      };
      ".local/bin/sandbox" = {
        source = sandbox;
        executable = true;
      };
      ".local/bin/agy" = {
        source = pkgs.replaceVars ../files/libexec/agy.nu {
          inherit secretTool;
          nu = lib.getExe pkgs.nushell;
          bwrap = lib.getExe pkgs.bubblewrap;
          agy = lib.getExe' antigravity "agy";
          legacyDirectory = antigravityLegacy;
          stateDirectory = antigravityState;
          sharedConfig = "${antigravityConfig}/shared";
          cacheDirectory = "${config.xdg.cacheHome}/antigravity";
        };
        executable = true;
      };
      ".local/bin/codex" = {
        source = pkgs.replaceVars ../files/libexec/codex-command.nu { nu = lib.getExe pkgs.nushell; };
        executable = true;
      };
      ".local/bin/agent-usages" = {
        source = pkgs.replaceVars ../files/libexec/agent-usage.nu {
          nu = lib.getExe pkgs.nushell;
          registry = "${config.xdg.configHome}/herdr/plugins.json";
          opencodeLog = "${config.xdg.dataHome}/opencode-sandbox/data/opencode/log/opencode.log";
          opencodeDb = "${config.xdg.dataHome}/opencode-sandbox/data/opencode/opencode.db";
          kimiHome = config.home.sessionVariables.KIMI_CODE_HOME;
          grokHome = config.home.sessionVariables.GROK_HOME;
          kimi = lib.getExe pkgs.local.kimi-code;
          providerConfigs = builtins.toJSON (lib.genAttrs [ "codex" "kimi" "grok" ] agentUsageConfig);
        };
        executable = true;
      };
    };

  # Codex reads this context as its global behavior prompt.
  programs.codex = {
    enable = true;
    package = codexWithFasterScrolling;
    context = builtins.readFile ../files/AGENTS.md;
  };

  # The former rule files were copied into Codex's mutable config directory.
  # Archive only those two files after the rules module has been retired.
  # no-bash-allow: Home Manager activation requires its shell DAG interface.
  home.activation.retireCodexRules = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${pkgs.nushell}/bin/nu --no-config-file ${../files/libexec/retire_codex_rules.nu} \
      ${lib.escapeShellArg "${config.xdg.configHome}/codex/rules"} \
      ${lib.escapeShellArg "${config.xdg.stateHome}/codex/rule-backups"}
  '';

  # General diagnostics and file utilities for Codex-driven development.
  home.packages = [
    ((pkgs.chatgpt.override { codex = null; }).overrideAttrs (previous: {
      # Desktop launchers bypass shell session variables; provide explicit defaults
      # so the GUI shares CODEX_HOME with the CLI and retains the legacy Codex Electron profile
      # from CODEX_ELECTRON_USER_DATA_PATH.
      # no-bash-allow: Nix stdenv runs the wrapper phase through its shell interface.
      postFixup = ''
        gappsWrapperArgs+=(--set CODEX_SPARKLE_ENABLED false)
        gappsWrapperArgs+=(--set-default CODEX_HOME ${lib.escapeShellArg config.home.sessionVariables.CODEX_HOME})
        gappsWrapperArgs+=(--set-default CODEX_ELECTRON_USER_DATA_PATH ${lib.escapeShellArg "${config.xdg.configHome}/Codex"})
      ''
      + (previous.postFixup or "");
    })) # ChatGPT desktop app unified with Codex CLI state and legacy Electron profile.
    # Intentionally use unstable for bleeding-edge OpenCode releases and features.
    opencode
    crush
    pi
    antigravity

    pkgs.strace # Codex uses strace to diagnose process and system-call behavior.
    pkgs.rsync # Codex uses rsync for efficient, metadata-aware file synchronization.
    pkgs.lsof # Codex uses lsof to identify processes that hold files or sockets.
    pkgs.iproute2 # Codex uses the iproute2 `ss` command to inspect network sockets.
  ];
}
