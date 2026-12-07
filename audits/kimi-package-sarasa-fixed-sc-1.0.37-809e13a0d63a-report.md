# Audit report — package/sarasa-fixed-sc

- Entity: `package/sarasa-fixed-sc`, priority 3
- Version: 1.0.37
- Identity: `809e13a0d63ae4ad415e40da00c395be6b93c072546b452bbb7f42df5cd5be83`
- Host release: nixos-26.11; supplying package set: stable `nixpkgs` via
  `final.callPackage` (flake.nix:65), locked rev
  `8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`
- Agent: Kimi Code CLI (independent review), date 2026-12-07 (UTC)
- Upstream: https://github.com/be5invis/Sarasa-Gothic (Renzhi Li / be5invis),
  OFL-1.1

## Scope

The selected package as declared (`home/pkgs/sarasa-fixed-sc.nix` via overlay
`local.sarasa-fixed-sc`) and consumed by the NixOS module
(`nixos/modules/desktop.nix`): `fonts.packages`, ReGreet greeter font, and the
fontconfig default-family selection. Covers the upstream release archive,
source/artifact hashes, release-to-source differences, local packaging,
build/install hooks, dependencies, credentials/data access, egress, persistence,
privileges, sandbox boundaries, and the font files actually selected by the
NixOS module.

## Evidence

### Artifact identity and provenance

- Recipe `source/home/pkgs/sarasa-fixed-sc.nix` fetches
  `https://github.com/be5invis/Sarasa-Gothic/releases/download/v1.0.37/SarasaFixedSC-TTF-1.0.37.7z`
  with pinned hash `sha256-lg5ZVZGJ5DfvFahpr/bkoFlrNcm+oYk1I/oTcK97SkY=`.
- Independent download in this workspace hashes to exactly that value (hex
  `960e59559189e437ef15a869aff6e4a0596b35c9bea1893523fa1370af7b4a46`; Nix SRI
  base64 `lg5ZVZGJ5DfvFahpr/bkoFlrNcm+oYk1I/oTcK97SkY=`).
- GitHub's own published per-asset digest for `SarasaFixedSC-TTF-1.0.37.7z` is
  the same `960e5955…4a46`, so the pinned Nix hash, the downloaded bytes, and
  the upstream release asset agree. Release `v1.0.37` was published
  2026-03-29T03:53:09Z.
- The fixed-output derivation in the store
  (`2q3li33mv52d1z7965spynckqyb546zy-SarasaFixedSC-TTF-1.0.37.7z.drv`) records
  the identical `outputHash`, URL, and nixpkgs 26.11 toolchain.

### Release-to-installed integrity

- The archive lists exactly 10 TTF faces (5 weights × 2 styles), no scripts,
  configs, or hidden entries (`7z l` verified).
- Extracted `SarasaFixedSC-Regular.ttf` sha256
  `00ce04a6b4128858a1408f0b26479abc489b18829bad05c0b55eca97bc4140c3` is
  byte-identical to the font actually installed system-wide:
  `/nix/store/21wjlr4dac7216zx62yk1f91cz9hap9r-sarasa-fixed-sc-1.0.37/share/fonts/truetype/SarasaFixedSC-Regular.ttf`
  (same hash; only file in the store output).
- The store output contains exactly one file, mode 0444, no extra paths.

### Local packaging review

- `stdenvNoCC.mkDerivation`; build inputs only `p7zip`; no `configurePhase`
  network access, no `postInstall` hooks, no patches, no substituted
  executables. `installPhase` copies a single file with `install -Dm444`.
- `meta.license = ofl`, upstream homepage recorded. Recipe comments match
  behavior (installs only the hinted SC Regular face).
- NixOS selection (`nixos/modules/desktop.nix:33-36,90-101,106-117`): the
  package is installed system-wide, used as the ReGreet greeter font, and set as
  the fontconfig default sans/serif/monospace family. It is a data-only font
  package; nothing in it executes at install or runtime beyond freetype parsing
  of a standard hinted TrueType file (name table shows
  `Version 1.0.37; ttfautohint (v1.8.4)`, copyright Renzhi Li / Inter Project
  portions — consistent with upstream).
- Font internals inspected as data: sfnt version 1.0, 20 standard TrueType
  tables (GDEF/GPOS/GSUB/cmap/glyf/hinting tables etc.); name records identify
  Sarasa Fixed SC Regular 1.0.37. `strings` scan found no URLs, scripts, or
  embedded executables — only binary outline data false positives.

### Least privilege / egress / persistence / credentials

- No credentials, no IPC, no service, no network use, no setuid, no persistence
  mechanism. Fetch-time egress is a single pinned HTTPS URL to github.com; the
  built artifact is inert font data consumed by fontconfig.
- Upstream release is a prebuilt binary archive built by upstream tooling
  (Node/verda pipeline per `package.json`); this is the standard release model
  for this font project and the hash pins the exact upstream-published bytes,
  including GitHub's own asset digest.

### External scanner

ClamAV 1.5.5 with current databases (main v63, daily v28204 built 2026-12-07
06:25 UTC) scanned the release archive, all 10 extracted TTFs, and the installed
store font: 12 files, 579.90 MiB, 0 detections, exit 0. Full details in
`scanner.txt`. OSV-Scanner has no supported input for a font artifact with no
lockfile; ClamAV was the appropriate real scanner.

## Critical findings

None.

Non-critical findings were skipped per audit policy (none surfaced from the
scanner or review in any case).

## Limits

- Malware scanning covers known-signature detections; it is not proof of safety
  of font-parser attack surfaces (freetype-side risks are outside this entity's
  scope).
- Upstream build pipeline was inspected as metadata/data (package.json, repo
  layout, GitHub release digests), not rebuilt from source; the pinned hash plus
  GitHub's published asset digest anchors provenance to upstream's published
  bytes.
- Other fonts selected alongside (zhongdou-sans, blobmoji, nerd-fonts
  symbols-only) are separate inventory entities and out of scope.

## Next step

Codex integration: record this Kimi review in `audits/inventory.json` and
`audits/ledger.md` for `package/sarasa-fixed-sc`, identity
`809e13a0d63ae4ad415e40da00c395be6b93c072546b452bbb7f42df5cd5be83`, status
completed, linking this report and `scanner.txt`. Workspace
`~/tmp/dotfiles-audits/herdr-sarasa-fixed-sc-809e13a0d63a` may be removed after
preservation; the durable report lives in `audits/`.
