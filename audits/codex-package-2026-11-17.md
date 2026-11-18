# Audit worker report: `package/codex` 0.163.0

**Date:** 2026-11-17 UTC **Result:** Partial audit with a critical dependency
advisory; package-level exploitability unconfirmed. Retain the dedicated
workspace for follow-up. **Scope:** Base upstream CLI only. The scroll-speed
wrapper in `home/options/programs/codex.nix` is a separate inventory entity and
was read only for declaration context.

## Identity and provenance

- Trusted dotfiles checkout: `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`,
  initially clean. The user explicitly identified this dedicated checkout as
  trusted. Its `AGENTS.md`, `flake.nix`, and `flake.lock` were read as data
  first; no malicious control content was found.
- Installed output: `/nix/store/03h8zqzsxqrvlr143r5h2vzzx8mhqp95-codex-0.163.0`;
  `nix hash path` returned
  `sha256-wAxtoAMxGq7uUcwTJdQZlbcOCecdeYO0Zj1+zgOey70=`. `codex-package.json`
  declares version `0.163.0`, target `x86_64-unknown-linux-gnu`, and `bin/codex`
  as entrypoint.
- Pinned nixpkgs-unstable revision: `02c087f3fe673c9e317f206a627cb6b910336dbe`.
  The store source `/nix/store/87lfqfz7mc5dm4w75qikxhd6lkr9jisr-source` hashes
  to the lockfile's `sha256-IoNisKcGbUjdd45qCqywGMCYmZ5EnkxezvLII0FWwNA=`.
  Recipe: `pkgs/by-name/co/codex/package.nix`.
- Recipe pins upstream `openai/codex` commit
  `83086188ae0614bd882818ff1aa23f3194962012`, source hash
  `sha256-Fa9dfiGJy+uqSF4A0EM6AQQhhjQdu+jfhKzqXid9PNA=`, and Cargo vendor hash
  `sha256-TG1fDHQCRDDbk+G0NS/9NTouJupq0Zisi4LIJY4SgYw=`. The downloaded GitHub
  archive was inspected as data, including its AGENTS files and manifests,
  before extraction; no malicious control content was found. The extracted
  source independently hashed to the recipe's source hash. Its
  `codex-rs/Cargo.toml` declares `0.163.0`; Cargo.lock SHA-256 is
  `17cdd862471774ba7aef836aaf0a0a3ed76bd23e503b1fc7278c89d1f2719d03`.
- This Nix recipe builds Rust source; it does not install the upstream release
  executable. It builds `codex-cli`, `codex-code-mode-host`, and
  `codex-voice-host`. It also fetches hash-pinned prebuilt `librusty_v8` 150.4.0
  and source binding, links system OpenSSL, GStreamer/Opus/ALSA/glibc, and
  installs fixed store links to Bubblewrap and ripgrep. These native components
  were not given a complete vulnerability inventory by Trivy.

## Critical advisory lead C-01: `zip` 2.4.2

**Severity:** Critical at dependency/advisory level (GHSA CVSS 4.0 9.4);
**confidence:** high that the affected version is in the CLI dependency graph,
low that the described exploit is reachable in this package.

Trivy reported `CVE-2026-115905` / `GHSA-m665-v7pm-7grj` for `zip@2.4.2` in the
pinned Cargo.lock. The advisory affects versions through 9.0.4 and says a
dual-header ZIP can look benign to a central-directory reader but cause a later
streaming reader to extract an attacker-selected local-header path. A successful
exploit needs attacker-controlled ZIP input, a security decision based on
`ZipArchive`, and subsequent extraction of that same archive through
`ZipStreamReader` or an equivalent local-header parser into a sensitive writable
location. This could bypass file screening and overwrite files, potentially
leading to code execution under that downstream process's privileges.

`codex-rs/cli/Cargo.toml:45` depends on `codex-core-plugins`, which declares
`zip` at `core-plugins/Cargo.toml:59`; the root workspace pins `zip = "2.4.2"`
at `Cargo.toml:552`. Codex's reviewed ZIP extraction at
`core-plugins/src/startup_sync.rs:1033-1109` uses `ZipArchive::by_index`,
rejects paths for which `enclosed_name()` fails, removes the archive root
component, and writes under a newly staged directory. A source-wide search found
no `ZipStreamReader` use. Thus the vulnerable dependency is present, but the
advisory's cross-reader exploit prerequisite was **not observed** in the
inspected Codex path. This is a scanner lead, not a demonstrated critical Codex
exploit.

**Action:** Keep the critical advisory visible until the package moves to a
patched `zip` or receives a reviewed backport. Before treating it as exploitable
in Codex, verify whether any reachable plugin or delegated extraction path
reparses these ZIP bytes with a local-header streaming reader; add a
conflicting-header regression test for any such path. Do not use a
`ZipArchive`-only check to authorize a later different ZIP extractor.
[Upstream advisory](https://github.com/zip-rs/zip2/security/advisories/GHSA-m665-v7pm-7grj);
[upstream fix](https://github.com/zip-rs/zip2/commit/8068ab480ccf8daa7411424e365fcdbe6d09443e).

## Other reviewed boundaries

- **Install and update:** `postInstall` installs metadata and fixed helper links
  and runs completion generation at build time. The updater scripts are nixpkgs
  maintainer `passthru.updateScript`, not installed user-session hooks. The
  recipe's `no-daemon_auto_start.patch` changes daemon auto start to false. The
  installed Nix path resolves to `InstallMethod::Other` in
  `install-context/src/lib.rs:288-305`, for which
  `tui/src/update_action.rs:27-44` supplies no replacement command. Startup
  update checking may still contact the GitHub release API
  (`tui/src/updates.rs:25-45,66-91`) and cache a version; this is not automatic
  installation.
- **Commands and approvals:** The CLI has an explicit dangerous bypass option
  (`exec/src/lib.rs:343-347`). Normal tool execution routes through
  `core/src/tools/orchestrator.rs:145-225` for approval and through
  `core/src/tools/sandboxing.rs:196-306` for sandbox policy; denied reads are
  preserved on escalated paths in the reviewed logic. Project-local config,
  hooks, and exec policies are gated on explicit project trust in
  `config/src/loader/mod.rs:1057-1129`. User-configured command hooks launch a
  shell with a filtered environment
  (`hooks/src/engine/command_runner.rs:225-252,385-424`), so a trusted hook has
  ordinary user privileges and needs deliberate configuration. No bypass or
  malicious command was established from this static review.
- **Files, credentials, network, IPC, persistence:** Authentication can use
  `$CODEX_HOME/auth.json` or keyring; new auth files are opened mode 0600
  (`login/src/auth/storage.rs:163-242`). The application also persists
  session/config/update data under its selected home. The CLI can read files and
  launch processes in its authorized work area, contact configured model and
  service endpoints, run a short-lived loopback OAuth callback server
  (`login/src/server.rs:182-194`), and connect to local daemon Unix sockets when
  those features are used. These are broad agent capabilities; their effective
  limits depend on user configuration and the surrounding sandbox. No credential
  disclosure or unintended persistence was established here.
- **Installed output:** Four ELF executables are present, including the voice
  host under `codex-resources`; no setuid/setgid file was found. Their direct
  dynamic libraries and RPATHs point to Nix store paths. The fixed symlink-root
  patch (`nix-package-layout.patch`) permits only specified Nix store
  helper/runtime roots in package validation; `nix-voice-runtime.patch` likewise
  limits voice runtime links. This review did not reverse engineer the binaries
  or prove byte-for-byte source correspondence beyond Nix hashes/recipe
  provenance.

## Scanner, limits, and disposition

Trivy 0.72.0 scanned the exact extracted `codex-rs/Cargo.lock` with a real
vulnerability DB: 1,474 Rust package records, 35 advisories, including C-01. The
remaining **34 non-critical findings were skipped in aggregate**, as instructed.
A second Trivy pass over the installed output found zero language package
inventories and therefore supplies no native-binary clearance. Exact commands,
times, database metadata, exit codes, and sanitized counts are in
[scanner evidence](codex-package-2026-11-17-scanner.txt). Trivy's exit code 0
means the command succeeded under its default exit-code policy, not that there
were no advisories.

This was a read-only static review. No Codex binary, upstream script, repository
command, tests, build, source patch, or configuration activation was executed.
Trivy scanned a workspace lockfile, which may include crates outside the shipped
target; the direct `codex-core-plugins` dependency supports relevance of `zip`,
but compiled feature and runtime reachability were not dynamically verified.
Native V8 and linked libraries, network behavior, OAuth/IPC runtime protections,
and source-to-machine-code equivalence remain partially covered. No independent
Kimi review was available. The dedicated source/scanner workspace is retained
because of the critical advisory lead. No sibling entity was audited in this
worker run. The user has authorized the parent audit to continue to the next
inventory entity.
