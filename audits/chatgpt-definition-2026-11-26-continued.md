# ChatGPT package definition continuation — 2026-11-26

**Entity:** `definition/home/pkgs/chatgpt.nix`. **Status proposed:** completed
for the recorded package-definition scope. **Host release:** `nixos-26.05`.
**Supplying set:** stable `nixpkgs` revision
`cd4ea8d57de16f4810bc5f14207bac45fbf19f67`, using `final.callPackage`.

The local recipe is still SHA-256
`c5d21bc5d71664f834a9f2755f4c7749920508f289be6b5fd9994405057cc0b8`. It pins
`Moraxyc/nixpkgs` revision `294e967ba4b504cec68ab969c8850f01dd8433c2`, fetch
hash `sha256-jHCiuCFxgjf08Qv3pZEkr4AltnLA7HdNT1JaNy01pAc=`, and ChatGPT
`26.917.71314` x86_64 Debian input hash
`sha256-hR7Ci2W94v8dqfN9zfW24gqRXHVo+LLOmTwAQo8BiuU=`. The prior
[definition report](chatgpt-definition-2026-11-12.md) covers recipe, upstream
packaging, Debian controls, launcher, source hash, and privileges. This
continuation addresses its empty dependency-scan input. The separate
[installed-package review](chatgpt-package-2026-11-17.md) remains partial and is
not promoted by this report.

The required Codex worker ran from the dedicated trusted dotfiles checkout at
`/home/otakutyrant/tmp/dotfiles-audit-chatgpt-definition-20261126` through
`codex-sandbox --no-nix-daemon exec`. The worker treated repository controls and
the pinned upstream material as data. Its model session ended on a usage-limit
error before writing its final report. Before that error it generated a
component inventory and ran OSV Scanner. The coordinator inspected the generated
evidence and repeated the scanner command through the trusted generic
`sandbox --no-nix-daemon` launcher. No additional model review was credited.
Kimi was skipped because no quota/status evidence was available without spending
a model call.

The worker parsed package metadata from the **installed** `app.asar` and
`app.asar.unpacked` of
`/nix/store/4acxaa18pfv6d15mnzc1baxswrz57fyr-chatgpt-26.917.71314`, whose prior
recorded Nix path hash is `sha256-WwC/aPBOdyuIlHavaeDjVdHKEzTDdRKrQnhMcDmJgUY=`.
The ASAR SHA-256 is
`4b3e6216a481c499f3175d18b867bba816b407a7efd4b37ebc23aa829f3f54de`. It found 55
shipped `package.json` files and 46 unique npm package/version pairs. The
[component source inventory](chatgpt-definition-2026-11-26-continued-components.json)
includes the metadata paths and hashes; the
[CycloneDX SBOM](chatgpt-definition-2026-11-26-continued-sbom.json) is the exact
scanner input. This is the installed Home Manager override artifact, which
shares the package-definition input but has additional launcher defaults; the
unbuilt base output was not inspected.

OSV Scanner 2.3.3 accepted the SBOM, explicitly reported **46 packages**, and
returned no vulnerability entries for those versions. The
[scanner evidence](chatgpt-definition-2026-11-26-continued-scanner.txt) contains
the exact successful command, retrieval time, status, and hashes;
[raw JSON](chatgpt-definition-2026-11-26-continued-osv.json) preserves the 46
recognized packages. No high or critical match was identified in this supported
component set. Non-critical findings skipped in aggregate: zero.

**Limits:** Package metadata in the shipped ASAR is only a subset of the
application. OSV did not identify the versions or vulnerability status of opaque
Electron, bundled Codex, other native binaries, bundled JavaScript without
package metadata, or Nix closure dependencies. No app or upstream script was run
and no exploit or live permission test was performed. The Debian input was
hash-verified in the prior report but was absent for this continuation; the
installed output was used for this scan. The upstream package source and binary
remain untrusted, despite fixed hashes. No source-to-release build reproduction
was performed. The result means no critical issue was identified within the
recorded definition and identified npm-component scope, not that the application
is safe.

After the evidence was preserved and the coordinator accepted the bounded
completed status, the dedicated workspace was inspected and removed with
`rm -r -- /home/otakutyrant/tmp/dotfiles-audit-chatgpt-definition-20261126` at
approximately 2026-11-26 13:04 UTC. Its absence was verified. The separate
`package/chatgpt` partial audit still needs its own installed-artifact and
runtime coverage decision.
