# Direnv Home Manager module audit

Date: 2026-11-14 UTC. Checkout commit:
`a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821` (initial working tree clean). Scope:
`home/options/programs/direnv.nix` at SHA-256
`431505f0d9484673646602b58001e7510299ce7affb248a75a171a4e1f04ca70`; root
`.envrc` (SHA-256
`0f1290b5405769ac8ae4e8bd867c08b6fd03f751d3410dbb55f34f325a3535d3`) and relevant
Nushell configuration were context only. This checkout is explicitly
user-declared trusted. `AGENTS.md`, `.envrc`, `flake.nix`, and `flake.lock` were
inspected as data before scanning; no malicious control instruction was
observed.

**Result: completed scoped static review; no critical issue identified.**
Critical findings: 0. Noncritical findings skipped: 0.

The module enables Home Manager's direnv package, Nushell integration, and
nix-direnv. It contains no auto-approval, shell command, credential path,
persistence service, privilege grant, or custom network endpoint. Direnv's
approval of an `.envrc` is the execution boundary: the Nushell hook asks direnv
to update the current shell environment, and an approved `.envrc` executes with
the invoking user's privileges. The repository `.envrc` contains only
`use flake`; it does not contain a direct credential read, network command, or
persistence action. Approval must still be scoped to a trusted checkout and
repeated when the `.envrc` changes. The workflow's automatic authorization rule
is limited to resolved paths under `~/Projects/`, so it does not cover this
`~/tmp` checkout.

`use flake` hands execution to nix-direnv/Nix for the default development shell.
The root lock file pins inputs, including the local Zhongdou Sans Git input, but
a changed lock or flake can change evaluated code; the root flake and package
internals have separate inventory entities and were not audited here. Nix
evaluation and fetching may use the Nix store, daemon, cache, and network. An
approved `.envrc` inherits the user's ordinary environment and authority. No
extra confinement is declared by this module.

Scanner evidence is in [scanner evidence](direnv-module-2026-11-14-scanner.txt).
Trivy's secret scan reported no matches on the two exact artifacts. Its
misconfiguration scanner recognized zero configuration files, so that portion
gives no Nix/direnv policy coverage. This review did not execute `.envrc`, Nix
evaluation/builds, application code, or Home Manager activation; it did not
assess package implementation, dependency vulnerabilities, or the root flake as
independent entities. No network egress restriction was independently verified
for this worker; Trivy fetched its checks bundle. No CodeQL analysis was run
because these two artifacts have no supported CodeQL language extractor.
