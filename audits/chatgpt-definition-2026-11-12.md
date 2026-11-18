# ChatGPT Nix package audit — 2026-11-12

**Scope:** `chatgpt.nix`, the four pinned upstream packaging files, exact
derivation
`/nix/store/mdfln4yp3rmg7bga5z8yygrv7ns1czvr-chatgpt-26.917.71314.drv`, and its
x86_64 Linux `.deb` input. Files were treated as data; no upstream script or
application binary was run. No inputs were edited.

**Assessment:** No malicious packaging behavior or confirmed critical
vulnerability found. The opaque, bundled Electron/Codex binaries remain a
material visibility limit. Non-critical scanner findings: **0** (scanner
recognized no language dependency files, so this is not a clean bill of health).

## Provenance and integrity

- `chatgpt.nix` fetches `Moraxyc/nixpkgs` commit
  `294e967ba4b504cec68ab969c8850f01dd8433c2` with fixed NAR hash
  `sha256-jHCiuCFxgjf08Qv3pZEkr4AltnLA7HdNT1JaNy01pAc=`. Local `package.nix`,
  `launcher.nix`, `source.json`, and `update.sh` matched raw files at that
  commit byte for byte. The full GitHub archive NAR hash was not independently
  recomputed.
- The specified derivation selects `chatgpt_26.917.71314_amd64.deb` from
  `https://persistent.oaistatic.com/codex-app-prod/`. Its fetched 402 MiB input
  hashes to `sha256-hR7Ci2W94v8dqfN9zfW24gqRXHVo+LLOmTwAQo8BiuU=`, matching both
  `source.json` and the fixed-output fetch derivation. This proves consistency
  with the pin, not publisher authenticity beyond HTTPS and the pinned upstream
  metadata.

## Install, launch, and privilege behavior

- The Linux derivation extracts the `.deb`, copies `usr/*`, patches a fixed
  string in `app.asar`, removes unused native prebuilds, substitutes Nix
  `tectonic`, `rg`, and Node links, and installs a wrapped launcher. It retains
  bundled `codex` and `codex-code-mode-host`; `codex = null` disables
  substitution with nixpkgs Codex. The output is not stripped. It does not run
  the Debian `postinst`, `prerm`, or `postrm` scripts.
- The upstream Debian `postinst`, if installed through Debian tooling, writes an
  APT source and signing key and handles an AppArmor profile marked
  `flags=(unconfined)`. These are **outside this Nix install path** because only
  `usr/*` is copied. The extracted input has no setuid/setgid files, and no
  system service or socket file was found.
- The launcher creates a version/source-keyed writable cache under
  `${XDG_CACHE_HOME:-$HOME/.cache}/chatgpt/bundled-plugins`, copies bundled
  plugin resources there, and removes lock-aware obsolete caches and abandoned
  staging directories. It then starts the Electron binary with normal user
  privileges. The wrapper adds runtime tools to `PATH` and optional default
  `CODEX_HOME` and profile variables when supplied by the caller. The
  application and bundled agents can access the user's files, secrets available
  to the user, and network subject to their runtime permissions; this package
  definition does not impose an application sandbox.
- Network use in the package definition is limited to fixed-output source
  fetching. `update.sh` contacts the upstream appcast/APT metadata only when
  manually run; it was not run here. Normal ChatGPT application networking is
  expected, but opaque binary behavior was not dynamically assessed. No
  hard-coded credential was identified in the reviewed Nix/launcher text. The
  Debian control script embeds a public repository signing key, not a private
  secret.

## Scanner

Trivy 0.76.2 scanned the extracted, hash-verified `.deb` files for
vulnerabilities and exposed secrets. Both commands exited 0 and returned zero
results; Trivy reported **0 language-specific files**, so it did not assess the
embedded `app.asar`, native binaries, or bundled Codex for CVEs. Database update
time: `2026-11-12T12:59:19.777478911Z`. Exact commands, status, and sanitized
output are in `scanner-evidence.txt`. The other architecture pins were not
downloaded or scanned.
