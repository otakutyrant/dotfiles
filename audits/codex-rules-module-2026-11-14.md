# Codex command-rule module audit

- Date: 2026-11-14 UTC. Checkout: `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`
  (clean before report creation). Trusted by explicit user declaration.
- Identity: `home/options/programs/codex-rules.nix` SHA-256
  `81438139c2823ac0fc3ba196bd564a599608fc5f49f223f115837d3f185f4b82`.
- Scope: that module and its directly owned `home/files/codex/safety.rules` and
  `home/files/libexec/copy_codex_rules.nu`; adjacent Home Manager entrypoints
  and project instructions were read only for integration context. No source
  changes or repository code execution.
- Control-file gate: read `AGENTS.md`, `flake.nix`, `flake.lock`, `.envrc`, and
  `nurfile` as data before the audit. No malicious control instructions
  observed.

## Result

No critical finding identified in this bounded review. Noncritical findings
skipped: 0. No evidence of malicious behavior. The broad approvals for `nur`,
`sandbox`, `codex-sandbox`, formatters, and user service control are explicit
policy choices. They do not change the trusted outer sandbox's mounts or
authority. Prefix rules are convenience approval matches, not comprehensive
shell-policy enforcement; `AGENTS.md` explicitly applies the prohibitions across
equivalent spellings and tools.

The Nix module renders all pattern, decision, justification, and example values
with `builtins.toJSON`, avoiding direct rule-language interpolation.
`codex execpolicy check` (Codex 0.163.0) parsed the raw safety rules and
returned `forbidden` for sampled prohibited operations. Where both `prompt` and
`forbidden` matched, the final decision was `forbidden`. The known
prefix-matching limit was also confirmed. The generated `tools.rules` was
reviewed from its Nix declaration, not evaluated as a rendered Home Manager
artifact.

The activation hook runs after `linkGeneration`, quotes the XDG rules directory
using `lib.escapeShellArg`, and supplies fixed Nix-store sources to the Nushell
helper. The helper preserves changed targets in a newly created backup
directory, then copies with `--no-clobber`; it does not overwrite
`default.rules`. Source files are owned by `otakutyrant:users` at mode `0644`.
The installed rules observed in this environment are owned by the same user at
mode `0444`, in a mode `0755` rules directory. These modes limit accidental
edits but are not a security boundary against the owning user. No critical
privilege escalation or cross-user write path was identified. A user-owned
symlink or directory can redirect writes within the user's own authority; this
audit did not treat same-user control of Codex configuration as a sandbox
escape.

Read-only syntax checks:
`nix-instantiate --parse home/options/programs/codex-rules.nix >/dev/null`
exited 0;
`nu --no-config-file --ide-check 10000 home/files/libexec/copy_codex_rules.nu`
reported hints only. No activation, build, task, or copy helper was executed.

## Limits and next step

Trivy 0.76.2 scanned the three actual source files for secrets and reported
none; see [scanner evidence](codex-rules-module-2026-11-14-scanner.txt). Its
secret scan does not cover rule semantics, Nix dependency vulnerabilities, or
runtime activation. No full Home Manager evaluation or activation was run, and
no exploit attempt was made. The appropriate next step is to retain this report
with the audit ledger when the checkout's audit artifacts are collected; this
worker did not modify the inventory or ledger.
