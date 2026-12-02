{
  config,
  pkgs,
  tyrantSkills,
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
  # repository-owned CLI defaults to every invocation.
  codexWithFasterScrolling = pkgs.symlinkJoin {
    name = "codex-with-faster-scrolling";
    # Home Manager uses the package version to distinguish modern TOML Codex
    # releases, which support CODEX_HOME, from the legacy YAML client. Preserve
    # it across the wrapper or home.preferXdgDirectories silently has no effect.
    inherit (codexLatest) version;
    paths = [ codexLatest ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    # Sequential audits prepare dedicated checkouts under ~/tmp. Give the outer
    # workspace-write Codex session that tree; codex-sandbox still enforces the
    # worker's separate Bubblewrap boundary.
    # no-bash-allow: Nix stdenv runs this build or wrapper phase through its shell interface.
    postBuild = ''
      wrapProgram $out/bin/codex \
        --add-flags "--config tui.mouse_scroll_speed=3.0" \
        --add-flags "--config sandbox_workspace_write.writable_roots='[\"${config.home.homeDirectory}/tmp\"]'"
    '';
  };
in
{
  # Codex reads this context as its global behavior prompt. Command policy is
  # owned by the recursively imported codex-rules.nix sibling module.
  programs.codex = {
    enable = true;
    package = codexWithFasterScrolling;
    context = builtins.readFile ../../files/AGENTS.md;
    # Declare every installed skill through Home Manager so dotfiles owns the
    # complete directories under CODEX_HOME/skills. Codex rejects a symlinked
    # SKILL.md whose canonical path escapes the skill root.
    skills.english-writing-teacher = "${tyrantSkills}/english-writing-teacher";
    skills.project-agents-md = "${tyrantSkills}/project-agents-md";
    # Keep AGENTS.md structure separate from full project-convention adoption.
    skills.tyrant-agent-md-specification = "${tyrantSkills}/tyrant-agent-md-specification";
    skills.prompts-as-comments = "${tyrantSkills}/prompts-as-comments";
    skills.review-command-permissions = "${tyrantSkills}/review-command-permissions";
  };

  # Keep project routing below ~/Projects instead of loading it in every Codex
  # session through the global context. Replace the pre-existing unmanaged file
  # during the first activation so Home Manager can assume ownership.
  home.file."Projects/AGENTS.md" = {
    source = ../../files/Projects/AGENTS.md;
    force = true;
  };

  # These packages are introduced specifically for Codex-driven development.
  # codex-rules.nix asserts that every package referenced by a generated rule
  # is declared in the final merged home.packages value.
  home.packages = [
    pkgs.shellcheck # Codex uses ShellCheck to lint maintained sh and Bash scripts.
    pkgs.shfmt # Codex uses shfmt to format maintained sh and Bash scripts.
    pkgs.actionlint # Codex uses actionlint to validate GitHub Actions workflows.
    pkgs.difftastic # Codex uses the `difft` binary for syntax-aware code review.
    pkgs.deadnix
    pkgs.nufmt
    pkgs.statix
    pkgs.desktop-file-utils
    pkgs.selene
    pkgs.nu-lint
    pkgs.strace # Codex uses strace to diagnose process and system-call behavior.
    pkgs.rsync # Codex uses rsync for efficient, metadata-aware file synchronization.
    pkgs.lsof # Codex uses lsof to identify processes that hold files or sockets.
    pkgs.iproute2 # Codex uses the iproute2 `ss` command to inspect network sockets.
  ];
}
