# Security audit report — package/scowl 2020.12.07

- Entity: `package/scowl` (assignment.json), priority 3
- Requested identity:
  `d35c489f11211f23491a8f83a067a92ad48ddfd30c7fbbfdd88f095d4830e599`
- Host release line: nixos-26.11 (coverage keyed to this release)
- Supplying package set: stable `nixpkgs`, locked rev
  `8ffbc60b79e394393670d18a3c9a6b3d72aac6eb` (narHash
  `sha256-gxzydX7Fzv05DYABur5VB/qZtNrj6lEris2qdD2IuaE=`)
- Declaration: `source/home/modules/cli-utilities.nix:51` —
  `pkgs.scowl # English words.` (plain stable nixpkgs package; no override, no
  wrapper, no `singleWordlist` selection; not passed through
  `lib/no-network.nix`, which is moot because the package ships no executables)
- Installed artifact:
  `/nix/store/wn70r44nlaiav8z2biq820qh8ffnarm4-scowl-2020.12.07`
- Audit date: 2026-12-07 (UTC)
- Reviewer: Kimi Code CLI (independent review per assignment)

## Scope

Exact upstream source at the recipe-pinned revision, the nixpkgs recipe at the
locked nixpkgs revision, the installed store artifact including all wordlist
files selected by `home/modules/cli-utilities.nix`, build/install hooks,
dependencies, credentials/data access, egress, persistence, privileges, and
sandbox boundaries. Upstream repository code was inspected as data only; no
upstream code was executed on the host.

## Evidence

### Identity and hashes

- Nixpkgs recipe (fetched from
  `NixOS/nixpkgs@8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`,
  `pkgs/by-name/sc/scowl/package.nix`):
  `fetchFromGitHub { owner = "en-wl"; repo = "wordlist"; rev = "rel-2020.12.07"; sha256 = "sha256-J61jhpnZcXMnoGlSuSCrKDZnnyp3Snjr+fUpTVKX64g="; }`.
- Upstream tag verified via `git ls-remote`: `refs/tags/rel-2020.12.07` = commit
  `5ef55f9c42730ebe4394a78b77855468a6f15dd2` (repository
  `https://github.com/en-wl/wordlist`).
- Freshly fetched GitHub archive of that tag unpacks to exactly the recipe's
  fixed-output hash: sha256 hex
  `27ad638699d9717327a06952b920ab2836679f2a774a78ebf9f5294d5297eb88` (SRI
  `sha256-J61jhpnZcXMnoGlSuSCrKDZnnyp3Snjr+fUpTVKX64g=`). Source-to-recipe
  provenance is exact; the pinned source is the genuine upstream release tag.
- GitHub tarball sha256:
  `99c4da4027bf5c82ca96238877f9fe5c8b5782c370ce05102f3f4f8c86f97ce4` (retrieved
  2026-12-07T20:27Z). The upstream SourceForge release tarball
  `scowl-2020.12.07.tar.gz` sha256:
  `5587667caa20c4891390c2d42dbb4d5c4c3f41bee77af1457ece3ba23fb859cc`.
- Installed artifact NAR sha256:
  `7cd815ca4fee2be2fd5c0035e17c6fc2e20c7e41e337a5923a64354af3b10514` (SRI
  `sha256-fNgVyk/uK+L9XAA14XxvwuIMfkHjN6WSOmQ1SvOxBRQ=`), computed with
  `nix hash path --type sha256` on the store path.
- The assignment identity `d35c489f...e599` could not be reproduced from any
  hash available to this audit (source tree, tarballs, artifact NAR all recorded
  above). It is recorded as an unverified harness digest, not as a mismatch of
  any verified input. See Limits.

### Recipe and build/install hooks (nixpkgs @ 8ffbc60b)

- `postPatch`: `substituteInPlace scowl/src/Makefile --replace g++ c++` only.
- Build deps: `unzip zip perl aspell dos2unix` (+ `libiconv` on non-Linux). No
  propagated/build/runtime outputs beyond data; the artifact has no runtime
  dependency closure of its own (no ELF executables, no RPATH, no wrappers).
- `preConfigure`: `patchShebangs .` and `PERL5LIB` pointed at the in-tree
  `varcon` directory.
- `postBuild`: builds aspell and hunspell dictionary data inside the source tree
  (`make aspell`, `make hunspell` in `scowl/speller`).
- `installPhase` (default variant, which is what the declaration selects):
  copies `scowl/speller/aspell` to `$out/lib/aspell`, `*.{aff,dic}` to
  `$out/share/hunspell`, symlinks `$out/share/myspell/dicts` to
  `$out/share/hunspell`, copies generated finals to `$out/share/scowl`, and runs
  the in-tree `./mk-list` Perl script to generate regional wordlists in
  `$out/share/dict`. All build and install steps run inside the Nix build
  sandbox; the only network operation is the fixed-output fetch of the source
  archive, hash-pinned.

### Upstream code review (data-only inspection of tag rel-2020.12.07)

- No `AGENTS.md`, package manifests, or lockfiles in the upstream tree.
- `scowl/mk-list`: Perl wordlist combiner; reads in-tree lists, no network, no
  subprocess execution, no filesystem writes outside its arguments.
- `scowl/speller/make-hunspell-dict`: dictionary builder; its `eval` acts only
  on locally constructed pipeline strings (`mk-list ... | ...`), writes only
  into the working directory; `zip` packaging is build-sandbox-internal and not
  part of the installed output.
- `scowl/speller/make-aspell-dict`, `munch-list`, `add-no-suggest`,
  `README_en.txt.sh`: same character — text processors over in-tree data.
- `scowl/src/*.cc` build tools: grep found no `system(`/`popen`/`exec*`/
  socket/`getenv`-driven access; wordlist processors only. One upstream template
  `lib/aspell/Copyright.sh` is installed into the artifact as inert data
  (heredoc text, no executable bit).

### Installed artifact content

- 646 files, 98,482,829 bytes; directories: `lib/aspell` (32), `share/dict`
  (237), `share/hunspell` (19), `share/scowl` (358).
- No executables, no setuid/setgid, no device files, no hardcoded absolute
  symlinks; the single symlink `share/myspell/dicts -> ../hunspell` is relative
  and inert.
- Wordlists selected by the declaration (whole default scowl output): all
  `share/dict` regional lists (american, british, british_s, british_z,
  canadian, australian at sizes 10–95, plus `.variants`, `.acceptable`,
  `.scrabble.txt`, `.txt`), `words.txt`, `words.variants.txt`,
  `words.scrabble.txt`, all `share/scowl/*` finals,
  `share/hunspell/en*.aff/.dic`, `lib/aspell/*`.
- Content spot checks: no control characters in any of the 646 files; no lines
  over 80 characters in sampled `share/dict`/`share/hunspell` files; `en.aff`
  contains only standard hunspell affix directives; `share/dict/words.txt`
  (123,382 lines) is a plain newline-delimited wordlist. SCOWL deliberately
  includes profanity/offensive-term lists (used for `NOSUGGEST` flags and as
  ordinary list data); this is expected upstream content, not a finding.
- External scanner: ClamAV 1.5.5 (databases retrieved 2026-12-07T20:29:14Z; main
  63 / daily 28204 / bytecode 339; 3,628,215 signatures) scanned the full
  artifact: 646 files, 0 infected, exit 0. See `scanner.txt`.

### Credentials, egress, persistence, privileges, sandbox boundaries

- The package installs only data; nothing executes at install (Nix sandbox) or
  runtime (consumers such as aspell/hunspell merely read the files).
- No credentials, no config paths, no environment harvesting, no network access,
  no IPC, no persistence or autostart mechanisms in the artifact or recipe.
- No privilege escalation surface: no setuid, no sudo/polkit references, no
  systemd units, no D-Bus services.
- The declaration does not wrap scowl with `lib/no-network.nix`; this is
  acceptable because the output contains no executables and therefore no network
  capability to restrict.

## Critical findings

None. No malicious behavior, critical vulnerability, or critical least-privilege
violation was identified within the recorded scope.

Non-critical findings were skipped per the audit protocol and are not
individually reported.

## Limits

- The assignment identity digest `d35c489f...e599` was not reproducible from the
  hashes computable in this workspace (source tree, both release tarballs,
  installed-artifact NAR hash all recorded above). No verified identity input
  conflicts; the digest is presumed to be computed by the harness from data not
  available here (for example a derivation-level or host-side digest).
- Static review of upstream build tooling was manual and grep-assisted, not a
  full semantic audit of every C++ tool; those tools run only at build time
  inside the Nix sandbox and do not ship in the artifact.
- ClamAV signature scanning covers known-malware signatures; it is not a
  vulnerability scanner. scowl has no dependency manifest, so
  vulnerability-database scanners have no supported input for this entity.
- `source/` was treated as a trusted snapshot and not re-hashed file by file;
  the declaration file itself was read directly.

## Next step

No remediation required. Record this audit as completed coverage for
`package/scowl` 2020.12.07 under nixos-26.11 / stable nixpkgs
`8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`; Codex integrates the result into the
durable inventory and ledger. Re-audit only if the version, source hash, recipe,
or enabled configuration changes.
