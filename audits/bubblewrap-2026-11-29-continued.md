# Bubblewrap 0.12.0 audit continuation

- Entity: `package/bubblewrap`, declared in `home/modules/development.nix`.
- Coverage key: `nixos-26.05`; stable `nixpkgs` revision
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`; upstream tag `v0.12.0` fetched
  with NAR `sha256-VnhJ5bej3/GTHcU8+AkyR7f3J0KKDuoc94SFxo4grhk=`; installed
  output `/nix/store/nnnh2ks97pxsv3cswhmvir8vzi0gc63m-bubblewrap-0.12.0`, NAR
  `sha256-vgxXkxZsOF362MyeCF3Qgi8pNZ0JxEk/0Tw4QAj6gyc=`; trusted launcher
  integration as reviewed in the [original report](bubblewrap-2026-11-17.md).
- Date: 2026-11-29 CST. Status: **completed for this exact identity and scope**.
  No confirmed high or critical issue was established.

The original required `codex-sandbox exec` worker inspected the fixed upstream
source, pinned recipe, installed binary and trusted launcher. The
[previous continuation](bubblewrap-2026-11-26-continued.md) used another bounded
worker and confirmed basic user/mount/network namespace behavior within the
trusted sandbox. Those reviews found no proven high or critical issue but could
not finish a vulnerability database scan. No new source or configuration
identity has been selected since those reviews.

This continuation ran Vulnix 1.12.4 through the installed trusted `sandbox`
launcher against the exact output's eight-path runtime closure, using a same-day
NVD cache. It exited 2 with one glibc 2.42-100 row and eight version-matched
CVEs. [Scanner evidence](bubblewrap-2026-11-29-continued-scanner.txt) records
the command, database retrieval time, exit and scope;
[JSON](bubblewrap-2026-11-29-continued-vulnix.json) is retained. These are
version matches, not eight confirmed exploitable Bubblewrap findings.

The glibc advisories require specific DNS resolver or deprecated printing calls,
`wordexp` flags, `ungetwc` encodings, `iconv` charsets, or an explicit width
greater than 1024 with `%mc` in a `scanf` format. Static imports from the exact
`bwrap` ELF show `__isoc23_sscanf` but none of the other named interfaces. Its
embedded strings contain no `%[width]mc` format; no qualifying dynamically
constructed format was established by the prior source review. The scanner
therefore establishes dependency exposure, while available call-path evidence
does not establish the high-score trigger in this package. This is a bounded
assessment, not a proof that every possible glibc behavior is unreachable.

The earlier launcher review documented shared networking and optional Nix-daemon
access as intentional behavior guarded by the trusted wrapper. The namespace
check did not test every kernel escape edge case. Lower-severity observations
were skipped in aggregate. The dedicated checkout was removed after evidence
archiving.
