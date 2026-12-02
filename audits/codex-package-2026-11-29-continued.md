# Codex 0.163.0 package audit continuation

- Entity: `package/codex`, base CLI from `nixpkgs-unstable`; Home Manager
  wrapper is a separate entity.
- Identity: `nixos-26.05`; unstable revision
  `02c087f3fe673c9e317f206a627cb6b910336dbe`; upstream source commit
  `83086188ae0614bd882818ff1aa23f3194962012`, NAR
  `sha256-Fa9dfiGJy+uqSF4A0EM6AQQhhjQdu+jfhKzqXid9PNA=`; Cargo.lock SHA-256
  `17cdd862471774ba7aef836aaf0a0a3ed76bd23e503b1fc7278c89d1f2719d03`; installed
  output `/nix/store/03h8zqzsxqrvlr143r5h2vzzx8mhqp95-codex-0.163.0`, NAR
  `sha256-wAxtoAMxGq7uUcwTJdQZlbcOCecdeYO0Zj1+zgOey70=`.
- Date: 2026-11-29 CST. Status: **partial**. No confirmed high or critical issue
  was established in the reviewed paths.

The [prior package review](codex-package-2026-11-27-continued.md) scanned the
exact Cargo.lock and identified a critical `zip` dependency advisory plus
high-scoring crate leads, without proving application exploitability. This
continuation ran Vulnix 1.12.4 through the installed trusted `sandbox` against
the exact Nix runtime closure, producing ten package rows. The
[scanner evidence](codex-package-2026-11-29-continued-scanner.txt) records
command, cache time, exit and coverage;
[JSON](codex-package-2026-11-29-continued-vulnix.json) is retained.

A bounded `codex-sandbox --no-nix-daemon exec` worker in dedicated
`~/tmp/dotfiles-audit-codex-package-20261127` traced `gix` and `zip` APIs in the
pinned upstream source. Its
[separate report](codex-package-2026-11-29-continued-worker.md) found no
production call to the `gix` submodule, checkout, clone or fetch operations
required by several high-scoring advisories. The critical `zip` dual-header
advisory requires a central-directory check followed by a local-header-based
extraction reader; the observed Codex plugin extractor uses
`ZipArchive::by_index` for both its checked path and data and does not invoke
the streaming reader. That specific critical chain was not established. `gix`
reads Codex's private memory-baseline Git objects, leaving packed-object parsing
and attacker control of that private baseline unverified. Noncritical
observations were skipped in aggregate.

Other Cargo high leads (Hickory, OpenSSL, ZIP) and native closure leads still
need scoped call-path checks. The Nix closure matches do not prove loaded code.
No untrusted source or CLI was executed on the host; the dedicated workspace is
retained. This continuation does not promote the whole package audit to
completed coverage.
