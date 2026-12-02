# Audit worker report: `home/pkgs/wl-clipboard-rs.nix`

**Status:** Completed for the requested package-definition scope on 2026-11-20
UTC. No high or critical finding was substantiated. The scanner reported two
lower-severity or unproven-reachability advisories, aggregated below. This is
not a runtime or installed-closure audit.

## Identity and scope

- Trusted local dotfiles checkout: commit
  `df1ae4c353cdab6ae10f5b0c66e85b161a9de151`; clean before evidence files were
  written. Local owner is `otakutyrant` through the explicitly trusted
  `~/Projects/dotfiles` origin. Only `home/pkgs/wl-clipboard-rs.nix` was
  audited; other inventory entities were excluded.
- Definition SHA256:
  `3d053a398351c79613f33bf606a3757b307533ed10090aecab1eef069ae86bf3`, matching
  the requested identity. Version `0.9.4`.
- Untrusted upstream: `YaLTeR/wl-clipboard-rs`, annotated tag `v0.9.4`
  (`abfd9728d5a88fef57be64aa8de8f9213427e29b`) points to commit
  `f74da839b368e6a7c6d2f63acfe48d3d42474001`. GitHub reports the tag as
  unsigned; the fixed content hash, rather than a tag signature, establishes the
  retrieved bytes.
- Dedicated source checkout:
  `/home/otakutyrant/tmp/wl-clipboard-rs-audit-v0.9.4`. It was inspected as
  data. No upstream build, binary, test, or hook was executed. No upstream
  `AGENTS.md` was present in the tagged tree. Root and tools `Cargo.toml` were
  read before implementation inspection; neither contained malicious
  instructions or lifecycle commands. The tools `build.rs` generates local man
  pages and shell completions under `target/` during a build.
- Output artifacts:
  [scanner evidence](wl-clipboard-rs-definition-2026-11-21-scanner.txt),
  [raw scanner JSON](wl-clipboard-rs-definition-2026-11-21-osv.json). Source
  code and package definition were not changed.

## Provenance, packaging, and release comparison

The definition passes `fetchFromGitHub` owner `YaLTeR`, repository
`wl-clipboard-rs`, and `rev = "v${version}"`, then replaces the nixpkgs
`wl-clipboard-rs` package's `version`, `src`, and `cargoDeps`. The source hash
is `sha256-7eJ4V0Wr71bdH5+Smc2KAaK06i2/YpJtlis+vqwUY5w=`; `nix hash path` of the
downloaded GitHub tag archive's extracted tree produced the same hash. The
replacement `rustPlatform.fetchCargoVendor` hash is
`sha256-NYVtztI5lYlRDNg2eNQyoEn7q43Yybdn2oq+srnVbeY=`. Its fixed-output
realization was not repeated here, so vendor-content identity beyond that
declaration was not independently verified.

The pinned nixpkgs revision `cd4ea8d57de16f4810bc5f14207bac45fbf19f67` packages
v0.9.3 by default. Its `buildRustPackage` expression builds both workspace
packages, runs tests with five copy tests skipped, and installs generated man
pages and completions. The local override retains those hooks and changes the
source and vendored dependencies together; it adds no shell hook, patch,
wrapper, network request, or elevated permission. The upstream tools' build
script reads CLI definitions and writes only generated documentation/completions
to its `target` tree. Nix's normal cargo build still compiles dependency build
scripts; their internals and actual built closure were outside this
definition-only review.

The crates.io `wl-clipboard-rs` 0.9.4 library archive SHA256 was
`4d7888ccd4896447b2d14d3a9350a85df2aeb6f181e2e7a31349d104ac46cac1`, matching the
published checksum. `diff -qr` found its `src/` tree identical to the tagged
GitHub library `src/` tree. The published `wl-clipboard-rs-tools` 0.9.4 archive
SHA256 was `b7e7d6439ea30e865ccbfa25c7b80f1a93f977a33e2b1f39a42645c007ff1599`,
also matching its published checksum; its `src/` tree and `build.rs` were
byte-identical to the tag. GitHub's v0.9.3...v0.9.4 compare lists changes to
copy, paste, watch, CLI, tests, manifests, and lockfile. The v0.9.4 copy event
handler treats a destination's early close (`BrokenPipe`) as normal, consistent
with the override comment's stated purpose.

## Runtime and trust boundaries

The package's intended authority is the user's Wayland clipboard. It connects
through the session's Wayland Unix socket, normally via
`Connection::connect_to_env`; the internal test socket path uses
`XDG_RUNTIME_DIR`. It binds data-control protocol managers exposed by the
compositor. The compositor determines whether this client may read, change,
clear, or watch a selection. Access to the socket inherently exposes clipboard
contents, including sensitive data, to this same-user client; the Nix override
adds no extra access control or sandboxing.

`wl-copy` accepts stdin or text arguments, serves data through
compositor-provided file descriptors, and forks for background serving unless
foreground mode is chosen. `wl-paste` reads selected clipboard contents and
writes them to stdout. Its user-requested `--watch COMMAND` mode runs the
specified command with clipboard data on stdin and inherited process
environment. This is a documented feature and a local caller-controlled
execution boundary, not evidence of remote command injection. No direct TCP/UDP,
HTTP client, persistence hook, privilege escalation, or credential-store read
was found in the reviewed package source. Network capability of a user-supplied
watch command is not constrained by this package. The scanner did not inspect
native libraries or the installed closure.

## Dependency scan and disposition

OSV-Scanner 2.7.0 scanned the actual tagged, nonempty `Cargo.lock`: SHA256
`429b63299fa88624ad1d79bf2bcd5f7e8431d942bc5c6b421d1c4421962f06fc`, 125
packages. The online scan returned exit 1 with two advisory IDs. Exact commands,
UTC retrieval, stderr, and coverage are in
[scanner evidence](wl-clipboard-rs-definition-2026-11-21-scanner.txt); original
JSON is [raw JSON](wl-clipboard-rs-definition-2026-11-21-osv.json).

Non-critical findings were skipped in aggregate. The advisories concern `chrono`
0.4.45 being unmaintained (`RUSTSEC-2026-0543`) and `rustix` 1.1.5's unsound
zero-length buffer behavior in six xattr functions (`RUSTSEC-2026-0486`, fixed
in 1.1.6). `rustix` is a runtime dependency, but a source search found no calls
to those affected xattr APIs in this package; no high-risk reachable path was
established. The advisory records supplied no CVSS severity. No critical finding
was identified.

## Limits and next step

This was a static source and local-definition audit. No build, test, runtime
trace, dynamic exploit check, package closure scan, independent verification of
the cargo vendor fixed-output hash, or assessment of every transitive
dependency's code was performed. The separate inventory entity for the installed
`package/wl-clipboard-rs` and its runtime configuration remains outside scope.
Preserve this report and scanner evidence for ledger reconciliation; a parent
audit coordinator should update the inventory and ledger with this exact
identity and scope. The dedicated upstream checkout and downloads remain under
`~/tmp` for the coordinator to inspect or clean up.
