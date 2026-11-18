# flake-utils locked revision audit

**Scope:** `./source`, supplied as numtide/flake-utils revision
`11707dc2f618dd54ca8739b309ec4fc024de578b`, reviewed as untrusted data on
2026-11-12 UTC. `source` has no Git metadata, so the revision label could not be
independently checked. `nix hash path ./source` returned
`sha256-l0KFg5HjrsfsO/JpG+r7fRrqm12kzFHyUHqHCVpMMbI=`, exactly matching the
supplied dotfiles lock NAR hash. Source was not modified or executed.

## Result

**No critical issue found in the inspected artifact.** No `AGENTS.md` exists
under `source`; its Nix manifests, two lock files, GitHub Actions workflow, and
Dependabot configuration contain no malicious control instructions. This is a
static finding, not proof that downstream builds or imported consumer code are
safe.

The flake's own output imports local `lib.nix` and the locked
`nix-systems/default` systems input (`flake.nix:5-10`; `flake.lock:8-21`). Its
library exposes attribute transformations and templates. `meld` imports
caller-selected subflake paths (`lib.nix:188-190`); `simpleFlake` imports
caller-provided overlay, shell, and nixpkgs values (`simpleFlake.nix:26-52`).
These are intentional evaluation trust boundaries: a consumer must trust those
supplied paths and inputs. The library itself has no fetch, network,
environment-read, file-write, or arbitrary process-execution call in its
evaluation path. `mkApp` constructs a program path from a caller-provided
derivation and executable path (`lib.nix:192-201`); invoking the resulting app
is a separate consumer action.

`check-utils` creates derivations whose builder is `/bin/sh` and whose commands
are fixed `echo success > $out` or `exit 1` (`check-utils.nix:31-50`). These
commands run only if a consumer builds those checks, not during this review or
ordinary library evaluation. No credential or persistence mechanism was found.
Templates contain example flakes; their URL-based inputs and the example lock
are separate from the root locked dependency. CI uses `nix flake check` with
tag-based third-party actions (`.github/workflows/nix.yml:8-10`).

Noncritical observations skipped: 3 in aggregate.

Trivy 0.76.2 scanned the actual `./source` directory for secrets,
misconfiguration, and vulnerabilities. All commands exited 0 with zero results.
It recognized **zero configuration files and zero language-specific dependency
files**, so its vulnerability result does **not** assess either Nix
`flake.lock`, the pinned `nix-systems/default` input, Nix evaluation, or
derivation runtime dependencies. The misconfiguration scanner used embedded
checks after finding no cached downloadable checks. See `scanner-evidence.txt`
for exact invocations, database times, and scope. No upstream tests, builds,
scripts, or Nix evaluation were run. No CodeQL scan was run; no Nix extractor or
relevant suite was established for this small Nix source.
