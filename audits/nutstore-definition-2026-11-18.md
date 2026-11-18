# Nutstore local definition audit — 2026-11-18

- Entity: `definition/home/pkgs/nutstore.nix` (P1).
- Audited declaration identity: SHA256
  `62854de183e38ba23c783470a6b3a4b96f19543f91240982fdb2f5b57d6ced63`.
- Declared package version: `6.4.3`; fixed source hash:
  `sha256-sG3NrWTP1joKztkNddzz8x1xPVg9qZIKlKI7tIw/2xI=`.
- Read-only identity check: the existing Nix store archive
  `/nix/store/yrsnp747xgikz98s2havzkb170q3qs58-nutstore_linux_dist_x86_64.tar.gz`
  returned the declared hash with `nix hash file`. The installed output
  `/nix/store/gcivwlnap9a44jxnwdngmafszmdxsiwp-nutstore-6.4.3` returned
  `sha256-6hzCsL7Who2dQq130AuZBpmuUDLWle0ZgXpbF3M8+s8=` with `nix hash path`.
- Status: **blocked**. The required sandbox review and external artifact scan
  did not complete, so there is no vulnerability conclusion or coverage claim.

The local definition was read as data. It fetches a proprietary tarball from
`pkg-cdn.jianguoyun.com`, copies its contents into the Nix output, extracts
native libraries from its client JAR, replaces a desktop entry command, and
wraps its Python daemon with Python GI, library, GStreamer, and path settings.
These observations identify review targets; they do not establish a finding.

The first required sandbox worker was interrupted because it issued shell
commands contrary to the repository's Nushell-only command policy. A fresh
worker launch with explicit Nushell instructions was denied by the execution
permission boundary. The existing archive was hashed and listed as data on the
host; no upstream code was executed and no scanner ran.
[Scanner evidence](nutstore-definition-2026-11-18-scanner.txt) records the gap.

No high or critical finding was substantiated. Noncritical issues were not
reviewed individually. The dedicated checkout remains at
`~/tmp/dotfiles-audit-nutstore-definition-20261118` for continuation; it has not
been cleaned up.

Next step: when the trusted `codex-sandbox` launch is permitted, resume this
entity with a Nushell-only worker, inspect the fixed archive as data, run an
applicable artifact or dependency scanner, then update the ledger and both
inventory files. The separate `package/nutstore` runtime entity remains pending.
