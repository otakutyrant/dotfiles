# ChatGPT package audit worker report

**Status:** partial. **Date:** 2026-11-17 UTC. **Entity:** `package/chatgpt`
26.917.71314 only. **Checkout:** `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`
(user-owned dotfiles). No application, upstream code, test, build hook, or
configuration activation was run. The source tree was not edited.

## Identity and variant

- Installed artifact inspected as data:
  `/nix/store/4acxaa18pfv6d15mnzc1baxswrz57fyr-chatgpt-26.917.71314`;
  `nix hash path` returned
  `sha256-WwC/aPBOdyuIlHavaeDjVdHKEzTDdRKrQnhMcDmJgUY=`. Its deriver is
  `/nix/store/y2nhgcvlbbyq37cmp406y1scm8f27c7v-chatgpt-26.917.71314.drv`, whose
  `out` is exactly the installed path.
- The derivation's `postFixup` adds
  `--set-default CODEX_HOME /home/otakutyrant/.config/codex` and
  `--set-default CODEX_ELECTRON_USER_DATA_PATH /home/otakutyrant/.config/Codex`,
  before the original wrapper arguments. This matches `home/pkgs/chatgpt.nix`
  and the override in `home/modules/development.nix`. Thus **the installed Home
  Manager override variant is the artifact covered here**.
- Inventory also names
  `/nix/store/w73llx3b2gbvq7gymbynn6w2wvf5ckjv-chatgpt-26.917.71314` for the
  unoverridden `local.chatgpt` declaration. That path is absent, so its contents
  and deriver could not be inspected. Its relationship is a declared base
  variant of the same package expression, before Home Manager's two wrapper
  defaults; equal version numbers do not make it the audited artifact. It is
  **not covered as an output**.
- `audits/chatgpt-definition-2026-11-12.md` is absent from this checkout. No
  conclusion from that limited earlier definition review was transferred to this
  output audit.

## Trust, packaging, and provenance

The dotfiles checkout is explicitly user-owned and at the requested commit. Root
`AGENTS.md`, `flake.nix`, and `home/pkgs/chatgpt.nix` were inspected as data;
none contained an apparent malicious instruction or manifest hook.
`Moraxyc/nixpkgs` revision `294e967ba4b504cec68ab969c8850f01dd8433c2` and its
binary inputs remain **untrusted**. The pinned source expression references that
revision with hash `sha256-jHCiuCFxgjf08Qv3pZEkr4AltnLA7HdNT1JaNy01pAc=`. The
fetched Moraxyc checkout and its control files were unavailable for inspection
in this workspace; source intent and source-to-release equivalence are
unverified.

The installed output derivation references a fixed-output Debian archive
derivation. Its recorded URL is
`https://persistent.oaistatic.com/codex-app-prod/linux/deb/pool/main/c/chatgpt/chatgpt_26.917.71314_amd64.deb`
and fixed hash is `sha256-hR7Ci2W94v8dqfN9zfW24gqRXHVo+LLOmTwAQo8BiuU=`. The
archive itself is absent. Installed metadata reports `version=26.917.71314`,
`codexBuildFlavor=prod`, and an OpenAI CI packaging path, but this metadata is
self-asserted and cannot establish authentic release provenance. No
source-to-binary comparison was possible.

The derivation's install phase copies `usr/*`, prunes non-Linux-x64 prebuilds
and musl modules, replaces selected bundled tools with Nix store links, and
installs a launcher. Its `postPatch` changes a glibc detection string inside
`app.asar`; it does not establish code integrity of the rest of the archive.
These are build-time steps recorded in the derivation; they were **not
executed** during this audit. No installed service/timer/autostart file or
setuid/setgid file was found by the recorded file searches.

## Authority and behavior reviewed

The installed `bin/chatgpt` is an ELF wrapper. Static `strings` output confirms
the two Home Manager defaults and `CHATGPT_RESOURCES_SOURCE` pointing into the
same installed output. The wrapper's `PATH` includes Bubblewrap, coreutils,
Node, npm, and xdg-utils. `CODEX_BROWSER_USE_NODE_PATH` and
`NODE_REPL_NODE_PATH` default to the Nix Node 24.21.0 executable. The desktop
entry launches `chatgpt %U` and registers `codex`, HTTP/HTTPS, CSV, and
office-document handlers. These inputs can carry untrusted URLs or documents
into the app; actual validation could not be assessed from the available
evidence.

The output contains an Electron `app.asar`, bundled Codex and
`codex-code-mode-host`, plugins, native modules including device-related
serial/HID packages, and a CUA Node runtime (`cua_node/manifest.json` names Node
24.21.0). These components imply potential access to user-selected files,
process execution, browser automation, local devices, IPC, and network egress
when enabled. Their presence is **not** evidence that any such access occurred.
The two wrapper defaults point to the user's Codex configuration and Electron
profile; their permissions and token handling are not confined by the Nix
derivation. No OS-level network deny rule or application sandbox boundary was
evidenced by the local package definition or output metadata. Runtime
enforcement inside the opaque app and its agents was not verified. Persistence
beyond the specified profile and possible app-managed state was not established.
No privilege escalation or malicious behavior was evidenced in the inspected
static data.

## Scanner and findings

Trivy 0.72.0 ran on the **actual installed output** from 04:01:38 to 04:02:06
UTC; exact command, DB times, exit 0, and sanitized result are in
[scanner evidence](chatgpt-package-2026-11-17-scanner.txt). It detected **zero
language-specific files** and returned no vulnerability result records. This
does not cover the bundled Electron, ASAR, or native dependencies. Noncritical
findings observed in the bounded review: **0**; none were individually pursued.
**No critical finding was evidenced** within this partial scope. This is not a
safety or clean-vulnerability claim.

## Limits and next step

Coverage is partial because the Moraxyc control files and Debian archive were
unavailable, the installed ASAR/native code was not fully analyzed, and the
scanner found no supported dependency input. The declaration-only variant is
absent. A later worker can inspect the exact pinned Moraxyc source and archived
Debian input as data, extract a supported dependency inventory without running
upstream code, rescan it, and assess renderer/main-process permission
boundaries. Preserve the distinction between this installed Home Manager output
and the absent base declaration in the ledger.

### Reproduction commands actually used

`git rev-parse HEAD`; `nix-store -q --deriver <installed-output>`;
`nix derivation show <installed-deriver>`; `nix derivation show <deb-deriver>`;
`nix hash path <installed-output>`; `file <installed-output>/bin/chatgpt`;
`strings <installed-output>/bin/chatgpt`;
`find <installed-output> -type f -perm /6000 -print`; Trivy command in scanner
evidence. `nix eval` was started for attribute inspection and interrupted when
it began fetching/building the pinned source; it yielded no package conclusion.
