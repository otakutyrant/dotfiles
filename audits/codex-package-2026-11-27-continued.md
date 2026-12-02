# Audit worker report: package/codex 0.163.0

**Executed:** 2026-11-26 UTC (the filename uses the requested 2026-11-27 label).
**Result:** Partial. **Scope:** Base upstream CLI, host `nixos-26.05`,
nixpkgs-unstable lock `02c087f3fe673c9e317f206a627cb6b910336dbe`. The Home
Manager wrapper is a separate entity. No source, configuration, or activation
change was made.

## Identity and controls

The user identified this dedicated dotfiles checkout as trusted. Its
`AGENTS.md`, `.envrc`, `flake.nix`, `flake.lock`, and other control files were
inspected as data; no malicious content was identified. Upstream `openai/codex`
is untrusted under repository policy. Its archived `AGENTS.md` files, Cargo
configuration and manifests, and package manifests were read as data before safe
extraction; no malicious control content was identified. No upstream program,
build, test, or script ran.

The installed output `/nix/store/03h8zqzsxqrvlr143r5h2vzzx8mhqp95-codex-0.163.0`
has NAR `sha256-wAxtoAMxGq7uUcwTJdQZlbcOCecdeYO0Zj1+zgOey70=`. The locked
nixpkgs source NAR is `sha256-IoNisKcGbUjdd45qCqywGMCYmZ5EnkxezvLII0FWwNA=`. Its
Codex recipe pins upstream commit `83086188ae0614bd882818ff1aa23f3194962012`,
source NAR `sha256-Fa9dfiGJy+uqSF4A0EM6AQQhhjQdu+jfhKzqXid9PNA=`, and Cargo
vendor hash `sha256-TG1fDHQCRDDbk+G0NS/9NTouJupq0Zisi4LIJY4SgYw=`. The freshly
fetched source matches that NAR. Its `codex-rs/Cargo.lock` SHA-256 is
`17cdd862471774ba7aef836aaf0a0a3ed76bd23e503b1fc7278c89d1f2719d03`, matching the
[prior partial report](codex-package-2026-11-17.md). Installed metadata declares
version 0.163.0 and `x86_64-unknown-linux-gnu`.

## C-01: critical `zip` advisory; Codex exploitability unconfirmed

Fresh Trivy results identify `CVE-2026-115905` / `GHSA-m665-v7pm-7grj` for
locked `zip` 2.4.2. The
[upstream advisory](https://github.com/zip-rs/zip2/security/advisories/GHSA-m665-v7pm-7grj)
rates the dependency issue critical. Exploitation requires an
attacker-controlled dual-header ZIP to pass a central-directory security
decision, then be extracted from local headers into a sensitive writable
destination.

Compiled target relevance is supported by `cli/Cargo.toml:45`
(`codex-core-plugins`), `core-plugins/Cargo.toml:59` (`zip`), and the reviewed
extraction error strings present in installed `bin/codex`. The only production
`zip` import found in exact source is `core-plugins/src/startup_sync.rs:19`,
which uses `ZipArchive`. The two download paths call `extract_zipball_to_dir` at
lines 333 and 357. That function (`:1033-1109`) uses `by_index`, checks
`enclosed_name()`, removes the archive root component, and writes under a new
staging directory with the central-directory-derived name. A source-wide Rust
search found no `ZipStreamReader`, `read_zipfile_from_stream`, or equivalent
local-header extraction call. The reviewed workflow does not reparse the ZIP
through a second extractor. This is a critical **advisory lead**, not a
demonstrated critical Codex exploit. A patched `zip` or reviewed backport would
remove the dependency exposure; any future two-reader workflow needs a
conflicting-header regression check.

## High scanner records

These are individual dependency leads from the
[full scanner JSON](codex-package-2026-11-27-continued-trivy.json), not
confirmed Codex vulnerabilities. Each requires the indicated input and affected
API to be reachable in a shipped target; lockfile presence alone does not prove
that.

| ID                  | Package                 | Exploit prerequisite indicated by scanner                                                                                  |
| ------------------- | ----------------------- | -------------------------------------------------------------------------------------------------------------------------- |
| CVE-2026-18140      | aws-smithy-json 0.61.9  | Deeply nested JSON handled by generated Smithy server deserialization; stack exhaustion.                                   |
| CVE-2026-40034      | gix 0.81.0              | Crafted `.gitmodules` update setting and partially initialized submodule passed to `Submodule::update`; command execution. |
| GHSA-fr8x-3vfx-f45h | gix 0.81.0              | Crafted submodule name reused as a filesystem path outside `.git/modules`.                                                 |
| GHSA-p3hw-mv63-rf9w | gix 0.81.0              | Crafted submodule name plus `Submodule::open` trust inheritance; external Git configuration or credentials read.           |
| GHSA-pg4w-g64p-qwhj | gix 0.81.0              | Symlinked `.gitmodules` in a processed worktree; outside file parsed.                                                      |
| CVE-2026-44471      | gix-fs 0.19.2           | Malicious tree checked out into writable directory; symlink planted outside intended location.                             |
| GHSA-x494-mj8g-cj27 | gix-pack 0.68.0         | Crafted pack data during clone/fetch; panic or excessive allocation.                                                       |
| GHSA-p3hw-mv63-rf9w | gix-validate 0.11.0     | Same crafted submodule-name and trust-inheritance chain as gix record.                                                     |
| GHSA-3v94-mw7p-v465 | hickory-proto 0.25.2    | Cross-zone SOA in DNSSEC NSEC3 proof processed by affected validator; unbounded loop.                                      |
| GHSA-5j98-2g5x-46v6 | hickory-resolver 0.25.2 | DNSSEC enabled, bogus answer consumed through `lookup`/`lookup_ip`; validation failure obscured.                           |
| CVE-2026-41676      | openssl 0.10.75         | Short output buffer to affected key-derivation API; memory corruption.                                                     |
| CVE-2026-41678      | openssl 0.10.75         | Undersized buffer to `aes::unwrap_key`; buffer safety failure.                                                             |
| CVE-2026-41681      | openssl 0.10.75         | Short buffer to `MdCtxRef::digest_final`; memory corruption.                                                               |
| CVE-2026-41898      | openssl 0.10.75         | Affected PSK/cookie callback returns a length beyond its buffer; memory corruption.                                        |
| CVE-2026-42327      | openssl 0.10.75         | Non-UTF-8 OCSP responder URL in certificate processed by affected API; invalid Rust string.                                |
| CVE-2026-115909     | zip 2.4.2               | `ZipArchive::extract` on crafted symlink entry with excessive ZIP64 size; abort. Reviewed Codex extractor uses `by_index`. |

The other 18 medium/low findings were skipped in aggregate. The duplicated
`GHSA-p3hw-mv63-rf9w` records concern two crates in one advisory.

## Packaging and limits

The Nix recipe builds Rust `codex-cli`, `codex-code-mode-host`, and on this
target `codex-voice-host`, rather than installing an upstream release
executable. Patches concern Nix store helper roots, voice runtime roots, and
daemon auto-start. `postInstall` installs metadata, helper links, voice
resources, and completions at build time; maintainer update scripts are not
installed session hooks. No setuid/setgid file was found in the installed
output. Normal CLI authorization, credential, network, IPC, and update behavior
are within the [prior report](codex-package-2026-11-17.md) and were not
revalidated here.

Coverage remains **partial**. The new Trivy scan covers the exact Cargo.lock and
recognizes 1,474 package records, including crates beyond shipped targets.
Direct dependencies and binary strings support ZIP path relevance without
proving machine-code behavior. The scan does not inventory native V8/system
libraries or establish runtime reachability of the high leads. No exploit test
or binary reverse engineering was performed. The dedicated source/scanner
workspace is retained. Next review: map high-lead API call paths to shipped
targets and assess native dependencies. No critical Codex exploit was
demonstrated in this scope.
