# Security audit — `definition/home/pkgs/imageflow.nix` (Imageflow 2.3.1-rc01)

- Agent: Kimi Code CLI (primary). Exact model ID is not exposed by the runtime.
- Date: 2026-12-08 (UTC).
- Status: **completed** — no critical finding within the recorded scope.

## Identity

- Entity: `definition/home/pkgs/imageflow.nix`, priority 2, identity
  `1781f1ac09c680c8f4cbc29ab6b2b9134ae2932ebbfa4077843efd1b7a859b85`, host
  release `nixos-26.11` (stable nixpkgs locked rev
  `8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`; recipe uses stable
  `final.callPackage`).
- Recipe digest verified: `sha256sum home/pkgs/imageflow.nix` =
  `68dfef650f561bde0e13f52f364b91746b448620785c23265f6177d681e196a8` — matches
  assignment.
- Selected artifact:
  `/nix/store/mv368f3qs99r2nl60yg2clc1s31mffl7-imageflow-2.3.1-rc01`.
- NAR hash verified:
  `nix store dump-path | nix-hash --flat --type sha256 --base64` =
  `sha256-GZVl1EoEh6JjJ0IwdAyNVe5S2M2hHa5t0pldJpwKJPo=` — matches assignment.
- Upstream artifact verified: fresh download of
  `imageflow-v2.3.1-rc01-0635e386-linux-x64.tar.gz` hashes to
  `sha256-iCkQxslgLkI2Xc8cLEEstdDO1HA7+GEhfl7yQqYVu7M=` — matches the recipe's
  fixed-output hash, so the store artifact derives from exactly this upstream
  bundle.

## Evidence

Provenance and source-to-release differences:

- The tarball suffix commit `0635e386` equals the annotated tag `v2.3.1-rc01`
  commit `0635e3863f950fa58c227eaec1d4b957e0f42fdc` (clone of the upstream repo
  as data; no upstream AGENTS.md exists). The binary's embedded compilation info
  (`imageflow_tool diagnose --show-compilation-info`) confirms: GitHub Actions
  run 23787542874, `CI_TAG=v2.3.1-rc01`, `GIT_COMMIT=0635e386…`, target
  `x86_64-unknown-linux-gnu`, cargo/rustc 1.94.1. The artifact is a standard
  `cargo build --all` release built on GitHub-hosted runners per
  `.github/workflows/ci.yml`; `ci/pack_artifacts.sh` assembles the tarball.
- Store vs upstream binaries differ only by autoPatchelfHook: interpreter
  rewritten to the Nix glibc loader, RUNPATH added to `gcc-15.3.0-libgcc/lib`.
  `.text`, `.rodata`, and `.data` section hashes are byte-identical between
  upstream and store for both `imageflow_tool` and `libimageflow.so`. The only
  other difference: the store `libimageflow.so.dwp` (split-DWARF debug package)
  was truncated to a 208-byte stub by patchelf — debug info only, no runtime
  effect. Upstream `install.sh`/`uninstall.sh` scripts from the bundle are not
  installed by the recipe (recipe installs only `imageflow_tool` and
  `libimageflow.so*`).
- No setuid/setgid bits; store contents are read-only.

Control files (upstream repo inspected as data only):

- Workflows, `Cross.toml`, `.cargo/config`, packaging scripts show a
  conventional CI; the only `curl | sh` is `ci/cloud/mods/agent.sh` installing
  DigitalOcean's monitoring agent for the project's own cloud CI — not part of
  the release artifact build path. No malicious control files; no build hooks
  run on the host (Nix fetches a fixed-output tarball; nothing executes upstream
  code during evaluation or install).

Runtime shared libraries and behavior:

- Both binaries need only glibc + `libgcc_s` (all codecs and TLS libs are
  statically linked); the recipe's other buildInputs (openssl, libpng, libjpeg,
  libwebp, lcms2, libtiff, libavif, curl) are unused at runtime — NEEDED entries
  do not reference them.
- Empirical tests in the sandbox: `--version` and `diagnose` run clean; a
  daemon-equivalent probe + upscale job (`v1/build`, lodepng preset) correctly
  upscaled a 1×1 PNG to 800×800; URL input `--in https://…` panics with
  `URLs are not permitted` (cmd_build.rs:126).
- strace (`-f -e trace=%network,execve`) of a normal `v1/build` run: **0 socket
  syscalls, no subprocess exec** — no network egress in the exercised flow.
  Source agrees: remote fetch exists only behind the disabled `ureq` feature /
  opt-in `self-test` subcommand (hardcoded imazen S3 test images), and
  `imageflow_helpers/src/unused/` (reqwest pollster) is dead code.

Execution context:

- `home/modules/cli-utilities.nix:46` installs `pkgs.local.imageflow` on PATH
  (not wrapped with `lib/no-network.nix`; justified post-hoc by the egress
  evidence above — a no-network wrapper would be a cheap defense-in-depth
  improvement, noted as non-critical context, not a finding).
- `home/options/services/image-resize-daemon.nix` runs a user systemd service
  that polls `$HOME` top level and invokes `imageflow_tool v1/build` on
  JPEG/PNG/WebP files, replacing them via temp-file + `mv --force`. The tool
  runs unsandboxed as the user with full home read/write — the daemon's blast
  radius is the user's own files, matching its purpose. The recipe's
  `sourceRoot = "."` and `find`-based install are deterministic and add nothing
  executable beyond the two upstream binaries.

Scanner: see `scanner.txt`. osv-scanner 2.7.0 against the artifact's exact
`Cargo.lock` (374 crates) found 46 advisory entries across 17 packages; every
severe advisory was assessed for reachability in this entity's configuration and
none is reachable or critical (details and aggregate-only statement in
`scanner.txt`). The stripped ELF artifact itself is not scannable by osv-scanner
(exit 128, no package sources) and is recorded as unsupported input.

## Critical findings

None. No malicious code or behavior, no critical vulnerability, and no critical
least-privilege violation was identified within the recorded scope. The most
sensitive inherited advisories (zlib gz heap overflow CVE-2026-85091; zip
extraction class; rustls/ webpki TLS class) are unreachable in this entity's
identity: the tool performs local image decode/encode only, refuses URL inputs,
and opens no sockets.

## Limitations

- Upstream publishes no SLSA/provenance attestation for the tarball; provenance
  rests on the embedded CI metadata, tag-commit match, and byte-identical code
  sections — trust in the GitHub Actions build environment is assumed, as with
  most binary releases.
- Dependency-vulnerability coverage is via the exact build-source `Cargo.lock`,
  not the stripped binaries (unsupported input for osv-scanner, recorded
  honestly).
- Scope covers the declared recipe, selected artifact, and the two named
  execution contexts; other `imageflow_tool` subcommands (e.g. `self-test`,
  which downloads from a hardcoded S3 URL) were reviewed in source but not
  exercised.

## Next step

None required for this identity. Re-audit on any change to the recipe, artifact
version/hash, the daemon module, or `cli-utilities.nix` selection. Optional,
non-blocking hardening: wrap `pkgs.local.imageflow` with `lib/no-network.nix` to
enforce the observed no-egress behavior.

Non-critical findings were skipped per policy; `scanner.txt` records only their
aggregate.
