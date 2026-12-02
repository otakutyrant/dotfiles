# Codex 0.163.0: focused gix and ZIP advisory triage

**Date:** 2026-11-28 UTC. **Entity:** `package/codex`, host `nixos-26.05`,
pinned upstream source `codex-83086188ae0614bd882818ff1aa23f3194962012` (commit
`83086188ae0614bd882818ff1aa23f3194962012`). **Result:** No confirmed high or
critical Codex issue in the paths reviewed. This is a bounded static
continuation, not a completed package audit.

## Evidence and limits

I read the checkout's root [AGENTS.md](AGENTS.md), the retained
[audit worker report](audits/audit-worker-report-2026-11-27.md),
[Trivy evidence](audits/scanner-evidence-2026-11-27.txt),
[Cargo scan](audits/trivy-cargo-2026-11-27.json), and
[vulnix output](codex-vulnix.json) as data. The requested
`audits/codex-package-2026-11-27-continued.md` does not exist in this checkout
or elsewhere under `~/tmp` found by filename search. The worker report is
partial and supplies the prior identity and scanner context; its claims are not
promoted to new coverage here. The archived Trivy 0.72.0 scan covered the exact
Cargo.lock, not the shipped machine-code call graph. `codex-vulnix.json`
contains Nix closure matches and was not used as proof of runtime reachability.

This review read exact source and manifests only. No upstream code, test, build,
installer, downloaded artifact, or repository command ran. No new scanner ran.
The previously retained report says the Nix recipe ships `codex-cli`,
`codex-code-mode-host`, and `codex-voice-host`; the
[CLI manifest](codex-83086188ae0614bd882818ff1aa23f3194962012/codex-rs/cli/Cargo.toml)
links both `codex-core-plugins` (line 45) and `codex-memories-write` (line 58).
Direct source searches below include production and test Rust files; absence in
that larger set supports absence in the shipped subset, but no binary
disassembly or dynamic validation was performed.

## Gix high leads

**Submodule and checkout advisories:** The archived scan lists `CVE-2026-40034`,
`GHSA-fr8x-3vfx-f45h`, `GHSA-p3hw-mv63-rf9w`, and `GHSA-pg4w-g64p-qwhj` for
`gix` 0.81.0 / `gix-validate` 0.11.0, plus `CVE-2026-44471` for `gix-fs` 0.19.2.
Their described chains require processing submodules or checking out an
attacker-controlled tree. The
[upstream submodule advisory](https://github.com/GitoxideLabs/gitoxide/security/advisories/GHSA-f26g-jm89-4g65)
specifically identifies `gix_submodule::File::update` / `Submodule::update` and
a partially initialized submodule. Codex's workspace
[gix declaration](codex-83086188ae0614bd882818ff1aa23f3194962012/codex-rs/Cargo.toml)
at line 382 disables default features and enables `sha1`;
[git-utils](codex-83086188ae0614bd882818ff1aa23f3194962012/codex-rs/git-utils/Cargo.toml)
is the only workspace crate declaring `gix` directly. A source-wide Rust search
found no `Submodule::`, `.submodules(`, `.submodule(`, `gix::clone`, or
`gix::fetch` call.
[baseline.rs](codex-83086188ae0614bd882818ff1aa23f3194962012/codex-rs/git-utils/src/baseline.rs)
contains the production `gix::` calls: opening or initializing a Git baseline
(lines 84, 98, 108), writing trees/blobs and a commit (lines 137–225), and
reading HEAD trees/blobs (lines 229–253, 433–435). It calls neither a submodule
method nor a gix checkout API. The observed call paths do **not** establish
reachability of these submodule or checkout advisories in shipped Codex targets.
This is a source-path conclusion, not a claim that their locked versions are
fixed.

**Pack advisory `GHSA-x494-mj8g-cj27`:** The
[upstream advisory](https://github.com/GitoxideLabs/gitoxide/security/advisories/GHSA-x494-mj8g-cj27)
describes panic or excessive allocation when crafted pack data is handled during
clone/fetch. The gix call search found no Codex `gix` clone/fetch or
pack-writing/import call. Codex instead invokes the installed Git executable for
curated-plugin fetch/reset in
[startup_sync.rs](codex-83086188ae0614bd882818ff1aa23f3194962012/codex-rs/core-plugins/src/startup_sync.rs)
lines 185–291; that path does not use gix-pack. A narrower residual path exists:
the shipped app server calls `codex_memories_write::start_memories_startup_task`
at
[turn_processor.rs](codex-83086188ae0614bd882818ff1aa23f3194962012/codex-rs/app-server/src/request_processors/turn_processor.rs)
line 707;
[phase2.rs](codex-83086188ae0614bd882818ff1aa23f3194962012/codex-rs/memories/write/src/phase2.rs)
lines 59–76 chooses a `codex_home` memory directory and prepares its baseline,
then line 123 requests a diff.
[workspace.rs](codex-83086188ae0614bd882818ff1aa23f3194962012/codex-rs/memories/write/src/workspace.rs)
lines 15–30 delegates to the gix baseline. `ensure_git_baseline_repository`
preserves an existing usable `.git` at
[baseline.rs](codex-83086188ae0614bd882818ff1aa23f3194962012/codex-rs/git-utils/src/baseline.rs)
lines 78–89; later `head_tree_id`, `find_tree`, and `find_blob` read its objects
(lines 229–253, 433–435). A locally planted packed object under that private
memory baseline might therefore reach some gix-pack decoding. I did not verify
whether the advisory's exact delta/header functions are reached by these object
reads, whether an attacker can place such a pack there without already
controlling Codex state, or whether this would exceed that attacker's existing
capability. **Gap; no confirmed high Codex vulnerability.**

## Critical ZIP advisory `CVE-2026-115905` / `GHSA-m665-v7pm-7grj`

The
[zip-rs advisory](https://github.com/zip-rs/zip2/security/advisories/GHSA-m665-v7pm-7grj)
describes a _two-reader_ interpretation conflict: a `ZipArchive` reader approves
a central-directory filename, while `ZipStreamReader` extracts using a different
local-header filename. Codex's only production ZIP import is `ZipArchive` at
[startup_sync.rs](codex-83086188ae0614bd882818ff1aa23f3194962012/codex-rs/core-plugins/src/startup_sync.rs)
line 19. The HTTP zipball and backup-archive paths pass their bytes to
`extract_zipball_to_dir` at lines 333 and 357. That function constructs
`ZipArchive`, iterates `by_index`, checks each `enclosed_name`, drops the
archive root component, and constructs the output path from that name (lines
1041–1070). It creates directories/regular files and copies entry data to those
paths (lines 1071–1101). It does not call `ZipStreamReader::extract` or reparse
the archive after approval. A source-wide Rust search found no
`ZipStreamReader`, `read_zipfile_from_stream`, or `zip::unstable::stream`
reference.

**Conclusion:** The exact dual-header overwrite chain in the critical advisory
is excluded by the observed Codex extraction path: both path selection and data
reading use the same `ZipArchive::by_index` entry, with no local-header-based
extraction sink. Locked `zip` 2.4.2 remains in the advisory's affected range,
but its presence is not a confirmed critical Codex exploit. This static
conclusion does not assess other ZIP advisories, archive resource exhaustion,
binary behavior, or a separate downstream consumer of the extracted files.

## Reproduction and remaining work

The decisive read-only searches were
`rg -n 'gix::|gix_|ZipArchive|ZipStreamReader|read_zipfile_from_stream|by_index' <source>/codex-rs --glob '*.rs'`,
`rg -n -F -e 'Submodule::' -e '.submodules(' -e '.submodule(' -e 'gix::clone' -e 'gix::fetch' <source>/codex-rs -g '*.rs'`,
and
`rg -n -F -e 'ZipStreamReader' -e 'read_zipfile_from_stream' -e 'zip::unstable::stream' <source>/codex-rs -g '*.rs'`;
the last two produced no matches (exit 1). `<source>` denotes
`codex-83086188ae0614bd882818ff1aa23f3194962012`. Specific positive call sites
are linked above. These were source reads through Nushell; no
repository-controlled command ran.

To close the remaining gix-pack gap, inspect the exact vendored `gix`/`gix-pack`
0.81.0/0.68.0 object-read path for `find_tree`/`find_blob` with packed objects,
and separately establish whether the private memory `.git` can contain
attacker-controlled pack bytes in the supported threat model. A sandboxed,
non-production fixture could validate this; none was run here. The archived
hickory, openssl, other ZIP, and Nix closure leads remain outside this requested
focused triage. Non-critical findings were skipped in aggregate. No source edit
or unrelated audit was performed.
