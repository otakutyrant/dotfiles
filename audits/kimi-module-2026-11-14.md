# Kimi Home Manager module audit

- Entity: `module/home/options/programs/kimi.nix` (one entity only)
- Date: 2026-11-14 UTC
- Checkout: `/home/otakutyrant/tmp/dotfiles-audit-kimi-module-20261114`
- Commit: `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`
- Target SHA-256:
  `9719cc102caef96c99eedac47900f176bed6a461d90db66aa5b164f958940698` (verified
  with `sha256sum home/options/programs/kimi.nix`)
- Initial working tree: clean (`git status --short` emitted nothing)
- Result: No critical issue identified in the inspected module scope.
  Noncritical findings skipped: 0.

## Scope and trust

This checkout is under `~/tmp`; its local origin is the explicitly user-owned
`~/Projects/dotfiles`. Trust is based on the user's repository classification,
not Git metadata. I read root `AGENTS.md`, `home/files/AGENTS.md`, and the root
manifests (`flake.nix`, `flake.lock`, `nurfile`, `process-compose.yaml`,
`dotfiles.yml`) as data before source review. No malicious control-file
instruction or manifest hook requiring a stop was identified. I did not execute
repository or upstream code.

I reviewed the exact module, `home/configuration.nix`, the relevant `flake.nix`
overlay, `home/pkgs/kimi-code.nix`, `home/options/env.nix`,
`home/options/scripts.nix`, and the `home/files/bin/kimi-sandbox` and
`home/files/bin/sandbox` launchers as context. The latter files were inspected
as data, not audited as separate entities. The module installs
`pkgs.local.kimi-code`, sets `KIMI_CODE_HOME` from `config.xdg.configHome`,
installs the shared `AGENTS.md`, and creates `kimi-code/server/.keep` so the
launcher can mount private socket storage there.

## Security review

- **Code execution and hooks:** The module contains no command, hook, activation
  script, or direct execution. The package definition pins MoonshotAI
  `kimi-code` source revision `0523bafb39101d471683f4f53e052767f3add2ef` and a
  fixed source hash; its build runs an upstream asset check and pnpm native
  build. Those build scripts and the upstream artifact were not executed or
  independently verified in this module audit.
- **Provenance and dependency advisories:** The pinned source and dependency
  hash are visible in the package definition, but no upstream source-to-release
  comparison was performed. The user identified
  `audits/kimi-code-definition-2026-11-12.md` as a prior package audit with five
  critical lock advisories and unconfirmed built-CLI exploitability. That file
  is absent from this checkout, so its evidence cannot be verified here. Those
  package-scope advisories are neither dismissed nor reassigned to this module
  solely because it selects the package.
- **Credentials and filesystem:** The module places Kimi state in
  `${config.xdg.configHome}/kimi-code`. The launcher binds that state directory
  read-write to permit authentication and session persistence; the rest of the
  home is replaced by private filesystems. This access is intentional for Kimi's
  credentials and history. The module does not read or embed secrets.
- **Network, IPC, and devices:** The launcher shares the host network namespace,
  including localhost and LAN. It replaces the `server` subdirectory with tmpfs
  for private sockets, isolates IPC/PID namespaces, and exposes a minimal device
  tree. These are launcher capabilities, not new privileges added by the module.
  No network endpoint or IPC client is introduced by the module itself.
- **Privilege and sandbox boundary:** The launcher clears inherited environment
  variables, exposes only selected paths, and checks Nix trusted-user status
  before exposing the daemon. Its `--auto` flag allows Kimi to act without inner
  approval prompts inside that boundary. The module makes the package available
  as `kimi` as well as through the separately installed `kimi-sandbox` script;
  this audit does not establish how every invocation is launched. No privilege
  escalation or module-level sandbox bypass was demonstrated.
- **Persistence and purpose:** The managed instruction file and server mount
  point support the personal Home Manager Kimi integration. Session state
  persists in the configured XDG location; the server socket mount is temporary
  when the launcher is used. The module has one focused responsibility and fits
  the stated dotfiles purpose.

## Scanner

Trivy 0.76.2 ran against the actual target file with its generic secret scanner.
Exact command, UTC retrieval time, exit code, output, and coverage are in
[scanner evidence](kimi-module-2026-11-14-scanner.txt). Exit status was 0 with
no secret match. This scan does not assess Nix policy, transitive dependencies,
the upstream lock, or the built CLI.

## Limitations and next step

This is a static review of one module and selected context. It did not run Nix
evaluation, builds, launchers, or upstream code; it did not inspect live Kimi
state, test network restrictions, validate the packaged binary, or reproduce the
cited package advisories. The prior package report was unavailable in this
checkout. The module result does not establish safety of `package/kimi-code` or
`definition/home/pkgs/kimi-code.nix`; retain their independent audit status and
the prior report's original scope and severity. Preserve this report and scanner
evidence for ledger reconciliation by the coordinating audit process.
