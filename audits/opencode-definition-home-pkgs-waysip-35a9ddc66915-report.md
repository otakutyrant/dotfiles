# Security audit — `definition/home/pkgs/waysip.nix`

| Field                 | Value                                                                                                                        |
| --------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| Entity                | `definition/home/pkgs/waysip.nix`                                                                                            |
| Identity              | `35a9ddc66915593d4835d48042335e0baa6f2d3e34b8aaded1957e9789686f02`                                                           |
| Host NixOS release    | `nixos-26.11`                                                                                                                |
| Selected package      | `waysip` 0.7.0 (`package/waysip`, priority 2)                                                                                |
| Upstream              | `waycrate/waysip` rev `b234585439de04d762ad93018088629f91bdb665` (2026-08-06, "Merge pull request #129 … rewrite-changelog") |
| Supplying package set | stable `nixpkgs` (`nixos-26.11`, locked rev `8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`) via `lib/no-network.nix`             |
| Primary agent         | OpenCode                                                                                                                     |
| Model (actual ID)     | `opencode/deepseek-v4.1-flash-free`                                                                                          |
| Audit date            | 2026-12-10                                                                                                                   |
| Result                | **completed** — no critical finding within scope; a real applicable scanner ran and reported                                 |

Identity inputs were keyed to the release line, the audited source revision, the
pinned stable package set and the local recipe/selection digests.

## Scope reviewed

1. The local recipe `home/pkgs/waysip.nix` and its fixed-output source hash.
2. The exact upstream tree at rev `b234585…`: `Cargo.toml`, `Cargo.lock`,
   `waysip/src/*.rs`, `libwaysip/src/*.rs` (2,908 lines of Rust read in full).
3. The Rust build as realised by Nix (`buildRustPackage`, `doCheck = 1`, default
   features), its `glib`/`pango`/cairo linkage, and the installed ELF.
4. Wayland protocol use, area/output/box selection logic, and screenshot /
   selection data handling.
5. The selection at `home/modules/gui-clients.nix:87` —
   `(noNetwork pkgs.local.waysip)` — and the `lib/no-network.nix`
   `bwrap --unshare-net` wrapper as installed.
6. The consumer `home/files/libexec/screenshot_delay.nu`, which pipes Sway
   window geometry into `waysip -r` and calls `waysip -d -o`, then hands the
   result to `wayshot -G`.

## Evidence: hash and provenance verification

All identity-relevant digests for this audit were independently recomputed and
match the values in `assignment.json`.

| Input                                    | Expected (identity)                                                | Recomputed                                                                         | Verdict |
| ---------------------------------------- | ------------------------------------------------------------------ | ---------------------------------------------------------------------------------- | ------- |
| Recipe `home/pkgs/waysip.nix`            | `acc67e41db0e082744bb79c11f8f286657b5c70f029417ef461a557b2a79dfbf` | `sha256sum` → same                                                                 | match   |
| Selection `home/modules/gui-clients.nix` | `bec6d9abb48051a76e326def61d80ec8534c43cdef80a0caed759f161b808233` | `sha256sum` → same                                                                 | match   |
| Upstream source tree (NAR)               | `sha256-kd3jovJXmRlz70LPlskS7nVo8TO+5UAVfTPEoPKXzYc=`              | `nix hash path` of `git archive` extract at the rev                                | match   |
| `Cargo.lock` file                        | `62012c786c8ab6c4a3cbfe3572b91005c0d2f337ea36e697bfb9a9ee0aa506b4` | `sha256sum` → same                                                                 | match   |
| Installed artifact NAR                   | `sha256-DqG+xJTO9J7bxsID3/YjgWBOYBRejNLnuo8MPrDw7Yg=`              | `nix hash path /nix/store/m8dm1hqxxpzi81p9m8sppcr70dipd2xa-waysip-0.7.0`           | match   |
| Wrapped selection NAR                    | `sha256-xJAWgrG5B0T1DxGm+vpjAXucAcOFMfEWDd4t1MO2hgI=`              | `nix hash path /nix/store/6mmza9r8hbq0k0wxq8s9v61ps4synxdf-waysip-without-network` | match   |

Provenance was closed end-to-end, not only by hash equality:

- `nix derivation show /nix/store/m33yiajrvm01kk9hmfm8x8zqa4bagmlx-waysip-0.7.0.drv`
  reports `src = /nix/store/sjdx5zsq5fhsblyxnv2c0192ll3a3las-source`,
  `version = 0.7.0`, `doCheck = 1`, empty `cargoBuildFeatures` (default
  features), and no custom `preBuild`/`postBuild`/`postInstall`/`checkPhase`
  steps.
- That store source hashes to `sha256-kd3jovJX…` and `diff -r` against the
  audited `git archive` extract is empty (`IDENTICAL`), so the shipped binary
  was built from exactly the reviewed tree.
- The store source's `Cargo.lock` is the file with SHA-256 `62012c78…`.
- The published crates.io `waysip-0.7.0` and `libwaysip-0.7.0` tarballs have
  `src/` trees identical to the audited revision (`diff -r` → `IDENTICAL_SRC`
  for both); only Cargo's registry `Cargo.toml` normalisation differs. There is
  no source-to-release drift.
- Instantiated artifact contents: only `bin/waysip` (2,730,360-byte ELF, mode
  `r-xr-xr-x`, no setuid/setgid, no file capabilities). Runtime references are
  only `glibc`, `glib`, `pango`, `cairo`, `gcc-16.2.0-lib`.
- The wrapped selection contains only `bin/waysip`, a generated bash script
  whose body is exactly
  `exec …/bin/bwrap --unshare-net --bind / / --proc /proc --dev-bind /dev /dev -- /nix/store/m8dm…-waysip-0.7.0/bin/waysip "$@"`,
  with references limited to `bash`, `bubblewrap` 0.13.1 and the unwrapped
  artifact. This matches `lib/no-network.nix` exactly.

## Evidence: code and artifact behaviour

- **Network egress.** No HTTP/TLS client or raw network code exists in the tree
  or the build: no `reqwest`, `hyper`, `ureq`, `curl`, `tonic`, or `std::net`
  usage in any source file. The dependency set is Wayland/cairo/pango/clap/
  tracing only. `readelf -d` shows a pure GUI client binary; the only `socket`
  and `connect` imports are used by `wayland-backend` for the compositor Unix
  socket. `strings` contains no URLs beyond documentation links embedded by
  clap, and no telemetry endpoints. Invoking the binary from the selection path
  therefore reaches only the local compositor.
- **Credential and screen-data access.** No file read of credentials, keyrings,
  `~/.ssh`, `/etc/shadow`, or environment secrets. The only filesystem touches
  are: `tempfile::tempfile()` (an unlinked anonymous file used as the `wl_shm`
  backing store — never written to disk with a name), the cursor theme loaded
  through `wayland-cursor` `CursorTheme::load` (standard `XCURSOR_*` lookup),
  stdin in `--boxes` mode, and stdout for the geometry string. The program never
  captures screen pixels: the `freeze` feature (the only path that would use
  `libwayshot`/`image`) is not compiled in — confirmed by the absent `freeze`
  strings and the absence of `libwayshot` in the binary — so screen capture
  remains the separate `wayshot` package's job. What waysip renders is a
  translucent layer-shell overlay (`Argb8888` shm buffer, default background
  `#66666680`) plus the selection rectangle and coordinate label.
- **Selection and screenshot data handling.** Geometry flows as text only:
  `swaymsg get_tree` → `visible-window-boxes` → `waysip -r` stdin parse
  (`x,y WxH`, `f64`), or `waysip -d -o` combined click/drag; stdout yields
  `%x,%y %wx%h`. `screenshot_delay.nu` passes that string to `wayshot -G` as one
  Nushell argument, so newline-bearing geometry is not re-parsed as commands.
  `-r` input is bounded by the pipe from the trusted `swaymsg` tree walk, and
  malformed input exits with an error rather than being evaluated. `-f` format
  expansion is a small hand-written `%`/`\` state machine with no eval or shell
  interpolation.
- **Input surface.** Wayland events drive selection state only. The
  `--edit-selection-key` value is an evdev keycode compared to keyboard events
  (`key == 1` is Esc, else `key == confirm_key`); received keys are not logged
  or transmitted. There is a single `unsafe` block in the tree —
  `MmapMut::map_mut` over the just-`set_len`-ed private tempfile in
  `render.rs:350` — which is sound because the mapping is over a file whose
  length was set immediately before and the buffer is owned by that surface.
- **Persistence.** No config writers, autostart entries, systemd units, shell
  profile edits, or state files. The package installs one executable and nothing
  else; the wrapper installs one script. The only durable consumer is the
  user-facing keybinding entry point `screenshot_delay.nu`.
- **Privileges.** A normal unprivileged ELF with no setuid/setgid bit and no
  file capabilities; it does not use PAM, polkit, `sudo`, or any privileged
  helper, which is why `no-network` is safe to apply to it. `bwrap` runs with
  `no_new_privs` and nosuid bind mounts as documented in the helper.
- **Sandbox boundary (as configured).** `lib/no-network.nix` blocks direct
  network egress by unsharing the network namespace (`--unshare-net`), while
  `--bind / /` keeps the host filesystem visible (read-write) so the program can
  reach the Wayland socket, fonts, and cursor themes. As the helper's own
  documentation states, host Unix sockets under the bind-mounted filesystem
  (notably `$XDG_RUNTIME_DIR`) remain reachable; this is an intentional,
  documented limitation of the wrapper rather than a defect of this package, and
  waysip dials no such service itself. The overlay layer surface requests
  `KeyboardInteractivity::OnDemand` and keyboard focus only on click, and key
  handling stays local.
- **`glib`/`pango` linkage.** `readelf -d` shows `libpangocairo-1.0`,
  `libpango-1.0`, `libgobject-2.0`, `libglib-2.0`, `libcairo`,
  `libcairo-gobject`, `libgcc_s`, `libc` with a store-only `RUNPATH`; no
  `libX11`, no GIO network modules, no `dlopen`-reachable plugin path added by
  the recipe. The recipe supplies only `pkg-config`, `glib`, and `pango`
  (pangocairo/cairo arrive transitively), matching what the binary needs.

## Critical findings

None. No malicious behaviour, no network egress path, no credential or screen
content exfiltration, no persistence, no privilege escalation, and no critical
least-privilege violation was identified within the recorded scope.

## Non-critical findings

Non-critical findings were skipped and are not enumerated here, per audit
policy. An aggregate statement: the external scanner reported one advisory
against a transitive dependency's unused code path, which was verified not to be
linked into the shipped artifact. Sanitized scanner evidence is preserved in
`scanner.txt` and `scanner-osv.json`.

## Scanner

OSV-Scanner v2.7.1 (`linux_amd64`, binary SHA-256 `fb7dab19…`) was run inside
this sandbox against the audited Cargo.lock, querying the live OSV.dev database
at `2026-12-10T01:00:16Z`–`01:00:17Z`:

```
./tools/osv-scanner_linux_amd64 scan source --lockfile work/waysip/Cargo.lock \
    --format json --output-file scanner-osv.json
```

Exit status `1` (advisory reported), 114 lockfile packages parsed, crates.io
ecosystem, all lock entries resolving through
`registry+https://github.com/rust-lang/crates.io-index`. Full record, coverage
limits, and sanitized evidence: `scanner.txt`.

## Limitations

- The audited binary was **not executed**: this sandbox has no Wayland
  compositor, and executing untrusted upstream code was unnecessary once
  provenance, linkage, and source were verified statically. Runtime behaviour
  (overlay rendering, pointer/keyboard handling) is therefore established by
  source review plus artifact inspection, not by live observation.
- The scanner matches versions in the lockfile, which is a superset of the
  compiled crate set; `freeze`-only and dev-only crates are scanned but unbuilt.
  Reachability of the single advisory was checked manually against the ELF.
- Findings are limited to the `waysip` binary and its wrapper. `wayshot` (a
  separate entity) performs the actual screen capture; its `-G` invocation was
  reviewed only as a consumer interface, not audited here.
- Hostile-compositor behaviour was assessed at the design level only (denial of
  service), since the compositor is a same-session trusted component.
- `bwrap`'s guarantee depends on the host permitting unprivileged user
  namespaces and on `no-network.nix` remaining the only wrapping layer; the
  wrapper's documented "host Unix sockets remain reachable" caveat is inherited
  unchanged.

## Next step

Record completed primary coverage for identity
`35a9ddc66915593d4835d48042335e0baa6f2d3e34b8aaded1957e9789686f02` in the ledger
with the evidence above, then move to the next queued entity. No remediation is
required for `waysip`; the recorded coverage is invalidated only by a
release-line change or by a change to the recipe, source revision, lock set,
feature set, or the `gui-clients.nix` selection.

## Artifacts from this audit

- `report.md` — this report
- `scanner.txt` — scanner record, command, timing, coverage, sanitized evidence
- `scanner-osv.json` — raw OSV-Scanner JSON
- `result.json` — machine-readable result
- `work/waysip`, `archive-extract/waysip`, `crates/*` — upstream snapshot and
  published-crate comparison data used for provenance verification
