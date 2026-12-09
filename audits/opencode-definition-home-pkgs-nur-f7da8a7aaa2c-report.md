# Security audit: definition/home/pkgs/nur.nix

- **Entity**: `definition/home/pkgs/nur.nix` (priority 2; local derivation)
- **Identity**:
  `f7da8a7aaa2c15161d6c6fa3e8c4f40afb440e0dce9b8a172b15819187548545`
- **Host NixOS release line**: `nixos-26.11`
- **Selected package**: `package/nur`, Nur `0.30.2+0.115.1`
- **Supplying package set**: stable `nixpkgs` (`nixos-26.11`, locked rev
  `8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`), local recipe via
  `final.callPackage`; no external flake supplies this entity.
- **Installed artifact**:
  `/nix/store/9r0b17fna55jnmw7vkb4pqi6d1ai40cv-nur-0.30.2+0.115.1`
- **Primary agent / model**: OpenCode / `opencode/subq-savant-1.4-free`
- **Date**: 2026-12-07
- **Status**: completed

## Scope

The audit covers the local binary-release recipe `home/pkgs/nur.nix`, its
overlay entry in `flake.nix`, its Home Manager selection in
`home/modules/cli-utilities.nix`, the pinned upstream release archive, and the
Nur 0.30.2+0.115.1 binary in the Nix store. Upstream source is the snapshot at
tag `v0.30.2+0.115.1`, commit `fbef8cee30422e23c4644d427da8b62090f4ae8b`.

## Evidence

### Identity and selection

- `home/pkgs/nur.nix` sha256:
  `d54727e620816797036ce3068080b0aa5d53cf18689bba0e976b906b9f722c26` (matches
  `identityKey.recipeSha256`).
- `home/modules/cli-utilities.nix` sha256:
  `ae5852de8a7cb9b4f7f5f3faa95ce7b86ac7ccd05f0523391ed998e62a572904` (matches
  `identityKey.selectionSha256`); it installs `pkgs.local.nur` at line 34.
- `flake.nix` sha256:
  `8936662bd7405e661ac1968193bef0f1c9b7a36821dec9076386620028cbb0b9` (matches
  `identityKey.flakeSha256`); the overlay defines
  `nur = final.callPackage ./home/pkgs/nur.nix { };` at line 62 and exposes it
  in the development shell at line 144.
- Installed artifact NAR hash:
  `sha256-3ySlHa/x4OK20owbr8V+w+3MI3hd4Ul+T5nlvt+lOJo=` (matches
  `identityKey.artifactNarHash`).
- The recipe is not wrapped in `lib/no-network.nix`. That is appropriate: Nur is
  a general task runner, and this repository's own `nurfile` performs GitHub API
  requests (for example lines 486, 686 and 720). A no-network wrapper would
  break intended use, and the package runs with the invoking user's ordinary
  privileges either way.

### Release provenance and archive

- URL:
  `https://github.com/nur-taskrunner/nur/releases/download/v0.30.2%2B0.115.1/nur-0.30.2%2B0.115.1-x86_64-unknown-linux-gnu.tar.gz`
- Downloaded archive: 20,101,602 bytes, sha256
  `cf7b46c9da40be0e6e8a77e66581ff7ebeae07e9e89366a354aefb0bfb600d5e`, which
  equals the pinned `sha256-z3tGydpAvg5uinfmZYH/fr6uB+nok2ajVK77C/tgDV4=` and
  the expected hash recorded in the local fetchurl derivation.
- Archive contents (inspected before extraction): exactly four entries - a
  top-level directory, `nur`, `README.md`, `LICENSE`. No absolute paths, no
  `../` traversal, no setuid/setgid entries, no install scripts or hooks.
- The archived `README.md` and `LICENSE` are byte-identical to the source tree
  at the tag.
- The source snapshot is exactly the audited revision: `git rev-parse HEAD` is
  `fbef8cee...`, tag `v0.30.2+0.115.1` points at it, and the tree is clean.
- Release CI (`.github/workflows/release.yml`, `release-build.nu`) builds with
  `cross`/`cargo` on GitHub runners and packages the binary with README and
  LICENSE. No post-download install hook exists in the archive.

### Artifact, autoPatchelf and linkage

- The archived binary has interpreter `/lib64/ld-linux-x86-64.so.2` and no
  RPATH. The store artifact has the Nix glibc interpreter and a RUNPATH to
  `gcc-16.2.0-libgcc`; this is the expected `autoPatchelfHook` change.
- Both binaries share ELF Build ID `bd4395b25d9a63ae97a312dff1c37659423dbdd7`,
  and their `.text` sections are byte-identical (sha256
  `2a3e21cd3cc7cd408618ad97652c3d6baf6d462e3b942e2b3765cfe91c630a35`). The store
  copy is larger only because patchelf rewrote/moved ELF tables to add the
  RUNPATH.
- NEEDED libraries are only `libgcc_s`, `librt`, `libpthread`, `libm`, `libdl`,
  `libc` and the loader - no unexpected third-party runtime library.
- Hardening: PIE, non-executable stack, full RELRO with `BIND_NOW`, stack
  protector. The store file is mode 0555, with no setuid/setgid bit and no
  capabilities.
- The install phase is `install -Dm755 nur $out/bin/nur`; there are no patches,
  wrappers, post-install scripts or generated files.

### Source-to-binary consistency

- The binary embeds `nur version 0.30.2+0.115.1`, matching `Cargo.toml` and the
  tag.
- 231 crate name/version identities extracted from the binary's embedded paths
  were checked against the source `Cargo.lock`; all 231 are present at exactly
  the same version. The embedded Nushell crates are 0.115.1, matching the
  source's `nu-*` dependency set.
- The binary contains no build-host paths, no embedded private keys, tokens or
  other credentials, and its URL strings are Nushell documentation/examples
  (`nushell.sh`, `example.com`, `w3.org`, `msgpack.org`, and similar).

### Runtime behavior (Nur/Nushell)

- Nur is a Nushell-based task runner. It locates the nearest `nurfile`/
  `nurfile.nu` (and `.local` variant) walking up from the working directory,
  sources it, and additionally sources `.nur/env.nu`, `.nur/config.nu`,
  `.nur/autoload/*.nu`, `.nur/scripts` modules and an automatically loaded
  project `.env`.
- Task names are filtered by `is_safe_taskname` and remaining arguments are
  escaped with `escape_for_script_arg` before being turned into a Nushell call.
- Executing a task runs user-authored Nushell code with the user's own
  privileges, including external subprocesses. This is the documented purpose of
  a task runner (as with `make` or `just`), not an escalation; there is no
  setuid, daemon, service, socket or persistence mechanism.
- There is no self-updater or install behavior in Nur. The only updater-related
  code in the binary is Nushell's explicit `version check` command
  (`update-informer`, GitHub API), which runs only when a user invokes it.
  Network commands (`http ...`) are part of the bundled Nushell and are only
  used when a task invokes them.
- The task runner intentionally reads project-local configuration; running it in
  an untrusted project is equivalent to running that project's code. That is an
  inherent trust decision, not a privilege boundary bypass.

### Dependency scan

OSV-Scanner 2.7.1 was run against the source `Cargo.lock` (722 crates.io
packages; live OSV database, 2026-12-07T21:28:43Z-21:28:46Z, exit status 1). It
reported 46 advisory matches across 19 crates; non-critical findings were
skipped per protocol. The only advisory rated CRITICAL upstream
(`GHSA-m665-v7pm-7grj` / `RUSTSEC-2026-0548` for `zip` 8.6.0) targets
`ZipStreamReader::extract`; that module is not compiled into the artifact (no
`ZipStreamReader`, `read/stream`, `ZipWriter`, `write.rs` or `shallow_copy_file`
symbols or strings; only zip read/ZipArchive, zipcrypto, datetime and types
modules are linked), so it is not reachable in Nur. Full tool, command, timing
and evidence detail is in `scanner.txt`.

## Critical findings

None identified. The recipe pins and verifies the release archive, the store
artifact is the verified binary with only RPATH/interpreter patching, and no
malicious or privilege-escalating behavior was found in the packaged task
runner.

## Limitations

- This is a prebuilt binary release: no build from source was reproduced, so
  provenance rests on the upstream tag snapshot, the pinned archive hash and the
  binary/source consistency checks above, not on a bit-for-bit rebuild.
- Analysis was static. The release binary and upstream code were not executed,
  per the audit instruction; behavior conclusions come from source review and
  binary inspection (symbols, strings, ELF metadata).
- OSV-Scanner covers `Cargo.lock`, not the binary image or vendored C code, and
  the lock includes optional/dev/target-specific crates that are not linked into
  the x86_64-linux artifact. Advisory reachability was assessed statically, not
  dynamically.
- Nushell's embedded standard library and scripts are compiled into the binary
  and were not separately scanned.

## Next step

No action required for this identity. Re-audit if the recipe, release archive,
artifact, upstream tag, host release line, or security-relevant configuration
changes. Upstream Nushell/zip updates would clear the non-critical dependency
advisories whenever the project next moves its pinned toolchain.
