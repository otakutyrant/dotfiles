# Continued audit: `package/opencode` 2.0.32

Date: 2026-11-27. Status: **partial**. Host release `nixos-26.05`; supplier
`nixpkgs-unstable` at locked revision
`02c087f3fe673c9e317f206a627cb6b910336dbe`. Current NixOS package-set evaluation
selects `/nix/store/9ysv2ynpka84idp745mcd8l0ayc2f102-opencode-2.0.32`, NAR
`sha256-6jriTzAGqotLRx9YkAIHoNTamWJzMH0VdLNPbxNDMnY=`, matching the
[prior partial review](opencode-2026-11-17.md). The pinned `v2.0.32` source at
`/nix/store/8ikp8slnxq9xw7qd1x1qjf8lzq8mr718-source` was realized through the
trusted sandbox; NAR `sha256-KATNzF7z3PoUo30KC13Gm8uC6HA2a9bmJCZRfqY5D44=`. Its
root `bun.lock` SHA-256
`9d78379cd264584a495440a217b9d2ecab524c9a56f7f8b4b5bed3926daa330d` matches the
earlier scan identity. The local declaration remains
`home/modules/development.nix` selecting `pkgs.unstable.opencode`.

The dedicated checkout `~/tmp/dotfiles-audit-opencode-20261127` and trusted
`codex-sandbox exec` worker were used. The worker inspected the selected output,
locked unstable revision, recipe, source identity, wrapper and package layout as
data, then stopped at the model usage limit before finishing its new source
review. The prior trusted worker already reviewed this same exact output and
lock, so its narrower [finding assessment](opencode-2026-11-17.md) is retained
without extending its scope. The upstream source is untrusted: root and CLI
`AGENTS.md` and package scripts were inspected as data; their development
commands were not followed, and no malicious control file was established. No
upstream code, lifecycle script or installed CLI was executed.

OSV-Scanner 2.3.3 successfully scanned the pinned root `bun.lock` inside the
trusted sandbox using its offline npm database. It parsed 3,288 lock entries and
reported 2,640 package/version records, including 71 affected records and 378
package/advisory matches. The scanner's exit 1 means it found advisories; its
database did not expose an update timestamp, and retrieval occurred on
2026-11-27. The root monorepo lock includes development and unrelated
workspaces. Neither this scan nor the installed ELF supplies an exact
embedded-component SBOM, so scanner-rated severe entries cannot be asserted to
be installed or reachable in the selected CLI. The previously recorded severe
advisory leads remain unconfirmed; no new high or critical issue was established
by this continuation. Lower observations were skipped in aggregate. The
[scanner evidence](opencode-2026-11-27-continued-scanner.txt),
[OSV JSON](opencode-2026-11-27-continued-osv.json), and
[stderr](opencode-2026-11-27-continued-osv-stderr.txt) preserve the run.

Coverage remains partial: source-to-ELF membership and dependency provenance are
unverified, and the stopped worker did not finish fresh capability-path
analysis. The earlier review of CLI file/process/network/credential authority
and trusted sandbox wrapper applies to this unchanged identity but does not
prove safety. No source or configuration changed. Retain the workspace. Next
step: extract or reconstruct a selected-ELF SBOM, map the severe lock advisories
to actual reachable code, and finish a bounded source and runtime-boundary
review.
