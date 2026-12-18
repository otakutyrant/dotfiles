{
  config,
  lib,
  pkgs,
  ...
}:

let
  herdr = "${pkgs.herdr}/bin/herdr";
  continuationsRevision = "ca4b17ba0d557caff438471081175e6ea5a54526";
  usagebarRevision = "962a7fe3ffa9e77e1a5814ecfd15b0348e20007c";
  pluginRegistry = "${config.xdg.configHome}/herdr/plugins.json";
  herdrConfig = "${config.xdg.configHome}/herdr/config.toml";
  usagebarConfig = "${config.xdg.configHome}/herdr/plugins/config/usagebar/config.toml";
  scrollbackScript = pkgs.replaceVars ../../files/libexec/herdr-scrollback.nu {
    inherit herdr;
    page = "${pkgs.page}/bin/page";
  };
  herdrConfigSource = pkgs.replaceVars ../../files/herdr/config.toml {
    inherit scrollbackScript;
    nushell = "${pkgs.nushell}/bin/nu";
  };
  usagebarConfigSource = pkgs.replaceVars ../../files/herdr/usagebar-config.toml {
    codexHome = config.home.sessionVariables.CODEX_HOME;
  };
in
{
  home.packages = [
    pkgs.herdr
    # EXPLANATION: The iOS companion app connects to this separate SSH-backed
    # terminal runtime.
    pkgs.herdr-core
    pkgs.python3
  ];

  xdg.configFile."herdr/config.toml".source = herdrConfigSource;
  xdg.configFile."herdr/plugins/config/usagebar/config.toml".source = usagebarConfigSource;
  xdg.configFile."herdr/scrollback.nu".source = scrollbackScript;

  # DECLARATION: Migrate only the exact live files applied before Home
  # Manager owned them. Changed user files remain in place so activation
  # reports a conflict.
  # no-bash-allow: Home Manager activation uses its required shell interface for this guarded migration.
  home.activation.migrateHerdrConfigs = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
    if [ -f ${lib.escapeShellArg herdrConfig} ] && [ ! -L ${lib.escapeShellArg herdrConfig} ] &&
       ${pkgs.diffutils}/bin/cmp -s ${lib.escapeShellArg herdrConfig} ${herdrConfigSource} &&
       [ ! -e ${lib.escapeShellArg "${herdrConfig}.pre-home-manager-20261206"} ] &&
       [ ! -L ${lib.escapeShellArg "${herdrConfig}.pre-home-manager-20261206"} ]; then
      ${pkgs.coreutils}/bin/mv ${lib.escapeShellArg herdrConfig} ${lib.escapeShellArg "${herdrConfig}.pre-home-manager-20261206"}
    fi
    if [ -f ${lib.escapeShellArg usagebarConfig} ] && [ ! -L ${lib.escapeShellArg usagebarConfig} ] &&
       ${pkgs.diffutils}/bin/cmp -s ${lib.escapeShellArg usagebarConfig} ${usagebarConfigSource} &&
       [ ! -e ${lib.escapeShellArg "${usagebarConfig}.pre-home-manager-20261206"} ] &&
       [ ! -L ${lib.escapeShellArg "${usagebarConfig}.pre-home-manager-20261206"} ]; then
      ${pkgs.coreutils}/bin/mv ${lib.escapeShellArg usagebarConfig} ${lib.escapeShellArg "${usagebarConfig}.pre-home-manager-20261206"}
    fi
  '';

  # KNOWLEDGE: Herdr manages GitHub plugin sources in its XDG registry.
  # Migrate the old local link once; Herdr refuses a managed install over a
  # linked plugin.
  # no-bash-allow: Home Manager activation runs this guarded plugin migration through its required shell interface.
  home.activation.installHerdrContinuations = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if ${pkgs.jq}/bin/jq -e '
      any(.[]; .plugin_id == "otakutyrant.continuations" and .source.kind == "local")
    ' ${lib.escapeShellArg pluginRegistry} >/dev/null 2>&1; then
      ${herdr} plugin unlink otakutyrant.continuations
    fi
    if ! ${pkgs.jq}/bin/jq -e --arg revision ${lib.escapeShellArg continuationsRevision} '
      any(.[];
        .plugin_id == "otakutyrant.continuations" and .enabled == true and
        .source.kind == "github" and .source.owner == "otakutyrant" and
        .source.repo == "herdr-continuations" and .source.resolved_commit == $revision
      )
    ' ${lib.escapeShellArg pluginRegistry} >/dev/null 2>&1; then
      export PATH="${lib.makeBinPath [ pkgs.gitMinimal ]}:$PATH"
      ${herdr} plugin install otakutyrant/herdr-continuations --ref ${lib.escapeShellArg continuationsRevision} --yes
    fi
  '';

  # DECLARATION: Build usagebar from the pinned source to keep Kimi
  # credential selection reproducible.
  # no-bash-allow: Home Manager activation runs the guarded Herdr registration through its required shell interface.
  home.activation.installHerdrAgentUsage = lib.hm.dag.entryAfter [ "installHerdrContinuations" ] ''
    if ! ${pkgs.jq}/bin/jq -e --arg revision ${lib.escapeShellArg usagebarRevision} '
      any(.[];
        .plugin_id == "usagebar" and .enabled == true and
        .source.kind == "github" and .source.owner == "senna-lang" and
        .source.repo == "herdr-agent-usage" and .source.resolved_commit == $revision
      )
    ' ${lib.escapeShellArg pluginRegistry} >/dev/null 2>&1; then
      # KNOWLEDGE: Home Manager activation supplies a minimal PATH; the
      # installer needs Git to fetch the pinned source, awk for its build
      # hook, and Go plus a C compiler to build its usagebar binary with cgo.
      export PATH="${
        lib.makeBinPath [
          pkgs.gitMinimal
          pkgs.gawk
          pkgs.go
          pkgs.stdenv.cc
        ]
      }:$PATH"
      ${herdr} plugin install senna-lang/herdr-agent-usage --ref ${lib.escapeShellArg usagebarRevision} --yes
    fi
  '';

  # EXPLANATION: The plugin records when a quota resets. A monotonic timer
  # invokes its action to check for due continuations.
  systemd.user.services.herdr-continuations = {
    Unit.Description = "Check Herdr agents waiting for usage limits";
    Service = {
      Type = "oneshot";
      ExecStart = "${herdr} plugin action invoke otakutyrant.continuations.fire";
    };
  };

  systemd.user.timers.herdr-continuations = {
    Unit.Description = "Recheck usage-limited Herdr agents";
    Timer = {
      OnBootSec = "2min";
      OnUnitActiveSec = "2min";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
