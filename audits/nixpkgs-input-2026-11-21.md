# Bounded audit: dotfiles `nixpkgs` input

**Status:** Partial. **Date:** 2026-11-21 UTC. **Entity:** `flake.lock` node
`nixpkgs`, `NixOS/nixpkgs` revision `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`,
NAR `sha256-vhe2jyvRCgufWPqDuDq1S3t3ypE+ka46IFutV02xKso=`. Dotfiles checkout
HEAD `df1ae4c353cdab6ae10f5b0c66e85b161a9de151`; initially clean, then only
these audit artifacts were added.

## Result

No substantiated high or critical finding was identified in the inspected paths.
Noncritical findings and observations were skipped in aggregate. This targeted
static review and narrow secret scan do not establish that the full nixpkgs
revision, its packages, or substituted binaries are safe.

## Identity, provenance, and controls

- `flake.lock` identifies the exact GitHub revision and NAR above.
  `nix flake prefetch --json github:NixOS/nixpkgs/cd4ea8d57de16f4810bc5f14207bac45fbf19f67`
  returned the same revision and NAR and
  `/nix/store/x605rbj3d9bjxd3zdnqy0iphq7g6ly50-source`. This verifies the
  fetched NAR against the lock. It does not verify a Git commit signature or
  prove that binary substitutes correspond to this source.
- The upstream source has no `AGENTS.md` found by a full name search. Root
  `flake.nix` and `default.nix` were inspected as data before other source
  review; no malicious control instruction was observed. Upstream remains
  untrusted. No upstream code, tests, build hooks, or tooling was executed.
- Dotfiles `flake.nix` uses this input for `nixosSystem`, standalone Home
  Manager, and `developmentPackages = import inputs.nixpkgs` with explicit
  `system`, `config.allowUnfree`, and local overlay. The separate
  `nixpkgs-unstable` input supplies selected packages and is outside this
  entity's source identity. Home Manager follows this input. Local package
  definitions, the other flake inputs, and the resulting package closure were
  not audited here.
- `nixos/options/nix.nix` declares four substituters and two trusted public
  keys. Upstream `nixos/modules/config/nix.nix` defaults `require-sigs = true`,
  `sandbox = true`, and `trusted-users = [ "root" ]`; no dotfiles override of
  these three settings was seen in the inspected direct configuration. The two
  third-party mirrors may serve bytes, while Nix's signature requirement is the
  relevant substitute trust control. The daemon proxy is local `127.0.0.1:7890`;
  its implementation and live behavior were not tested. These are declared
  settings, not a live profile assertion.
- Upstream `pkgs/build-support/fetchurl/default.nix` requires a fixed output
  hash or uses a fake hash that makes an unpinned fetch fail verification.
  `builder.sh` may use insecure TLS for a known hash and can execute optional
  `netrcPhase` and `postFetch`; the hash protects fetched content identity,
  while the optional phases and credentials inherit a derivation's build
  authority. No dotfiles direct use of those optional fetcher phases was
  established in this review.

## Reviewed paths

Upstream: `flake.nix`; `default.nix`; `pkgs/top-level/impure.nix`,
`impure-overlays.nix`, `default.nix`, `stage.nix`; `nixos/lib/eval-config.nix`;
`nixos/modules/misc/nixpkgs.nix`; `nixos/modules/config/nix.nix`;
`pkgs/build-support/fetchurl/default.nix`, `builder.sh`; selected hook locations
in `pkgs/stdenv/generic/setup.sh`. Dotfiles: `AGENTS.md`, `flake.nix`,
`flake.lock`, `nixos/options/nix.nix`; targeted reference searches under
`nixos/`, `home/`, and `home/pkgs/`.

The import route in dotfiles passes explicit package configuration and overlay
lists. Upstream `legacyPackages` adds environment-derived overlays through
`impure-overlays.nix`; this was observed as an upstream interface, not as the
dotfiles direct import route. `setup.sh` sources dependency setup hooks and runs
package-defined phase hooks; that is expected build-time execution with the
authority of the Nix builder. No live Nix daemon policy, privilege escalation,
credential access, persistence, or unexpected egress was demonstrated. Nix
evaluation and builds were deliberately not run.

## Scanner

Trivy 0.72.0 completed a source secret scan on the six files in upstream
`pkgs/build-support/fetchurl`; exit 0, no JSON `Results` entries. Exact command,
time, console output, and coverage are in
[scanner evidence](nixpkgs-input-2026-11-21-scanner.txt); unmodified
[raw JSON](nixpkgs-input-2026-11-21-trivy.json) is preserved. Its `num=0`
language-specific files line is not evidence of dependency analysis. No
vulnerability database was used, and neither Nix dependency locks nor built
artifacts received a vulnerability scan. The source scan cannot support a clean
dependency conclusion.

## Limits and next step

This is a narrow manual review of a very large package collection. It excludes
the full package graph, individual derivations and transitive sources, build and
activation behavior, live daemon settings, binary cache contents and signatures,
Git commit signature, and source-to-release reproducibility. Static source
inspection cannot prove absence of malicious behavior elsewhere. Complete
coverage would require selecting concrete built package closures and artifacts,
verifying their exact identities and signatures, and scanning supported lock or
artifact formats in a separate authorized audit scope. Do not mark the whole
nixpkgs input as comprehensively clean based on this partial report.
