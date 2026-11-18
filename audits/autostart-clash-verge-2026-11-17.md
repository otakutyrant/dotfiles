# Audit worker report: package/autostart-clash-verge

- **Result:** Completed within the artifact scope; no critical finding
  identified.
- **Audited:** 2026-11-17 UTC, checkout
  `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`.
- **Artifact:**
  `/nix/store/0xa7saa1g2gl9j8lgay2sjpijmcqs58r-autostart-clash-verge`,
  `nix hash path` = `sha256-Ozi0dWEXO7fWw/1AAn/RtlCXIQXY/N+W6evDAK8c40Y=`.
- **Scope:** Generated XDG autostart entry and narrowly necessary NixOS module
  integration. Clash Verge Rev 2.4.7 application, its service, and runtime
  behavior are separate audit entities.
- **Trust:** The checkout was explicitly identified by the user as trusted and
  user-owned; the pinned upstream Nixpkgs and Clash Verge sources are treated as
  untrusted data. Root `AGENTS.md`, `.envrc`, `flake.nix`, `dotfiles.yml`,
  `nurfile`, and `process-compose.yaml` were inspected as data before related
  work; no malicious control content was found. No repository or upstream code
  was executed.
- **Working tree:** Clean at the start of review; final untracked paths are only
  this report and `scanner-evidence.txt`.

## Provenance and bytes

The artifact's derivation is
`/nix/store/k152baf3vg9qpyk2ljhqq124786v1j18-autostart-clash-verge.drv`. Its
`buildCommand` copies
`/nix/store/lzc6sna0pgc7zwm95kgj0imnx96pj3i0-clash-verge-rev-2.4.7/share/applications/clash-verge.desktop`
and appends `X-KDE-autostart-phase=2` before installing it at
`etc/xdg/autostart/clash-verge.desktop`. A byte comparison confirms that this
one appended line is the entire source-to-generated difference. The derivation
references the Clash Verge Rev 2.4.7 derivation and propagates that package as a
build input. The corresponding `pkgs.makeAutostartItem` implementation in the
pinned Nixpkgs source uses this copy-and-append construction; the Nixpkgs source
NAR hash matches `flake.lock`
(`sha256-vhe2jyvRCgufWPqDuDq1S3t3ypE+ka46IFutV02xKso=`).

The desktop entry is a 234 byte regular file in the Nix store, mode `0444`,
under directories mode `0555`, owned by `nobody:nogroup` in this sandbox. It
contains one `[Desktop Entry]` group; `Exec=clash-verge %u`, `Type=Application`,
`Terminal=false`, `MimeType=x-scheme-handler/clash;`, and no desktop action,
shell, environment override, or additional command. `desktop-file-validate`
exited 0 with no diagnostics.

## Security assessment

- **Exec injection:** The entry uses Desktop Entry `Exec` syntax rather than
  shell syntax. `%u` supplies one URL argument; the file contains no shell
  metacharacter expansion, command substitution, or second executable. The
  executable name is unqualified and is resolved in the session's `PATH`; no
  absolute executable identity is enforced by this entry. No injection vector
  was identified from the entry's fixed bytes. URL handling and the
  application's interpretation of that argument are outside this artifact audit.
- **Activation and persistence:** `nixos/modules/desktop.nix` sets
  `programs.clash-verge.enable`, `serviceMode`, `tunMode`, and `autoStart` to
  true. The pinned NixOS module places
  `pkgs.makeAutostartItem { name = "clash-verge"; package = cfg.package; }` in
  `environment.systemPackages`. The generated file is therefore intended as
  system-wide XDG autostart configuration for graphical user sessions that honor
  `/etc/xdg/autostart`; it does not create a system service or schedule a
  background job itself. It has no `OnlyShowIn`, `NotShowIn`, or `Hidden`
  restriction. The appended KDE phase key only affects supporting KDE autostart
  handling. Live session activation was not tested.
- **Privileges and least privilege:** The desktop file grants no permissions,
  capabilities, D-Bus policy, device access, filesystem allowance, credential
  access, or network access. It launches in the user's graphical session and
  inherits that session's ordinary access. The same NixOS module separately
  enables a Clash Verge service and a capability wrapper for TUN mode; those are
  not created by this artifact and their security is outside this audit. This
  entry may trigger the application to use them, but that behavior was not
  assessed. The broad system-wide autostart scope follows the explicit
  `autoStart = true` setting.
- **Network and credential exposure:** The entry itself has no endpoint, secret,
  credential, or network permission declaration. Any network activity or
  credential use belongs to the launched application or service and was not
  audited here.

**Critical findings:** 0. **Noncritical findings skipped:** 0.

## Scanner coverage and limits

Trivy 0.72.0 performed a real secret scan of the exact artifact. Debug evidence
confirms it streamed `etc/xdg/autostart/clash-verge.desktop` (234 bytes, 105
built-in rules); the JSON report contained no results. This is meaningful
secret-pattern coverage of the desktop file, not an injection or
dependency-vulnerability assessment. No vulnerability database was retrieved or
used for that scan. A separate Trivy misconfiguration pass loaded its embedded
checks but detected zero supported config files; `.desktop` is unsupported by
that scanner, so its empty result supplies no security coverage. See
[scanner evidence](autostart-clash-verge-2026-11-17-scanner.txt) for exact
commands, UTC times, exit codes, and sanitized output. Manual review and
`desktop-file-validate` supplied the desktop syntax and integration assessment.
No upstream application code, binaries, or dependency locks were scanned; no
claim about their safety follows from this report.

No source files were changed, and no NixOS build or activation was performed.
The worker used the supplied sandbox context; its outer launcher invocation,
mount list, and network policy were not visible to this worker and were not
independently verified. Scanner calls used `--offline-scan` and
`--disable-telemetry`.
