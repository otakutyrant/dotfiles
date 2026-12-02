# AccountsService 23.13.9 audit continuation

- Entity: `package/accountsservice`, selected through `programs.regreet` in
  `nixos/modules/desktop.nix`.
- Coverage key: `nixos-26.05`; stable `nixpkgs` revision
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`; version `23.13.9`; fixed source
  archive SHA-256 `sha256-rdpM3q4k+gmS598///nv+nCQvjrCM6Pt/fadWpybkk8=`;
  installed output
  `/nix/store/cl0mxr0l99516fxji27ip3i7q7x26ndr-accountsservice-23.13.9`, NAR
  `sha256-5OkxCBGdgyKf90BTcTq01akLC7yZ2hROF/v0hYhheYA=`; enabled Regreet/service
  configuration as reviewed in the
  [original report](accountsservice-2026-11-17.md).
- Date: 2026-11-29 CST. Status: **completed for this exact identity and scope**.
  No confirmed high or critical issue was established. This is not a claim of
  general safety.

The earlier required `codex-sandbox exec` worker reviewed the fixed source,
packaging, installed output and D-Bus/service integration. For this
continuation, a fresh bounded worker inspected the same fixed release archive in
the retained dedicated checkout `~/tmp/dotfiles-audit-accountsservice-20261126`,
but hit a Codex usage limit before writing its report. Its incomplete run does
not expand the earlier worker's scope. The coordinator finished the narrow
advisory applicability checks against the extracted fixed archive as data. No
upstream code or service was executed on the host.

The installed trusted `sandbox` launcher ran Vulnix 1.12.4 against the exact
output's runtime closure with a same-day NVD cache. Vulnix exited 2 with four
package rows and 11 version-matched CVEs. Its JSON is
[preserved](accountsservice-2026-11-29-continued-vulnix.json); the
[scanner evidence](accountsservice-2026-11-29-continued-scanner.txt) records
command, cache time, exit status and coverage. These are version matches
requiring call-path and product checks, not 11 proven exploitable
vulnerabilities.

The AccountsService CVE-2023-3297 advisory describes an
[Ubuntu downstream `0010-set-language.patch` flaw](https://ubuntu.com/security/CVE-2023-3297).
The fixed upstream source has no `fallback_locale` symbol or that patch;
`src/user.c`'s `user_change_language_authorized_cb` uses the supplied language
and does not perform the described static-storage free. The GCC advisory
concerns AArch64; this output is x86_64. The GLib XML parser call in
`src/extensions.c` reads extension files under system data directories, with a
constrained symlink form, rather than D-Bus caller XML. The package's Nix patch
relaxes the symlink-prefix check, but the source still reads installed
system-data files; no unprivileged write path to that directory was established.
The glibc advisories require special DNS, deprecated resolver-printing,
`wordexp` flag, `ungetwc` encoding, `iconv` charset, or `%mc` width paths. The
AccountsService source has no direct `scanf`-family call or those other trigger
APIs, and its unit has `PrivateNetwork=true` and
`RestrictAddressFamilies=AF_UNIX`. No listed high-score trigger was established
for an unprivileged caller of this configured daemon. This is a bounded source
and service-path assessment, not a proof about every indirect library call.

The source archive hash verifies the Nix input; independent equivalence to an
upstream Git tag was not proven. That provenance limit does not change which
exact bytes were audited. No live D-Bus exploit was run. Noncritical
observations were skipped in aggregate. The dedicated workspace was removed
after its scanner evidence was archived.
