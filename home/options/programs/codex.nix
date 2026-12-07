{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Upstream 0.173.0 is newer than the pinned unstable recipe's 0.172.0.
  # Retain nixpkgs' build and runtime fixes until its package catches up.
  codexLatest = pkgs.unstable.codex.overrideAttrs (
    finalAttrs: _previous: {
      version = "0.173.0";
      buildCommit = "1920a2494b8717bb64337a9b49a3fac4af586109";
      src = pkgs.fetchFromGitHub {
        owner = "openai";
        repo = "codex";
        rev = finalAttrs.buildCommit;
        hash = "sha256-zkDGLrm3Axi1raJlliepPzeS9PU2VwnlddFnrSr63x4=";
      };
      cargoHash = "sha256-yG1XYjACXbsDMaNe8rHYKJxi7NbGg09kJMb72FfwTvA=";
    }
  );
  # Intentionally use unstable for bleeding-edge Codex releases and features.
  # Keep Codex's mutable config.toml under Codex's control while applying
  # repository-owned CLI defaults to every invocation. Route eligible prompts
  # to automatic review within the workspace-write sandbox.
  codexWithFasterScrolling = pkgs.symlinkJoin {
    name = "codex-with-faster-scrolling";
    # Home Manager uses the package version to distinguish modern TOML Codex
    # releases, which support CODEX_HOME, from the legacy YAML client. Preserve
    # it across the wrapper or home.preferXdgDirectories silently has no effect.
    inherit (codexLatest) version;
    paths = [ codexLatest ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    # Sequential audits prepare dedicated checkouts under ~/tmp. The trusted
    # Projects under ~/Projects are user-owned or explicitly trusted and need
    # direct edits from Codex sessions opened in dotfiles. codex-sandbox still
    # enforces a separate Bubblewrap boundary for untrusted repositories.
    # no-bash-allow: Nix stdenv runs this build or wrapper phase through its shell interface.
    postBuild = ''
      wrapProgram $out/bin/codex \
        --add-flags "--config approval_policy=on-request" \
        --add-flags "--config sandbox_mode=workspace-write" \
        --add-flags "--config approvals_reviewer=auto_review" \
        --add-flags "--config tui.mouse_scroll_speed=3.0" \
        --add-flags "--config sandbox_workspace_write.writable_roots='[\"${config.home.homeDirectory}/tmp\",\"${config.home.homeDirectory}/Projects\"]'"
    '';
  };
in
{
  # Codex reads this context as its global behavior prompt.
  programs.codex = {
    enable = true;
    package = codexWithFasterScrolling;
    context = builtins.readFile ../../files/AGENTS.md;
  };

  # The former rule files were copied into Codex's mutable config directory.
  # Archive only those two files after the rules module has been retired.
  # no-bash-allow: Home Manager activation requires its shell DAG interface.
  home.activation.retireCodexRules = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${pkgs.nushell}/bin/nu --no-config-file ${../../files/libexec/retire_codex_rules.nu} \
      ${lib.escapeShellArg "${config.xdg.configHome}/codex/rules"} \
      ${lib.escapeShellArg "${config.xdg.stateHome}/codex/rule-backups"}
  '';

  # Keep project routing below ~/Projects instead of loading it in every Codex
  # session through the global context. Replace the pre-existing unmanaged file
  # during the first activation so Home Manager can assume ownership.
  home.file."Projects/AGENTS.md" = {
    source = ../../files/Projects/AGENTS.md;
    force = true;
  };

  # General diagnostics and file utilities for Codex-driven development.
  home.packages = [
    pkgs.strace # Codex uses strace to diagnose process and system-call behavior.
    pkgs.rsync # Codex uses rsync for efficient, metadata-aware file synchronization.
    pkgs.lsof # Codex uses lsof to identify processes that hold files or sockets.
    pkgs.iproute2 # Codex uses the iproute2 `ss` command to inspect network sockets.
  ];
}
