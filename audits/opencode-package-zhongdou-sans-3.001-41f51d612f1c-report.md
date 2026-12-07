# Audit: `package/zhongdou-sans` 3.001

- Entity: `package/zhongdou-sans`
- Identity: `41f51d612f1cc280b0f1f9bf552d71596aa3acb3f28583460046714b7c98d52c`
- Host release: `nixos-26.11` (stable nixpkgs locked revision
  `8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`)
- Agent and model actually running this session: OpenCode,
  `opencode/subq-savant-1.4-free` (SubQ Savant 1.4 Free). The assignment
  requested `opencode/deepseek-v4.1-flash-free`; that requested ID is not the
  model that executed the session, so the actual ID is recorded here and in
  `result.json`.
- Date: 2026-12-07 (UTC)
- Workspace: `~/tmp/dotfiles-audits/herdr-zhongdou-sans-opencode-41f51d612f1c`
- Status: **partial** (see [Status and next step](#status-and-next-step))

## Scope and inputs

- Installed artifact:
  `/nix/store/7yk4z44hwhv7437fd5rrianqglmn3nnp-zhongdou-sans-3.001`
  (system/fonts and `local.zhongdou-sans`).
- Locked font source: `source/zhongdou-sans`, revision
  `2e4366aa131c5d6aaf0d62c0075ab3070b6fa054` of
  `https://github.com/otakutyrant/Zhongdou-Sans` (user-owned repository).
- Trusted dotfiles snapshot: `source/dotfiles`, including
  `nixos/modules/desktop.nix`, `flake.nix`, `flake.lock`.
- Model: `opencode/subq-savant-1.4-free`.
- Scanner evidence:
  [sanitized scanner record](opencode-package-zhongdou-sans-3.001-41f51d612f1c-scanner.txt).

## Evidence

### Hashes and provenance

| Input                                              | Observed                                                           | Expected                                         | Result  |
| -------------------------------------------------- | ------------------------------------------------------------------ | ------------------------------------------------ | ------- |
| Installed artifact NAR hash                        | `sha256-od1o5m+p3isfqqiOz/9yNmUE3uuo+ogIWSIYmKFJJLQ=`              | same, assignment.json                            | matches |
| Installed `ZhongdouSansVF.ttf` sha256              | `93345abb7a522a1b4beae2ee3c2ee64f9a356df2518f6257aee13bfc4bf7318b` | rebuilt from locked source: identical            | matches |
| `source/dotfiles/flake.nix` sha256                 | `8936662b…cbb0b9`                                                  | `8936662b…cbb0b9`                                | matches |
| `source/dotfiles/flake.lock` sha256                | `00de2455…65277d`                                                  | `00de2455…65277d`                                | matches |
| `source/dotfiles/nixos/modules/desktop.nix` sha256 | `520d7fea…12cfe6`                                                  | `520d7fea…12cfe6`                                | matches |
| Locked font source NAR hash                        | `sha256-CqQKulcH3VJXQrZUS/V8Kb7hyMjVt5pn2JoqRXxp7QI=`              | `zhongdou-sans` narHash in dotfiles `flake.lock` | matches |
| GitHub release v3.001 unpacked NAR hash            | `sha256-0wk9OLPhlQbtFKPIWU3Pp/ursAyxvI7r5AzABG57LQs=`              | `fetchFromGitHub` hash in `package.nix`          | matches |

The GitHub release tarball was downloaded to `work/release` and inspected only
as data. Its unpacked tree hashes to the exact `fetchFromGitHub` pin in both
`source/zhongdou-sans/package.nix` and the dormant
`home/pkgs/zhongdou-sans.nix`, so the formal release source is content-verified.
The selected external flake overrides that source with `source = self`, so the
installed package is built from the locked Git tree, not from the release
tarball.

### Reproduction and derivation

Running the locked `tools/build_font.py` on the locked
`fonts/variable/ZhudouSansVF.ttf` with FontTools 4.61.1 produced a file
byte-identical to the installed artifact (same sha256 above). The locked
`tools/check_release.py v3.001` also passes on the installed artifact (exit 0),
matching the Nix `installCheckPhase`.

The installed store path's derivation
`/nix/store/90ijh6iinsxb57j3j9vf51q2bq34f1l5-zhongdou-sans-3.001.drv` records an
older source snapshot (`/nix/store/n6bap…-source`, NAR
`sha256-/Ulgd0HxkzO3LnWPuWCxqaAO5aY4V7zcO2gMxGCnopw=`) rather than the locked
revision. This is a provenance difference, not an artifact difference: a rebuild
from the locked revision, and two other derivations of the same version, all
produce the identical font bytes. The differences between that older tree and
the locked tree are documentation, workflow, Nix and test refactors; the font
transformation output is unchanged.

### Nix recipe, hooks, and dependencies

`package.nix` uses `stdenvNoCC.mkDerivation` with one native build input
(`python3Packages.fonttools`), no patches, no custom setup hooks, and only
`buildPhase`, `installPhase`, and `installCheckPhase`. The build phase runs the
audited `tools/build_font.py`; install copies one file as mode 0444; the install
check validates version metadata. In the selected path the source is the flake's
own tree, so no `fetchFromGitHub` network fetch occurs. The Nix build sandbox
supplies no network.

The assigned artifact's derivation resolves FontTools to
`python3.13-fonttools-4.61.1`, whose build closure contains
`python3.13-brotli-1.2.0` (see the applicability note in `scanner.txt`). The
font package has no compiled code of its own and no runtime dependencies: the
output is one TTF.

### Font contents and attack surface

The installed font was loaded with FontTools checksum verification
(`checkChecksums=2`) and with variable-font instancing:

- 155 glyphs, 116 mapped codepoints, one `wght` axis 250–900 with 7 named
  instances.
- Tables:
  `GDEF GSUB OS/2 STAT cmap fvar glyf gvar head hhea hmtx loca maxp name post vhea vmtx`
  (17 tables).
- Only `locl` and `vert` OpenType features remain; there is no GPOS table.
- No color, bitmap, SVG, CFF/CFF2, DSIG, or `meta` table; outlines are TrueType
  `glyf`/`gvar`.
- Charset is the intended punctuation set (quotes, dashes, ellipsis, brackets,
  CJK and full-width punctuation, vertical forms).
- Name records contain only family/version/copyright/license data and
  `github.com`/`openfontlicense.org` URLs; no control characters.
- `OS/2.fsType` is 8 (editable embedding).

The font cannot execute code. Its residual security relevance is parser attack
surface in consumers (FreeType, HarfBuzz, browsers), which is reduced here by
the simple outline-only table set and absence of color/bitmap/SVG/CFF tables.

### Data access, egress, persistence, privileges, sandbox

- Build scripts read the input TTF and `LICENSE` and write one output TTF. There
  is no environment, home-directory, credential, or secret access, and no
  `subprocess`, socket, HTTP, or shell execution in `build_font.py` or
  `check_release.py`.
- No egress: the selected build has no network fetch and the Nix sandbox has no
  network. There is no service, daemon, or persistence mechanism.
- `nixos/modules/desktop.nix` only adds `local.zhongdou-sans` to
  `fonts.packages` and prepends `Zhongdou Sans` to the `sans-serif` fontconfig
  pattern. It creates no privileged helper, service, or credential path.
- The dotfiles flake selects `inputs.zhongdou-sans.packages.${system}.default`
  and makes the font flake's `nixpkgs` follow the dotfiles stable input. The
  font flake's `nixpkgs-unstable` is not followed, but it is only used by its
  devShell outputs, not the package.
- The artifact is data-only and its runtime closure is itself; the build runs in
  the standard Nix sandbox with no network.

## Findings

- **Critical findings: none confirmed in this package scope.** No malicious
  behavior, reachable critical vulnerability, or critical least-privilege
  violation was demonstrated in the installed artifact or its build/install
  paths.
- **Unresolved critical-rated advisory:** OSV-Scanner reports
  `GHSA-9v8h-qqgm-4m35` / `PYSEC-2026-4322` (GitHub severity CRITICAL, CVSS 3.1
  9.8, out-of-bounds write in the Brotli decoder) for `brotli 1.2.0`, fixed in
  1.2.1. It is present in the project's `uv.lock` and in the assigned artifact's
  build-time FontTools closure. It is not shipped in the font artifact, and no
  attacker-controlled Brotli decode path exists in `build_font.py`,
  `check_release.py`, or the TTF build. It is recorded as an unresolved
  dependency advisory rather than a confirmed critical finding because
  reachability was not established.
- Non-critical findings were skipped in aggregate.

## Limitations

- No external scanner supports TrueType fonts as a vulnerability input. ClamAV
  provides malware-signature coverage of the actual artifact, not font-parser
  CVE coverage. OSV-Scanner covers `uv.lock`, which is the development
  dependency lock, not the Nix build closure or the TTF.
- The Brotli advisory's presence in the build closure was established by
  inspecting the derivation inputs, not by executing the vulnerable decoder.
- ClamAV detection is signature-based and cannot prove absence of unknown
  malicious content, although the artifact is byte-reproducible from the
  inspected locked source.
- The upstream binary `fonts/variable/ZhudouSansVF.ttf` comes from the
  user-owned repository and was not independently traced to its original Buernia
  upstream in this audit.

## Status and next step

Status **partial**: the installed artifact is fully reproduced, hash-verified
and ClamAV-clean, but the critical-rated Brotli 1.2.0 advisory in the build/dev
dependency closure remains unresolved. Next step: update the Brotli pins
(`uv.lock` and the Nixpkgs-supplied FontTools closure) to 1.2.1 or later, re-run
the OSV scan, and then close this identity as completed if no new advisory
appears.
