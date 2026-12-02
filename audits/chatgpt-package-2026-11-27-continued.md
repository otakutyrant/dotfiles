# ChatGPT installed-package audit continuation

**Entity:** `package/chatgpt` 26.917.71314, installed Home Manager override.
**Status:** partial. **Evidence collected:** 2026-11-26 16:12–16:14 UTC (the
requested output filename is dated 2026-11-27). **Host release:** `nixos-26.05`;
stable nixpkgs lock revision `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`. Trusted
dotfiles checkout `756390439992d84555f901c2edc1730c1e127aa2`. Root `AGENTS.md`,
Nix controls, and relevant untrusted Moraxyc packaging files were read as data;
no malicious control instruction was identified. No app, upstream script, build,
or activation was run; source files were not edited.

## Exact artifact and provenance

The installed output
`/nix/store/4acxaa18pfv6d15mnzc1baxswrz57fyr-chatgpt-26.917.71314` has NAR hash
`sha256-WwC/aPBOdyuIlHavaeDjVdHKEzTDdRKrQnhMcDmJgUY=`. Its
`lib/chatgpt/resources/app.asar` has SHA-256
`4b3e6216a481c499f3175d18b867bba816b407a7efd4b37ebc23aa829f3f54de`, **exactly
the ASAR in the 2026-11-26 definition scan**. The saved component inventory has
SHA-256 `47db578608d3a03dbe3f062f9df3e67a1dc6a8220a64bd022e295ee4133a289b` and
lists 55 metadata files, 46 unique npm name/version pairs. The earlier scan also
recorded this exact installed output NAR hash, covering the unpacked metadata
from that output. Its OSV result is therefore reusable for those 46 identified
components, within its original scope. The copied raw SBOM and OSV JSON match
their prior recorded SHA-256 digests; the OSV JSON contains 46 package records
and no vulnerability entries.

Local recipe `home/pkgs/chatgpt.nix` is SHA-256
`c5d21bc5d71664f834a9f2755f4c7749920508f289be6b5fd9994405057cc0b8`. It pins
untrusted `Moraxyc/nixpkgs` revision `294e967ba4b504cec68ab969c8850f01dd8433c2`;
the available source tree `/nix/store/gx0gy2mnb6bicw8p0saxrpxlls19v7kc-source`
has the exact declared NAR hash
`sha256-jHCiuCFxgjf08Qv3pZEkr4AltnLA7HdNT1JaNy01pAc=`. Its `package.nix`,
`launcher.nix`, `source.json`, and `update.sh` were inspected as data. The
original x86_64 Debian source URL is
`https://persistent.oaistatic.com/codex-app-prod/linux/deb/pool/main/c/chatgpt/chatgpt_26.917.71314_amd64.deb`,
fixed hash `sha256-hR7Ci2W94v8dqfN9zfW24gqRXHVo+LLOmTwAQo8BiuU=` in both
`source.json` and the fetched-input derivation. The archive is absent here. The
2026-11-12 definition report records a prior hash verification of that archive;
publisher authenticity and full source-to-installed-output equivalence remain
unproven. The absent unoverridden base output is outside this installed-output
conclusion.

## Packaging and authority

The recorded Nix install copies only Debian `usr/*`, prunes other-platform
native prebuilds and musl modules, changes one glibc detection string in the
ASAR, links Nix `rg`, `tectonic`, and Node, then wraps a launcher. Debian
maintainer scripts are not invoked by this install. The separate `update.sh`
fetches appcast/APT metadata only when run manually; no installed automatic
update hook was found. The launcher creates and cleans version/source-keyed
writable bundled-plugin cache under `XDG_CACHE_HOME` (or `HOME/.cache`) and
launches Electron. Its cache cleanup uses recursive deletion within that cache;
this audit did not execute it.

The installed wrapper sets default `CODEX_HOME=/home/otakutyrant/.config/codex`
and `CODEX_ELECTRON_USER_DATA_PATH=/home/otakutyrant/.config/Codex`, points
resources at the installed output, and exposes Bubblewrap, coreutils, Node/npm,
and xdg-utils on `PATH`. The installed `codex` and `codex-code-mode-host` are
bundled executables. The desktop entry accepts URL and document handlers (`%U`).
The app can potentially reach user files and credentials through its profile,
bundled agents, plugins, browser automation, IPC/devices, and normal network
access. No package-level network, filesystem, or device confinement was
established. This is an authority description, not evidence of malicious access.
Static output inspection found no setuid/setgid file, service, timer, or socket;
runtime persistence and opaque app behavior were not verified.

## Findings and limits

No high or critical finding was evidenced in the inspected data or reusable OSV
coverage. Lower-severity findings skipped in aggregate: **0**. The 2026-11-26
OSV Scanner 2.3.3 result recognized 46 shipped npm packages and returned no
vulnerability entries; exact reuse details are in
[scanner evidence](chatgpt-package-2026-11-27-continued-scanner.txt). The
earlier Trivy scan of this output recognized zero language dependency files and
adds no dependency-vulnerability coverage.

**Partial** remains appropriate: opaque Electron, bundled Codex and code-mode
host, native libraries, JavaScript without package metadata, Nix closure
dependencies, runtime permission enforcement, and Debian-to-output equivalence
are not covered by the recognized-component scan. Preserve this workspace and
the prior reports for further artifact-specific review; do not promote this
package audit to completed coverage.
