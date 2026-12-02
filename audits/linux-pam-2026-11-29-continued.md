# Linux-PAM 1.7.2 audit continuation

- Date: 2026-11-29 CST. Status: **completed** for the exact package identity and
  the selected swaylock/greetd PAM integration scope.
- Host and supplier: `nixos-26.05`, stable `nixpkgs` at
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`.
- Package: `linux-pam` `1.7.2`,
  `/nix/store/9qqk0zxph7qihzs9hjy1hfgacb6ndmj1-linux-pam-1.7.2`, NAR
  `sha256-C/aIItzBqFNRPIkKhiJ8Rt5Rl9YTeVDKK47qoWDNhFg=`. Upstream tag `v1.7.2`,
  pinned source `sha256-V3XQqolinh+MqUefMDYJF9zP4fBJTHc7YKN+NEGjx1g=` and
  fixed-hash `pam_namespace` patch remain as in the
  [prior source review](linux-pam-2026-11-27-continued.md).
- Relevant declaration SHA-256: `nixos/options/security.nix`
  `0ea06542750e91d25e63c6b6bb49d0aaeb10ee9f330e438263a37877c1f70cb6`;
  `nixos/modules/desktop.nix`
  `75619e417457c39ac72c754923014f27b72f5c3851bfd18f1e11e4a1039612ed`.

## Coverage and evidence

The required `codex-sandbox exec` worker in the dedicated
`~/tmp/dotfiles-audit-linux-pam-20261117` workspace previously reviewed the
pinned recipe, upstream source and privileged helper path. Its 183-file Cppcheck
run and limitations are preserved in the
[prior report](linux-pam-2026-11-27-continued.md). The upstream control files
were inspected as data; no upstream commands ran on the host. Optional Kimi
review was skipped because available quota evidence was absent.

This continuation completed the missing advisory scan.
[Vulnix evidence](linux-pam-2026-11-29-continued-scanner.txt) and
[raw JSON](linux-pam-2026-11-29-continued-vulnix.json) cover the exact Nix
output closure with an NVD cache retrieved on 2026-11-28. Two closure rows
matched: GCC's AArch64-only hardening advisory does not apply to this x86_64
host; glibc has eight version matches, including a scanner 9.8 score for `scanf`
`%mc` with explicit width greater than 1024. A focused text search of the
selected upstream `pam_unix`, `pam_env`, `pam_limits` and `libpam` sources found
only `sscanf(buf, "%ld", daysleft)` in `pam_unix_acct.c`, not the vulnerable
`%mc` form or the other listed `wordexp`, `ungetwc`, `iconv`, reverse DNS or
deprecated DNS-print APIs. These version matches do not establish a Linux-PAM
authentication exploit. Lower findings were skipped in aggregate.

The current read-only host view exposed `/etc/pam.d/swaylock` and
`/etc/pam.d/greetd`. They resolve to immutable Nix-store PAM files and select
this exact Linux-PAM output. Swaylock authentication uses `pam_unix` with
`likeauth try_first_pass`, then required `pam_deny`; greetd uses `pam_unix` with
`likeauth nullok try_first_pass`, then required `pam_deny`. Both use `pam_unix`
for account/password/session and `pam_env`/`pam_limits` for sessions; greetd
also selects `pam_loginuid` and optional `pam_systemd`. Neither stack selects
`pam_exec` or `pam_namespace`. The file SHA-256 values are
`74dad80ea5230ed6fde09bb5a3e4fc616867a852c3855956ea380d648119effc` (swaylock)
and `6700b7d7206d43a780449d9f5df480550ba57e5184c0da296ae51d9ff0f0ed89` (greetd).
The `/run/wrappers/bin/unix_chkpwd` helper exists with mode `4511`; its reported
`nobody:nogroup` ownership is obscured by this environment's ID mapping, so
effective root ownership was not independently established. No authentication
attempt or secret access was performed.

No confirmed high or critical issue was found in this selected scope. Completion
means the earlier missing vulnerability-input and generated-stack review were
performed for this identity; it is not proof of safety. The current live files
were observed read-only and may not represent a future activation. No
source-to-binary rebuild or dynamic authentication test was performed. A changed
package, patch, selected stack or host release line requires new coverage. The
dedicated workspace may be removed after evidence archiving.
