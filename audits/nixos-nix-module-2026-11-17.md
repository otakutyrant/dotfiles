# Audit worker report: Nix daemon options

- **Entity:** `module/nixos/options/nix.nix`
- **Exact source identity:** SHA-256
  `7ca9d09aec02f675b42027f26d7c22e42478d0aab4cfce0df57b51610966cccc`
- **Checkout revision:** `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`; working
  tree clean before report artifacts were written
- **Review date:** 2026-11-17 UTC
- **Status:** Partial scanner coverage; manual review of the requested entity
  complete

## Result

No critical finding identified in the inspected configuration. Noncritical
findings skipped: 0. This result is limited to the exact file and the narrow
context below; it does not establish the safety of the running Nix daemon,
remote caches, or the pinned packages.

## Scope and evidence

Root `AGENTS.md`, `flake.nix`, `flake.lock`, and `nurfile` were inspected as
data before analysis. No malicious control content was identified. The checkout
is the user-designated trusted, dedicated dotfiles copy under `~/tmp`; the Git
remote points to the user's local dotfiles checkout. Git metadata was not used
as proof of trust. `nixos/configuration.nix` and `lib/import-modules.nix` show
that the target is discovered by the NixOS configuration. Searches of NixOS
options and modules found no other declarations for `trusted-users`,
substituters, trusted keys, proxy, or daemon sandbox settings in the inspected
tree. No evaluation, build, activation, repository script, or upstream code was
run.

The target configures two HTTPS mirrors, the CUDA cache, and the official Nix
cache as substituters (`nixos/options/nix.nix:11-20`). It declares signing keys
for the CUDA and official caches. Its daemon proxy points to a loopback service
on port 7890, with selected hosts bypassing the proxy (`:38-55`). It enables
store deduplication, XDG profile paths, and weekly GC of generations older than
14 days (`:5-10`, `:60-65`). `programs.nh.flake` references the user's local
checkout (`:31-36`). These are configuration declarations, not evidence of the
live daemon's state.

The file grants no additional `trusted-users`, does not disable signature
requirements or the build sandbox, and defines no executable install/update
hook. It embeds no credential. Remote cache use and the daemon's proxy are the
relevant network paths; cache signatures constrain accepted store objects, while
any configured trusted signing key carries authority to supply signed store
content. The loopback proxy is a local dependency, and this file does not
establish that service's ownership or behavior. No direct secret access,
privileged service user change, device/IPC grant, or persistence mechanism
beyond the declared GC and Nix settings was found. Provenance was limited to the
exact file hash, checkout revision, and pinned flake input records; upstream
cache operators and live store artifacts were not verified.

## External scanner

Trivy 0.72.0 scanned the exact target from the sandboxed workspace. The exact
command, UTC time, checks bundle digest/download time, exit status, sanitized
output, and coverage are in
[scanner evidence](nixos-nix-module-2026-11-17-scanner.txt). Built-in secret
scanning returned no matches. Trivy detected zero supported configuration files
for misconfiguration scanning: **its result does not assess Nix daemon policy**.
The exact-file scan did not cover package dependencies or live daemon behavior.
Thus the external scanner requirement has only partial relevant coverage, and
this report does not claim a clean Nix policy scan.

## Limits and next step

This was static, read-only review. Effective Nix defaults and settings may
differ from the declared source after module merges or deployment; neither was
evaluated or queried. Cache content, local proxy service, build hooks in other
entities, and network traffic were outside this one-entity scope. A future
authorized audit could verify the effective daemon configuration and cache
provenance as separate scope. No source changes are proposed by this worker.

Interpretation of Nix trust settings follows the
[Nix reference manual](https://nix.dev/manual/nix/2.35/command-ref/conf-file);
Trivy secret-scan scope follows the
[Trivy 0.72 documentation](https://trivy.dev/docs/v0.72/guide/scanner/secret/).
