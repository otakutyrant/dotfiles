# Clipcat local definition audit

**Entity:** `definition/home/pkgs/clipcat.nix` only **Audit date:** 2026-11-17
UTC **Disposition:** Static review complete within the requested scope; no
critical or high-risk issue identified. Build and runtime behavior remain
unverified by request.

## Exact identity and provenance

| Input             | Verified identity                                                                                                                                                                                                           |
| ----------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Dotfiles checkout | commit `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`; clean before this report                                                                                                                                                 |
| Local derivation  | `home/pkgs/clipcat.nix`, SHA256 `dbf9ad3bea486d552c8774194d4b67744f1f77887eff6e58e77bd8448d5e845f`                                                                                                                          |
| Applied patch     | `home/pkgs/clipcat-wl-clipboard-rs-0.9.4.patch`, SHA256 `35fbd8999904f652814227def8bb936de0bcc00a34e7becf38a0d6a18beea8e3`                                                                                                  |
| nixpkgs           | locked commit `cd4ea8d57de16f4810bc5f14207bac45fbf19f67` (`NixOS/nixpkgs`); its Clipcat package is v0.25.0                                                                                                                  |
| Clipcat upstream  | [`xrelkd/clipcat` v0.25.0](https://github.com/xrelkd/clipcat/tree/v0.25.0), tag commit `d0d5f64690b1fef34003c66f6a44be560e0ae317`; untrusted because the owner is not `otakutyrant`                                         |
| Upstream source   | GitHub tag archive extracted under `~/tmp/clipcat-audit-upstream-v0.25.0-20261117/clipcat-0.25.0`; `nix hash path` matched nixpkgs' fixed source hash `sha256-ht+9TFugVckj5xCCHgwPHbXqeJRBP4MzBROMBIbYAYI=` before patching |
| Patched lockfile  | SHA256 `56578f5a8aae3d5d8cd1e4d1151a1270d69cdf32e4dddbad88e510bde50f9182`; original lockfile SHA256 `f30221be202bee449f40e073580a7ec3e84245906ac50e3d0338ae9a13dd018e`                                                      |

The upstream `AGENTS.md`, root and member Cargo manifests, and the published
crate manifests were inspected as data. No malicious control instruction or
manifest entry was found. The archive contained five Clipcat `build.rs` files:
four call `shadow-rs` to generate version metadata; the protocol crate invokes
`tonic-prost-build`/`protoc` on three repository `.proto` files. No Git or
alternate registry dependency, manifest patch, or replacement entry was found.
No upstream code, build, lifecycle script, or nested agent ran.

## Derivation and patch review

The local derivation passes nixpkgs' Clipcat source through `applyPatches`, then
overrides `src` and replaces `cargoDeps` with `rustPlatform.fetchCargoVendor`
using fixed hash `sha256-57fxsvFAJX59zYJBJ1Ddhue/TiKSPYxhEJ1MoUphvUc=`. This
avoids retaining the vendor set calculated for the original lockfile. It
inherits the remaining nixpkgs build settings, including `protobuf` and
`installShellFiles`, two X11 test skips, and a `postInstall` step that invokes
the newly built Clipcat binaries to generate completions. Those build and
install hooks are executable and were reviewed as source, not run. The vendor
hash itself was not independently realized or checked because builds were
excluded.

The local patch changes only the `wl-clipboard-rs` lock entry from 0.9.3 to
0.9.4 and its crates.io checksum. Downloaded crate archives match both lockfile
checksums: 0.9.3
`e9651471a32e87d96ef3a127715382b2d11cc7c8bb9822ded8a7cc94072eb0a3`; 0.9.4
`4d7888ccd4896447b2d14d3a9350a85df2aeb6f181e2e7a31349d104ac46cac1`. `arboard`
3.6.1 permits `wl-clipboard-rs` 0.9.x, and Clipcat's own clipboard crate also
directly uses it. No other lockfile package or dependency edge changed. The
published 0.9.4 crate also introduces a watch API and password-manager MIME hint
handling, but Clipcat's local patch does not call those new APIs or set the
sensitive flag.

The relevant 0.9.4 change treats a broken pipe from a clipboard requester as a
normal early close, rather than recording an error that ends serving. This is
consistent with the derivation comment about abandoned large-image reads. The
paste path keeps its Wayland receive/roundtrip lifecycle and now avoids choosing
a password-manager hint ahead of actual content. Clipcat republishes text/images
through `arboard` on a setter thread and listens through `wl-clipboard-rs`; the
change affects user-session clipboard data and the compositor connection. Static
inspection found no new credential, filesystem, network, device, or privilege
access in the patch or derivation. Clipboard contents are inherently sensitive;
persistence and daemon policy belong to the separate runtime-configuration
entity.

## Rust graph and scanner

The patched `Cargo.lock` contains 630 package entries.
[`OSV-Scanner` v2.7.1](https://github.com/google/osv-scanner/releases/tag/v2.7.1)
scanned that exact file inside the trusted Bubblewrap launcher, with no call
analysis or dependency resolution and no build scripts. The scan found 23
affected package entries and 27 distinct advisory IDs (29 package/advisory
occurrences). The scanner exits 1 when advisories are found. The high CVSS XML
and Markdown parsing advisories occur through `wayland-scanner`, `clap_derive`,
`prost-build`, or a Windows-only notification dependency; their malicious
document prerequisites do not apply to the reviewed Linux clipboard runtime
path. A `libz-sys` build-output advisory requires a build environment containing
secrets; no build ran here, and the reviewed Nix build path does not
intentionally supply secrets. Other findings were noncritical in this entity's
context and were aggregate-skipped without remediation or individual reporting.

The scanner covers known advisories for the locked Rust package versions as
retrieved at scan time. It does not establish which optional features or
target-specific packages are compiled, whether an advisory's affected API is
called, Nix vendor-hash correctness, binary provenance, or absence of
unpublished vulnerabilities. See
[sanitized scanner evidence](clipcat-definition-2026-11-18-scanner.txt).

## Boundaries and limitations

- Upstream source and crate downloads remain under
  `~/tmp/clipcat-audit-upstream-v0.25.0-20261117/`, retained as requested. The
  full scanner JSON remains there for reproducibility; the root evidence file
  contains only aggregate findings.
- No build, test, live clipboard interaction, package activation, or Nix vendor
  realization was performed. Thus the fixed vendor hash and the asserted
  improvement under large-image paste/abandoned-reader conditions are supported
  by source inspection, not execution.
- This audit does not cover Clipcat daemon settings, service permissions,
  history persistence, or full package runtime configuration. No dotfiles
  source, inventory, or ledger file was edited.
