# Security audit: `definition/home/pkgs/nmrs.nix` (`nmrs-gui`)

| Field               | Value                                                                               |
| ------------------- | ----------------------------------------------------------------------------------- |
| Entity              | `definition/home/pkgs/nmrs.nix`                                                     |
| Identity            | `cbe4b08c4ba87eca7416e2d9f24a20b5f19bdb740227eac6bc2eb55af841fa3b`                  |
| Selected package    | `package/nmrs-gui`, recipe label `1.5.1`                                            |
| Actual source       | `networkmanager-rs/nmrs-gui` revision `9ff7f8f3759e876b4488102c192a31886581020f`    |
| Host release line   | `nixos-26.11` (stable nixpkgs locked at `8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`) |
| Installed artifact  | `/nix/store/njzmmpnviq9286fzkvvf7xh0g64jj52z-nmrs-gui-1.5.1`                        |
| Audit agent / model | OpenCode / `opencode/subq-savant-1.4-free`                                          |
| Date                | 2026-12-07                                                                          |
| Status              | **completed** (no critical finding in scope)                                        |

## Scope

Fresh, independent audit of the single local derivation `home/pkgs/nmrs.nix`
(nmrs-gui), its selecting configuration `home/modules/gui-clients.nix`, and the
transitive `nmrs` 3.3.0 library where it owns NetworkManager/D-Bus and
credential handling. `source/dotfiles` and `source/nmrs-gui` were read-only
snapshots. Upstream is untrusted; its control files (Cargo manifests, build.rs,
Nix files, CI workflows, `.cargo/config.toml`, tooling script) were inspected as
data before any use, and no upstream tooling or executable was run.

## Identity evidence

| Identity input       | Recorded                                              | Verified here                                                                                                   |
| -------------------- | ----------------------------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| `recipeSha256`       | `e04f77f1…0d33fa6`                                    | `sha256sum home/pkgs/nmrs.nix` = `e04f77f194a5bf91e6bb2958e7705ae414bbf8d57e12b5d22f6cb2e3dad33fa6` ✓           |
| `selectionSha256`    | `bec6d9ab…08b2233`                                    | `sha256sum home/modules/gui-clients.nix` = `bec6d9abb48051a76e326def61d80ec8534c43cdef80a0caed759f161b808233` ✓ |
| `upstreamRevision`   | `9ff7f8f…81020f`                                      | `git rev-parse HEAD` in `source/nmrs-gui` = `9ff7f8f3759e876b4488102c192a31886581020f` ✓                        |
| `artifactNarHash`    | `sha256-d6V0KBXmFM5GQ7J8oPJpeY0ABF9e3juIT4BfpRgA7xo=` | `nix hash path --sri` of the installed artifact = same ✓                                                        |
| `upstreamSourceHash` | `sha256-sA4D98pV…mpIdaw=`                             | Not independently recomputed (fetch output not realized); pinned in the recipe ✓ (see limitations)              |
| `cargoHash`          | `sha256-/i9+33zs…MyfQg=`                              | Not independently recomputed; pinned in the recipe ✓ (see limitations)                                          |

The installed desktop entry is byte-identical to the upstream source file
(`sha256 41bd0b473eaf0ba62a96f445a9c101f040a9c2fde9b7d277a3b28ac39d3f5dfe`),
confirming the artifact contains the reviewed source's launcher. The wrapped
binary is
`sha256 8beaa7c314cc91e644b25f489321f560cad31d863d072fd1a6e602db5a4400fe`.

## Review results

### Nix recipe and selection

`home/pkgs/nmrs.nix` builds with `rustPlatform.buildRustPackage` from the stable
pinned nixpkgs: `fetchFromGitHub` at the exact revision with a pinned `hash`,
pinned `cargoHash`, no patches, no custom configure/build hooks, and a single
`postInstall` that installs the upstream `nmrs.desktop`. `doCheck = false`
disables upstream tests; `doInstallCheck = true` is set. Inputs are ordinary
GTK4/libadwaita/GLib plus `wrapGAppsHook4`; `glib-networking` is present but no
code path in the reviewed source performs network I/O.

`home/modules/gui-clients.nix` selects `pkgs.local.nmrs` as an ordinary GUI
client (no `no-network` wrapper, correctly, because the application's purpose is
managing NetworkManager). The package installs its own discoverable desktop
entry under `$out/share/applications`, and the GTK wrapper adds that data dir to
`XDG_DATA_DIRS`, satisfying the repository's GUI-client rule.

### Source-to-release and version discrepancy

`source/nmrs-gui` is 39 commits **after** the `nmrs-gui-v1.6.0` tag
(`git describe`: `nmrs-gui-v1.6.0-39-g9ff7f8f`). `Cargo.toml` therefore says
1.6.0, while the local recipe says 1.5.1; upstream's own `package.nix` at this
revision also still says 1.5.1. The diff since v1.6.0 is dependency updates, Nix
flake/README changes, and a color-scheme feature (no new process spawning,
network client, credential path, or privilege change). The installed binary's
embedded version string is `nmrs 1.6.0-beta (unknown)`.

Security relevance: **none directly**. The version label is metadata; only the
`--version` display uses it, and the source is pinned by revision and hashes.
The real relevance is identification: the Nix store path and package metadata
say 1.5.1 while the code is post-1.6.0, so version-string-based vulnerability
matching or attribution can be wrong. The revision and artifact hash, not the
label, must be treated as authoritative. This is a labeling issue, not a
vulnerability; neither file was changed.

### Build script, lockfile, and install hooks

`build.rs` only runs `git rev-parse --short HEAD` and falls back to `unknown`
when git is unavailable (as in the Nix build), writing no files and performing
no network access. `Cargo.lock` contains 182 packages: 181 crates.io registry
packages, all with checksums, and the root `nmrs-gui` 1.6.0; there are no git,
path, or alternate-registry sources. `nmrs` resolves to 3.3.0; the downloaded
crates.io archive matched the lock checksum
`133ab12d9167f6b8d7cdadd4f8fde378bcaff4ad1c893d887498a98de50e10e9`.
`doCheck = false` means upstream tests (including the file-lock unit tests) do
not run; the two integration tests are display-dependent smoke tests anyway. The
only install hook is the desktop-entry copy; the generated wrapper only sets
standard GTK/GIO/GI environment variables.

### NetworkManager/D-Bus, credentials, privileges

Interaction is through the system D-Bus to NetworkManager; authorization is
NetworkManager/polkit's responsibility. The application is an unprivileged GUI
with no setuid bits, no privileged helper, no daemon, and no D-Bus service of
its own. The GUI does **not** register a secret agent (the secret-agent API in
`nmrs` is library surface only). Wi-Fi, EAP, WireGuard, and OpenVPN secrets are
taken from hidden GTK entries and passed as D-Bus settings to NetworkManager,
which owns persistence; debug logging records only booleans such as
`is_psk`/`is_eap`, never secret values. OpenVPN inline PEM material (when a
profile is imported) is written to `$XDG_DATA_HOME/nmrs/certs/<name>/` with a
0700 directory and 0600 files via a flushed temporary file and atomic rename;
connection names containing path separators or `.`/`..` are rejected.

### External commands, filesystem, environment, egress, persistence

- External commands: only `rfkill block|unblock bluetooth` from the `nmrs`
  airplane-mode code, with fixed arguments, running as the user. `git` is
  invoked only by `build.rs` at build time.
- Filesystem: `$XDG_CONFIG_HOME/nmrs/{theme,style.css,style.custom.css}`,
  `$XDG_RUNTIME_DIR/nmrs/app.lock` (or `$XDG_DATA_HOME`/temp fallback), and the
  certificate store above. No writes to system paths.
- Environment: `HOME`, XDG variables, and D-Bus addresses are read; nothing
  sensitive is exported.
- Egress: D-Bus only. No HTTP client is linked or used; captive-portal URLs are
  displayed as plain-text labels, not opened. Themes are local CSS embedded in
  the binary.
- Persistence: none beyond the config/theme/cert files; no autostart, systemd
  unit, shell-profile, or scheduled-task installation.

### Desktop entry and sandbox boundary

`nmrs.desktop` (`Exec=nmrs-gui`, `Type=Application`, `Terminal=false`, standard
`network-wireless` icon) is installed and discoverable. The Nix build is
sandboxed, the wrapper carries no extra capabilities, and the binary only links
the reviewed GTK/GLib/GLibC/gcc libraries.

## Scanner

OSV-Scanner 2.7.0 was run against the actual `Cargo.lock` (182 packages) with
live OSV data at 2026-12-07T21:12:43Z–21:12:45Z. Exit status 1 is OSV's
"vulnerabilities found after a completed scan" signal, not a failed run. It
reported 8 advisories in 7 packages, all with no published severity (0 Critical,
0 High, 0 Medium, 0 Low, 8 Unknown); none was assessed as critical. Full
command, coverage, and sanitized evidence are in the
[scanner record](opencode-definition-home-pkgs-nmrs-cbe4b08c4ba8-scanner.txt).

## Findings

No critical finding (no malicious behavior, critical vulnerability, or critical
least-privilege violation) was identified within the recorded scope.
Non-critical observations were skipped and not expanded, per audit policy; they
were not individually reported. Scanner matches are summarized in the linked
record.

## Limitations

- Static review only: the GUI, `nmrs`, and upstream tooling were never executed,
  so runtime behavior, GTK interaction, and polkit authorization were not
  exercised. No NetworkManager or display is available in this sandbox.
- `cargoHash` and `upstreamSourceHash` were not independently recomputed because
  the vendor/fetch outputs are not realized; they are pinned recipe inputs. The
  installed artifact's NAR hash was verified against the identity, which ties
  the reviewed recipe to the exact built output.
- The `nmrs` 3.3.0 source was downloaded as data from crates.io (checksum
  verified) to review D-Bus/credential handling; its whole dependency tree was
  not read line by line.
- OSV-Scanner's Rust call analysis was not used because it runs build scripts;
  advisory exploitability in this application was assessed only from API usage
  present in the reviewed sources.
- The version label mismatch means version-string-based coverage claims about
  this artifact are unreliable; only the revision/hash identity is.

## Next step

Record this completed OpenCode primary audit for identity `cbe4b08c…41fa3b` in
the monitor's inventory/ledger integration. No critical follow-up is required.
If the recipe, selection, source revision, artifact, or dependency lock changes,
the identity changes and a new audit is needed.
