{
  config,
  lib,
  pkgs,
  ...
}:

let
  herdr = "${pkgs.herdr}/bin/herdr";
  continuationsRevision = "3c783c0b0bf063d9c230755464357a87f7332013";
  # Temporary until senna-lang/herdr-agent-usage merges the Kimi support PR.
  usagebarRevision = "697a30defac549bc43b9c4d6bfcaabdc2ae5d5e7";
  pluginRegistry = "${config.xdg.configHome}/herdr/plugins.json";
in
{
  home.packages = [
    pkgs.herdr
    pkgs.python3
  ];

  xdg.configFile."herdr/config.toml".source = ../../files/herdr/config.toml;

  # Herdr manages GitHub plugin sources in its XDG registry. Migrate the old
  # local link once; Herdr refuses a managed install over a linked plugin.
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

  # The fork is user-owned and pinned. Herdr's install hook builds bin/usagebar
  # from this checkout; the upstream v0.5.28 release binary lacks Kimi support.
  # no-bash-allow: Home Manager activation runs the guarded Herdr registration through its required shell interface.
  home.activation.installHerdrAgentUsage = lib.hm.dag.entryAfter [ "installHerdrContinuations" ] ''
    if ! ${pkgs.jq}/bin/jq -e --arg revision ${lib.escapeShellArg usagebarRevision} '
      any(.[];
        .plugin_id == "usagebar" and .enabled == true and
        .source.kind == "github" and .source.owner == "otakutyrant" and
        .source.repo == "herdr-agent-usage" and .source.resolved_commit == $revision
      )
    ' ${lib.escapeShellArg pluginRegistry} >/dev/null 2>&1; then
      # Home Manager activation supplies a minimal PATH; the installer needs
      # Git to fetch the pinned source, awk for its build hook, and Go plus a C
      # compiler to build its usagebar binary with cgo.
      export PATH="${
        lib.makeBinPath [
          pkgs.gitMinimal
          pkgs.gawk
          pkgs.go
          pkgs.stdenv.cc
        ]
      }:$PATH"
      ${herdr} plugin install otakutyrant/herdr-agent-usage --ref ${lib.escapeShellArg usagebarRevision} --yes
    fi
  '';

  # Quota resets do not generate an agent event. The status hook arms a wall;
  # this timer delivers only due, unsent continuations while Herdr is open.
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
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
