# Security audit: `definition/home/pkgs/tree.nix`

- Entity: `definition/home/pkgs/tree.nix`
- Identity: `272a828e34f77d58399282d923464a5125f9cc2484fb3aa8cce4c4cec7bd784d`
- Release: `nixos-26.11`
- Agent/model: OpenCode, `opencode/deepseek-v4.1-flash-free` (reported model ID
  exactly as configured and served for this session)
- Date: 2026-12-09
- Status: **completed** (no critical finding within the recorded scope; an
  applicable external scanner ran successfully)

## Declaration and selection

The local recipe `home/pkgs/tree.nix` builds `rustPlatform.buildRustPackage`
`tree` version `1.3.0-unstable-2026-03-14` from `otakutyrant/tree` revision
`0707bdfb050471a198886751e6c540556ac66c0e` (`fetchFromGitHub` hash
`sha256-MiHZJeiAZnr7ybk7fvMzOHF6IVHnX4jkH+ru/ENoXws=`, `cargoHash`
`sha256-p20ej7ohJSv28+FDrRPhdLQFCuovKOC2+XHEdHbWSt4=`).

Selection is in `home/modules/cli-utilities.nix`:
`(noNetwork pkgs.local.tree) # Treer, optimized for document comments`. That
wrapper is `lib/no-network.nix`, a `symlinkJoin` that replaces every top-level
`bin/*` executable with a `makeWrapper` script invoking
`bwrap --unshare-net --bind / / --proc /proc --dev-bind /dev /dev -- <pkg>/bin/<name>`.

## Verified identity inputs

| Input                                                | Recorded                                              | Verified                                                                                                                                                                                       |
| ---------------------------------------------------- | ----------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Recipe SHA-256 (`home/pkgs/tree.nix`)                | `77f47c11…c9868ffc9`                                  | yes, `sha256sum` of the snapshot matches exactly                                                                                                                                               |
| Selection SHA-256 (`home/modules/cli-utilities.nix`) | `d6c90036…376a2e1bd9c`                                | yes, `sha256sum` matches                                                                                                                                                                       |
| Source NAR hash                                      | `sha256-MiHZJei…/ENoXws=`                             | yes, both the `codeload` tarball of rev `0707bdf` and Nix's realized `source` FOD (`/nix/store/7invldrfjb1xn2lblf9hz6zsrkk824is-source`) hash to this value                                    |
| `cargoHash`                                          | `sha256-p20ej7oh…WSt4=`                               | yes, rebuilt vendor-staging FOD `/nix/store/4cnnwafznm62lvy9dk0a2pdgs13r8mqd-tree-1.3.0-unstable-2026-03-14-vendor-staging` has exactly this NAR hash; Nix validated it from crates.io content |
| Artifact NAR hash                                    | `sha256-tv2EXBaG6QS0EyUGUrh4mER5RaVOWMd6HkTlXjKahd4=` | yes, `nix hash path /nix/store/5sv7ijm…-tree-1.3.0-unstable-2026-03-14` matches                                                                                                                |
| Wrapped artifact NAR hash                            | `sha256-m7CT5KEezyHkPNBTGlFSvI0JLyd21JibHQRw07vIj88=` | yes, `nix hash path /nix/store/4n56dpx…-tree-without-network` matches                                                                                                                          |

The derivation
(`/nix/store/qcw16xpsq5dv8hmqrr02j6k81fkcrnpv-tree-1.3.0-unstable-2026-03-14.drv`)
records the same `src`/`cargoHash`, `doCheck=1`, and no patches; the vendor FOD
and source FOD were re-realized in-sandbox to prove those hashes rather than
trusting the store path names. The installed artifact contains only `bin/tree`;
the wrapped artifact contains only the generated bwrap launcher script.

## Source review (upstream rev `0707bdf`, audited independently as data)

- Binary entry point (`src/main.rs`) only calls `run_cli` and exits 0 on broken
  pipe, 1 with `eprintln!` on other errors.
- CLI parsing (`cli.rs`) uses `clap` derive; all arguments are local listing
  options (path, level, patterns, output file, `--fromfile`, `--icons`, `--doc`,
  `--gitignore`, …). No subcommands, no shell invocation, no
  environment-variable-driven command execution. The `LS_COLORS` mention in help
  text is not implemented; colors are fixed.
- Traversal (`traversal.rs`) uses `fs::read_dir`, `DirEntry::metadata` (does not
  follow links), recursion into directories only when `file_type().is_dir()`, so
  symlinked directories are listed but not descended. Depth is limited by
  `-L`/`--filelimit`. Output goes to stdout, or to `-o <file>` opened with
  `write(true).create(true).truncate(true)` — i.e. the user's own chosen path is
  followed/truncated. Nothing else is written, renamed, chmodded, or deleted.
- `--doc` reads whole candidate source files (`fs::read_to_string`) to extract
  leading doc comments; `--gitignore` reads `.gitignore`/`.ignore`; `--fromfile`
  reads a file or stdin. All are reads, bounded by what the invoking user can
  already read.
- `icons.rs` parses an embedded constant JSON theme with `serde_json`; the
  public `IconManager::from_file` is not wired to any CLI path, so no untrusted
  JSON is parsed by the installed binary.
- No `build.rs`, no `include_bytes!`/`include_str!` of external data, no
  `std::process`, no `unsafe`, no network APIs in `src/`. Grep for
  `Command|process::|std::net|Tcp|Udp|socket|http|reqwest|curl|wget|/bin/sh|env::`
  found no execution or egress code (only the `bash` icon key and the clap help
  text).
- `scripts/pre-push` runs clippy/fmt/tests; `scripts/install-to-usr-bin.nu` uses
  `sudo install` to `/usr/bin/tree` but is an upstream developer convenience not
  referenced by the Nix recipe and never executed by the build. CI workflows
  only build/test/release with repository tokens.
- Upstream `docs/privacy.md` states no telemetry or remote transmission,
  consistent with the code.

## Runtime artifact checks

- `bin/tree` is a dynamically linked x86-64 PIE against glibc/gcc-lib only, no
  setuid bit, no file capabilities, not stripped.
- `--version` prints `rust_tree 1.3.0`; `--help` prints the expected option
  surface.
- Compiled-in crate paths in the binary show only `ansi_term-0.12.1`,
  `anstream-0.6.19`, `anstyle-1.0.11`, `clap_builder-4.5.39`, `clap_lex-0.7.4`,
  `glob-0.3.2`, `serde_core-1.0.228`, `serde_json-1.0.143`, `strsim-0.11.1`
  (plus std); the
  `/build/tree-1.3.0-unstable-2026-03-14-vendor/source-registry-0/…` strings
  confirm the binary was built from the verified vendor tree. `rustix` (a
  dev-only `tempfile` dependency) is not present in the binary.
- `strace -f` of the wrapped binary listing a directory showed no `connect`, no
  UDP/TCP sockets from the application process; the only sockets were
  `AF_UNIX`/`AF_NETLINK` created by `bwrap` itself while setting up the
  user/network namespace.
- Sandbox boundary test: the exact wrapper bwrap argument vector with a bash
  `/dev/tcp` connect attempt fails with "Network is unreachable", confirming
  `--unshare-net` blocks direct egress. `--bind / /` deliberately keeps the
  whole filesystem available for a listing tool, so filesystem confinement is by
  design absent. Host Unix sockets and inherited file descriptors remain
  reachable, as documented in `lib/no-network.nix`.

## Findings

No critical finding (no malicious behavior, no critical vulnerability, no
critical least-privilege violation) was identified within the recorded scope.

Non-critical findings were skipped and are not expanded here, per the audit
instruction. The scanner reported only informational/unmaintained and
unreachable-in-CLI advisories; observations such as the Nix version date
(`2026-03-14`) differing from the selected commit date (`2026-06-12`) and the
absence of `--die-with-parent` in the wrapper were treated as non-critical and
skipped.

## Scanner coverage

See `scanner.txt`. OSV-Scanner 2.7.1 scanned the commit's `Cargo.lock` (90
crates, crates.io, runtime and dev) and returned exit status 1 for 6 advisories
across 4 packages: 0 Critical, 0 High, 0 Medium, 0 Low, 6 Unknown severity. Of
these, `rustix` is dev-only, the two `serde_json` parsing advisories concern
`Value`/`RawValue` on untrusted input (the CLI only parses an embedded constant
into a typed struct), and `ansi_term`/`pin-utils` are unmaintained notices. None
reaches the installed binary in a security-relevant way.

## Limitations

- Upstream commit history and release provenance were reviewed only through the
  fetched repository and tarball; no signed-release or transparency-log check
  exists for this fork.
- Vendored crate contents were verified by crates.io checksums via Nix's
  fixed-output build, not line-by-line audited; third-party `build.rs` behavior
  is bounded by the Nix build sandbox.
- The binary was not rebuilt under `--rebuild` for bit-for-bit reproducibility
  comparison; identity rests on the verified source/vendor FODs and the
  artifact's build-path strings.
- Dynamic testing covered listing, `--version`/`--help`, and network isolation;
  no fuzzing of `--fromfile` parsers or `--doc` extractors was performed.
- The recorded `cargoHash` semantics were verified through the current nixpkgs
  staging-FOD mechanism; a future nixpkgs change to that mechanism could change
  how the same value is interpreted.

## Next step

The monitor should integrate this completed result into the inventory/ledger for
identity `272a828e…c7bd784d`. No critical follow-up is required; optional
non-critical maintenance (dependency refresh of `ansi_term`/`serde_json`,
wrapper `--die-with-parent`) is out of scope for this audit.
