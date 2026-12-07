# Audit report — `package/papirus-icon-theme` 20250501 (P3)

- Entity: `package/papirus-icon-theme`, declared in `home/options/gtk.nix`
  (`gtk.iconTheme = { package = pkgs.papirus-icon-theme; name = "Papirus-Light"; }`),
  stable `nixpkgs` (locked rev `8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`, host
  NixOS release line `nixos-26.11`).
- Assigned identity:
  `260c5b856b22a55929fedfd4bd25cfabf393818d808b7712320d01336e8a8bf1` (consistent
  across assignment.json, ledger entry of 2026-12-07, and the dedicated
  workspace name). The reconciliation tooling's exact identity formula is not
  part of this snapshot and could not be independently recomputed; the audit is
  anchored to the assigned identity and the artifact hashes below were verified
  directly.
- Audited artifact: current selected/recorded output
  `/nix/store/ljp572c0l1f51rf00mbwzh1wfgxchi0a-papirus-icon-theme-20250501`
  (narHash `sha256-Rn5ibck5BlqJ0Pl8Ha5oRXTIaBD2JTLW0Mu1AaP5j0Y=`, narSize
  146,180,432; deriver `pxhv32z3fcj43q1wpplr92lndidhpvpx`).

## Identity and provenance (verified)

- Source:
  `fetchFromGitHub { owner = "PapirusDevelopmentTeam"; repo = "papirus-icon-theme"; tag = "20250501"; }`,
  fixed-output (recursive) hash
  `sha256-KbUjHmNzaj7XKj+MOsPM6zh2JI+HfwuXvItUVAZAClk=`.
- Independently downloaded
  `https://github.com/PapirusDevelopmentTeam/papirus-icon-theme/archive/refs/tags/20250501.tar.gz`
  (32,512,075 bytes; flat sha256
  `3831a487f813479ad3224fdbfb0c7023f23056899bc78c93737f341aa655558e`) on
  2026-12-07; unpacked NAR hash equals the pinned hash exactly, and equals the
  `outputHash` recorded in the artifact's source derivation
  (`mx7i5jmps13hnfr4phvmcag5brdl0xra-source.drv`). The nixpkgs recipe
  (`pkgs/by-name/pa/papirus-icon-theme/package.nix`, release-26.05 branch,
  version 20250501) matches the built derivation field-for-field.
- Tag provenance: `refs/tags/20250501` → annotated tag object
  `1920d4a1b0d7ffcd8b7ffb2f2cf584d877383c5b`, commit
  `863243822aa6693d4eb3758fd6444690d365c695` (read as data via `git ls-remote`).
- Source-to-release fidelity: recursive `diff -qr` of all three theme trees
  (Papirus, Papirus-Dark, Papirus-Light) between the upstream tag contents and
  the installed store output shows zero content differences; the only additions
  are the `icon-theme.cache` files (built by `gtk-update-icon-cache` per the
  recipe) and per-theme `AUTHORS`/`LICENSE` copies. No patches are applied
  (`patches = []` in the derivation).

## Packaging and enabled configuration

- Recipe (`stdenvNoCC`): `nativeBuildInputs = [ gtk3 papirus-folders ]`,
  `propagatedBuildInputs = [ kdePackages.breeze-icons hicolor-icon-theme ]`,
  custom `installPhase` moves `Papirus*` into `$out/share/icons` and runs
  `gtk-update-icon-cache --force` per theme. `papirus-folders` is present
  because the recipe supports an optional `color` argument, but the default
  `color = null` was used and no `papirus-folders` invocation appears in the
  built derivation's `installPhase`. `passthru.updateScript = gitUpdater` is a
  maintainer convenience and does not execute at build, install, or activation.
- No install/update hooks, no fixup-phase surprises: the derivation sets
  `dontWrapQtApps` and `dontDropIconThemeCache` only.
- Enabled configuration: `home/options/gtk.nix` selects the `Papirus-Light`
  variant through Home Manager's `gtk.iconTheme`, which renders static GTK
  settings only. The package itself installs no executables, desktop entries,
  services, or wrappers — pure read-only icon data consumed by GTK applications
  at render time.

## Security review

- Executables/hooks: none in the artifact (0 executable files).
- Active content: all 50,866 SVGs grepped — no `<script>`, `javascript:`,
  `<foreignObject>`, DOCTYPE, or external entity references (an XXE/script
  vector in renderer-loaded SVGs would be the main content-level risk for an
  icon theme; none is present).
- Symlinks: 50,395 symlinks, all relative within the theme trees except three
  absolute links (`breeze`, `breeze-dark`, `hicolor`) that point exactly at the
  declared propagated build inputs; 0 broken links, 0 store escapes.
- Credentials/data access, network egress, persistence, privilege escalation:
  none applicable — the entity is data-only, installed read-only in the store,
  and executed by no code path of its own. Its runtime consumers (GTK/librsvg
  icon rendering) are separate entities with their own coverage.
- Sandbox boundary: nothing in the entity weakens the host sandbox model; the
  trusted launchers and least-privilege helpers in this repository are untouched
  by it.

## Scanner coverage

- ClamAV 1.5.5 full recursive scan of the actual installed artifact: 50,873
  files, 3,628,215 known-virus database (main v63 / daily v28204 / bytecode
  v339, retrieved 2026-12-07T10:46Z), 0 infections, exit 0. Full evidence in
  `scanner.txt` and `upstream/clamscan.log`.
- OSV-Scanner dependency scan is not applicable (no manifests/lockfiles in a
  data-only package); recorded as empty input, not counted as coverage.

## Critical findings

None. No malicious behavior, critical vulnerability, or critical least-privilege
violation was identified within the recorded scope.

Non-critical findings were skipped per policy (aggregate statement only).

## Limits

- The inventory "identity" string could not be recomputed from first principles
  (tooling-internal formula not in this snapshot); artifact hashes were verified
  directly instead.
- Version drift noted for the integrator: under the current locked nixpkgs
  (nixos-26.11, `8ffbc60b`), the declared `pkgs.papirus-icon-theme` now resolves
  to **20260801** (output
  `/nix/store/l49vlyfa47c0dvbwc5g0b208k56p6kik-papirus-icon-theme-20260801`,
  source hash `sha256-ZmZefBzwtHVV49BUWgHihSnwGQbKFek3+HpUjjXJ36c=`, verified
  against the locked pin and upstream tarball). This audit covers the assigned
  identity 20250501 (the recorded/installed output). The 20260801 bump changes
  the version and artifact hash, so per policy it invalidates this entity's
  coverage and a re-audit of the new identity is the next step once the
  inventory row is reconciled.
- Malware scanning reflects the 2026-12-07 database; SVG renderer
  vulnerabilities in consumers (librsvg/GTK) are outside this entity's scope.

## Next step

Codex integration: record this Kimi report and scanner evidence in the
inventory/ledger for identity `260c5b856b22…` (version 20250501), update the
inventory row to the currently declared 20260801 selection, and queue the
20260801 identity for a fresh audit.
