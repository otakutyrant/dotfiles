# input/crane security audit worker report

**Status:** completed for the recorded static and dependency scope; no high or
critical finding identified. **Date:** 2026-11-20 UTC. **Entity:** only
`input/crane`. No repository source was edited.

## Identity and trust

- Dotfiles review checkout:
  `/home/otakutyrant/tmp/dotfiles-audit-input-crane-20261121`, Git commit
  `df1ae4c353cdab6ae10f5b0c66e85b161a9de151`, clean before artifact creation. It
  is a user-designated trusted dotfiles copy; Git origin was not used as trust
  evidence.
- `flake.lock` crane node: GitHub `ipetkov/crane`, revision
  `4b6527687cfd20da3c2ef8287e01b74c2d6c705b`, NAR hash
  `sha256-VFkNyxHxkqGp8gf8kfFMW1j6XeBy609kv6TE9uF/0Js=`. Upstream is
  **untrusted** under the supplied owner rule.
- `nix flake prefetch --json github:ipetkov/crane/4b6527687cfd20da3c2ef8287e01b74c2d6c705b`
  returned that exact revision and NAR hash and store path
  `/nix/store/pm2i73p0kgw8i4z4nnfwaixq83026l1f-source`. This verifies the
  fetched NAR identity against the lock, not independent publisher authenticity.
  No separate binary release is declared for this input; no source-to-binary
  comparison was possible.
- The fetched root contains no `AGENTS.md`. I inspected its file list, root
  `flake.nix`, `.envrc`, and `pkgs/crane-utils/Cargo.toml` as data before source
  behavior review. No malicious control content was observed. `flake.nix`
  declares a Cachix substituter/key and a pinned nixpkgs tarball fetch for
  outputs; `.envrc` says `use flake`; the Rust manifest declares ordinary crates
  and no package script.

## Use and execution boundary

The dotfiles root `flake.nix` does not declare or call crane directly. The lock
graph is `root → zhongdou-sans → nu-lint → crane`; `nu-lint.inputs.crane` is the
only lock edge to crane. Thus this is a **transitive flake input**, potentially
used when the selected nu-lint output is evaluated or built, not a direct root
dependency. I did not evaluate the consuming flake or build nu-lint, so the
exact executed crane derivations are not established.

Crane is a Nix library for Cargo builds. Its flake output can import
`default.nix`/`lib`, and system-specific packages can fetch a nixpkgs archive
from `test/flake.lock` (`flake.nix:17-32,102-129`). Its `nixConfig` advertises
`https://crane.cachix.org` and a trusted public key (`flake.nix:6-9`); whether a
caller accepts these settings is governed by that caller's Nix configuration.
This input itself neither changes the dotfiles `nixos/options/nix.nix` trust
settings nor grants a principal host privilege.

Nix evaluation may read source files and, for selected outputs/functions, fetch
pinned external sources. `registryFromGitIndex.nix:12-28` uses
`builtins.fetchGit` for a caller-provided index/revision, and
`downloadCargoPackageFromGit.nix:29-47` uses `builtins.fetchGit` when a hash is
absent or `fetchgit` when supplied. `registryFromSparse.nix:17-33` fetches a
hash-pinned registry config. These are explicit network and source trust
boundaries, not evidence of covert egress. `downloadCargoPackage.nix:20-28`
fetches registry tarballs with lock checksums. No hardcoded credential
collection or exfiltration endpoint was found in the narrowed library review.

Builds using crane execute Cargo, dependency build scripts and
project-controlled build phases inside their configured Nix build environment
(`lib/mkCargoDerivation.nix:100-145`). Crane's setup hooks set a build-local
`CARGO_HOME`, configure vendored sources, and install/cache artifacts
(`lib/setupHooks/configureCargoCommonVarsHook.sh`,
`configureCargoVendoredDepsHook.sh`, `installCargoArtifactsHook.sh`). The
vendored-source hook intentionally allows a project's more specific
`.cargo/config.toml` to override its source replacement; consumers must apply
the usual Nix build sandbox and source trust policy. Git dependency vendoring
runs `cargo metadata` over fetched source
(`lib/downloadCargoPackageFromGit.nix:68-145`), and the Git fetcher enables
submodules and LFS when hash-pinned. I did not run those paths. No service,
daemon, autostart entry, scheduled task, privileged device access, or persistent
user-state write is declared by crane itself in the inspected paths; build
outputs/caches are ordinary Nix/Cargo artifacts. A caller can pass additional
build arguments and hooks, so its permissions are ultimately the caller's build
sandbox permissions.

## Scanner and findings

OSV-Scanner 2.3.3 scanned the real, nonempty `pkgs/crane-utils/Cargo.lock` (21
packages) through a live OSV lookup at 2026-11-20 19:14:13 UTC. It exited 1 and
wrote [raw JSON](crane-input-2026-11-21-osv.json). Exact command, version, input
digest, retrieval time, sanitized result and limitations are in
[scanner evidence](crane-input-2026-11-21-scanner.txt). The scan did not run
Cargo, build scripts, or the upstream executable. It covers that Rust utility's
lockfile, not the Nix library, transitive flake graph, or a built artifact.

**High findings: none identified. Critical findings: none identified.** One
lower or unscored dependency advisory was found in aggregate:
`RUSTSEC-2026-0190` affects locked `anyhow` 1.0.94 and is fixed in 1.0.103. The
response supplies no CVSS or max severity. Its affected `Error::downcast_mut`
API has no reference in `pkgs/crane-utils/src`, while the utility does use
`Error::context`; reachability was not proven. This is not evidence that the
advisory can be exploited in the selected nu-lint path. No other lower-priority
source concern was expanded into an individual finding.

## Limits and next step

This is a source and lockfile review, not a successful build, exploit test,
CodeQL run, or complete dependency scan of every example/test lockfile. The
dedicated crane-utils lock is the supported dependency set for crane's own
packaged executable; no Cargo.lock covers crane's Nix evaluation code. No
NixOS/Home Manager activation or repository/upstream code execution occurred. If
the audit owner needs exact consumer reachability, inspect nu-lint's selected
derivation and its Nix build sandbox separately, preserving this report's scope.

Sandbox boundary: the worker operated inside the user-provided trusted outer
sandbox. The worker did not create or verify a separate gateway-only network
namespace; network was available for Nix prefetch and OSV lookup. No credentials
were read or copied. No external messages were sent.
