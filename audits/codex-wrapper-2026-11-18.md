# Audit worker report: `package/codex-with-faster-scrolling` 0.163.0

- **Date:** 2026-11-18 UTC. **Status:** Completed for the generated wrapper and
  local packaging scope; one high-severity least-privilege finding.
- **Source:** trusted dotfiles commit
  `df1ae4c353cdab6ae10f5b0c66e85b161a9de151`; worktree initially clean. This
  checkout is under `~/tmp`.
- **Exact output:**
  `/nix/store/9ca5gvwj5dk3i0rr6lxmr8i2chx6rn8j-codex-with-faster-scrolling`;
  `nix hash path` = `sha256-ujmUzxWCMkfX/9DaKI6A+LmdrEJ8JXZ9Jp6IvXugcuU=`.
- **Base output:** `/nix/store/03h8zqzsxqrvlr143r5h2vzzx8mhqp95-codex-0.163.0`,
  identified by its `codex-package.json`. The prior 2026-11-17 report audited a
  different wrapper output and does not cover this one.

## Control files and artifact

Read `AGENTS.md`, `.envrc`, `flake.nix`, `nurfile`,
`home/options/programs/codex.nix`, and the base package manifest as data. No
malicious control-file instruction or manifest content was identified. No
repository code, Codex binary, activation, or upstream code was executed.

The exact generated `bin/codex` is a store-owned regular file with mode 0555. It
invokes an absolute Nix-store Bash 5.3p9 with `-e` and runs `exec -a "$0"` on
`bin/.codex-wrapped`, forwarding `"$@"` unchanged. The hidden executable is a
store symlink (mode 0777 as a symlink) resolving to the base package's
`bin/codex`, a regular file with mode 0555. The wrapper directory is mode 0555.
`diff -qr` reports only `bin/codex` changed and `bin/.codex-wrapped` added; the
remaining corresponding paths match the base tree.

The wrapper supplies two argument pairs before caller arguments:
`--config tui.mouse_scroll_speed=3.0` and
`--config sandbox_workspace_write.writable_roots='["/home/otakutyrant/tmp"]'`.
Shell quoting makes the latter a single TOML array value, and `"$@"` prevents
shell splitting or interpolation of caller arguments. For Codex 0.163.0,
upstream CLI source collects repeatable `--config` values and applies them in
order, replacing a duplicate key with the later value. Thus caller-supplied
later `--config sandbox_workspace_write.writable_roots=...` can replace this
default. The CLI override layer is above ordinary user/project config, although
managed policy can take higher precedence. This is a default grant, not an
immutable guardrail. Sources:
[CLI parser](https://github.com/openai/codex/blob/rust-v0.163.0/codex-rs/utils/cli/src/config_override.rs),
[override application](https://github.com/openai/codex/blob/rust-v0.163.0/codex-rs/config/src/overrides.rs),
[layer order](https://github.com/openai/codex/blob/rust-v0.163.0/codex-rs/config/src/loader/mod.rs).

The generated script contains no install/update hook, network call, credential
lookup, sourced file, `PATH` lookup, or persistence logic. The Nix expression
adds a `symlinkJoin`/`makeWrapper` build step, not a runtime hook. Runtime
process, environment, credential, and network authority otherwise remain those
of the base Codex process and its launch context; the wrapper does not itself
enforce those boundaries. No source-to-release difference beyond the generated
wrapper and symlink was observed in this bounded comparison.

## Finding WRP-001 — High: global write grant to `~/tmp`

**Confidence:** High for the configured grant; no runtime exploit was attempted.
**Evidence:** `home/options/programs/codex.nix:27` and the exact generated
`bin/codex` add `/home/otakutyrant/tmp` to
`sandbox_workspace_write.writable_roots` on every wrapper invocation. The path
is the shared parent of independent temporary checkouts, including unrelated
untrusted repositories and audit workspaces.

**Prerequisites and impact:** An outer Codex session must use workspace-write
sandboxing, and an agent tool call must be induced or mistaken into writing
outside its active checkout. The blanket root then permits modification of other
files below `~/tmp` under Codex's own sandbox policy, potentially altering
another audit's source or evidence. This does not by itself show such a write
occurred. A narrower, per-session checkout grant would limit cross-workspace
integrity exposure; verify that a workspace-write invocation cannot modify a
sibling checkout while the intended audit checkout remains writable.

**Boundary distinction:** `codex-sandbox` calls the trusted `sandbox` launcher,
which uses Bubblewrap to bind only the current repository as ordinary writable
host storage, mounts a private `/tmp`, and explicitly disables Codex's inner
sandbox. Its outer filesystem boundary is therefore separate from this CLI
setting. This wrapper flag cannot expand a worker's Bubblewrap mounts. The
trusted launcher shares network and mounts selected agent state; those
capabilities are governed by the launcher, not this wrapper. Inspection of
launcher source is static and does not verify this session's actual mount or
network policy.

## Scanner and limits

ShellCheck 0.11.0 scanned the exact generated Bash file at 2026-11-18T04:43:33Z
UTC with exit 0 and no diagnostics.
[Scanner evidence](codex-wrapper-2026-11-18-scanner.txt) records the exact
command, hash, rules, exit status, and coverage. It is a shell syntax/static
warning scan, not a vulnerability scan of the base ELF or dependency graph. No
critical or malicious behavior was identified within the wrapper scope.
Lower-severity observations were skipped in aggregate. Base Codex advisories,
executable behavior, hooks within the base binary, and dynamic permissions
remain outside this one-entity review.
