# Sudo 1.9.17p2 audit continuation

Date: 2026-11-29 CST (2026-11-28 UTC). Status: **partial**. Host release line
`nixos-26.05`; stable `nixpkgs` revision
`cd4ea8d57de16f4810bc5f14207bac45fbf19f67`. The selected output
`/nix/store/cpv89w5mbgdgrl6cvb25g8qv8bvf8vxc-sudo-1.9.17p2` rehashed to
`sha256-3P73iq/DkESYv/qJ67dnsG0IpFIgZHTOsVHPDbWElkc=`, matching the
[prior partial report](sudo-2026-11-18.md). Current `nixos/options/security.nix`
and `nixos/options/users.nix` SHA-256 values
`0ea06542750e91d25e63c6b6bb49d0aaeb10ee9f330e438263a37877c1f70cb6` and
`ff96869a363fd21cf96156f00301333dfa13763f4a0aee3da5a13d85b27d58f5` match the
retained dedicated checkout.

The required trusted `codex-sandbox --no-nix-daemon exec` worker resumed in
`~/tmp/dotfiles-audit-sudo-20261118`. It fetched the official 1.9.17p2 archive
into that workspace and verified SHA-256
`4a38a1ab3adb1199257edc2a7c4a2bd714665eb605b04368843b06dada2cfcfb` against the
pinned recipe. It inspected archive controls, the two pinned security patches,
mailer privilege-drop logic, ptrace interception, NixOS wrapper and wheel
policy, and ran bounded Cppcheck on four source files. Its detailed source path
notes are retained as `sudo-continuation-worker.md` in the dedicated workspace;
no upstream code was executed and optional Kimi was skipped for lack of existing
quota evidence.

The two **previously recorded conditional high-severity upstream risks** remain
present in the source, but their published exploit prerequisites were not
established for the declared configuration. The mailer chain needs a suitable
mailer and a mechanism such as AppArmor to deny credential changes; the local
declaration enables neither AppArmor nor Postfix/sendmail, and the present host
shows AppArmor disabled (`N`) and no sendmail wrapper. The ptrace `execveat`
bypass needs a restrictive `INTERCEPT` or `log_subcmds` rule; none is declared,
and the configured password-protected wheel rule already allows all commands
after authentication. Historical findings and their original severity are
preserved in the prior report. This continuation found no additional confirmed
high or critical issue in the declared scope. Lower observations were skipped in
aggregate.

[Cppcheck 2.18.3](sudo-2026-11-29-continued-scanner.txt) scanned four relevant
source files with branch/configuration limits.
[Vulnix 1.12.4](sudo-2026-11-29-continued-vulnix.json) successfully scanned the
exact installed output's runtime closure after a first NVD timeout, returning
two affected dependency records and nine advisory matches. The highest
scanner-rated glibc condition was not found in the Sudo source; the GCC advisory
is for AArch64, not this x86_64 output. No high or critical dependency path was
confirmed. This is package-aware advisory coverage, not proof of safety.

Read-only host observations show a setuid `sudo` wrapper (mode `4511`),
`/etc/sudoers` mode `0440`, and a PAM `sudo` stack using `pam_unix` plus
`pam_deny`. The review environment remaps owner IDs to `65534`, so host
ownership was not independently verified. Reading `/etc/sudoers` returned
permission denied; its actual rules, possible local overrides, and authorization
behavior could not be checked. The host observations may also differ from a
future deployment of the pinned configuration. No live privilege attempt,
upstream code execution, binary reconstruction, or full configured source scan
occurred. Keep the audit **partial** until the target generation's
sudoers/wrapper ownership and high-risk path prerequisites are verified with
suitable read-only access. Retain the dedicated workspace and downloads.
