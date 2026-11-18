# Audit worker report: `module/lib/wrap-with-fcitx-qt.nix`

- Date: 2026-11-14 UTC
- Checkout: `/home/otakutyrant/tmp/dotfiles-audit-fcitx-wrapper-20261114`
- Git HEAD: `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`; working tree was clean
  before these report artifacts.
- Exact helper identity: SHA-256
  `13f8ceeef0a5f87459ce82b9b0645e575d76d89495a07ba782a43328d5b48f45` (1,744
  bytes).
- Scope: static review of the helper, all repository references and current
  caller arguments, Nix-to-shell interpolation, `symlinkJoin` wrapper
  construction, and desktop-entry rewriting. No repository code, Nix
  evaluation/build, or upstream code was run.
- Result: **No critical issue identified in the inspected scope.** Critical
  findings: 0. Noncritical findings skipped: 0.

## Control files and provenance

The user explicitly classified this checkout as trusted and user-owned. The root
`AGENTS.md`, `flake.nix`, `flake.lock`, and `nurfile` were inspected as data
before the helper review; no malicious control content was found. The relevant
`home/files/AGENTS.md` was also read as data. The checkout's `origin` points to
`/home/otakutyrant/Projects/dotfiles`; that metadata was recorded, not used to
infer trust. `flake.nix` selects pinned Nixpkgs and Home Manager inputs through
`flake.lock`. The helper has no separate downloaded source or release artifact,
and upstream package binaries were outside this audit.

## Static assessment

`lib/wrap-with-fcitx-qt.nix:20-53` constructs a `symlinkJoin` of a supplied
package. Its only build action, `postBuild`, checks the listed executables under
`$out/bin`, calls `wrapProgram` with `--set QT_IM_MODULE fcitx`, and rewrites
affected desktop files. The helper contains no download, update, activation,
service, persistence, credential-access, privilege-change, or network command.
Its output is a user-profile package wrapper; it does not request elevated
privileges or additional filesystem, device, or network access. The wrapped
applications retain their own ordinary runtime permissions, which this helper
does not constrain.

The complete local call sites are `home/modules/gui-clients.nix:8-54` and
`home/options/programs/default.nix:4-55`, both reached through
`home/configuration.nix` in integrated NixOS and standalone Home Manager. Their
package/executable pairs are WPS (`et`, `wpp`, `wps`, `wpspdf`), WeChat
(`wechat`), Fcitx configtool (`fcitx5-config-qt`, `fcitx5-migrator`,
`kbd-layout-viewer5`), Anki with addons (`anki`, `ankiw`), Calibre (`calibre`,
`ebook-edit`, `ebook-viewer`, `lrfviewer`), and OBS (`obs`). All executable
names are fixed literals. WeChat's extra wrapper arguments set `XCURSOR_PATH`,
`XCURSOR_THEME`, and `XCURSOR_SIZE` from the locally configured cursor
package/name/size; OBS sets `QT_QPA_PLATFORM=xcb` with literals. No current
caller passes untrusted runtime text into `executables` or `extraWrapperArgs`.

`lib.escapeShellArgs` shell-quotes both argument lists before Nix inserts them
into the stdenv shell phase, and the loop quotes `$out/bin/$executable`. Thus
the current executable names and extra arguments do not provide shell command
injection. `extraWrapperArgs` remains an intentionally powerful build-time
option vector to `wrapProgram`; a future caller that sources it from untrusted
input would need separate review. The interpolated `${package}/bin/` pattern is
derived from the selected Nix store output path, and its current callers use
package derivations, not attacker-supplied strings.

For desktop entries, the code checks `$out/share/applications/*.desktop`, skips
a missing glob, looks for the original package's absolute `bin` prefix, resolves
the source symlink for reading, then copies into the output with
`cp --remove-destination` before `substituteInPlace` changes that prefix to
`$out/bin/`. The destination remains the matched output entry; the copy does not
target the resolved source path. This avoids mutating the original package when
the entry is a symlink. It rewrites only entries containing that prefix, though
every occurrence of the prefix within a selected entry is replaced.
Desktop-entry contents and upstream package behavior were not independently
validated. The fixed `--replace-fail` makes a selected entry without a
replaceable match fail the build rather than silently leaving its original path.

## External scanner

Trivy 0.76.2 secret scanning ran on the exact helper file inside the isolated
audit workspace. Its JSON identified the target file and contained no `Results`
or secret findings. See [scanner evidence](fcitx-wrapper-2026-11-14-scanner.txt)
for the exact invocation, UTC retrieval time, exit status, and sanitized output.
This was a source-content secret scan; it did not analyze Nix execution
semantics, dependency vulnerabilities, package artifacts, or desktop-file
behavior. No vulnerability database was consulted for this scanner mode. The
diagnostic `Number of language-specific files num=0` does not establish
dependency coverage.

## Limits and next step

The review is static. It did not build the derivation, inspect generated
wrappers or actual upstream desktop files, evaluate the flake, or compare
upstream source with package releases. No exploit was exercised. The current
helper and callers showed no critical issue; a separate authorized
build/artifact audit would be needed to validate generated files and upstream
inputs. No source files were changed.
