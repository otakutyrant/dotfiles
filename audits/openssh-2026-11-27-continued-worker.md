# OpenSSH 10.5p1 audit continuation

Date: 2026-11-27 UTC. Scope: the same OpenSSH 10.5p1 identity and dotfiles
revision `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821` recorded in
[openssh-report.md](openssh-report.md). This is a static, read-only
continuation; the overall audit remains **partial** because the retained Trivy
scan recognized no package target. No upstream code was executed.

## Confirmed high finding

**SSH-10.5P1-01 (previously reported): recursive SFTP download can escape its
target. High; high confidence in the upstream disclosure, no local exploit
validation.**
[OpenSSH 10.6 release notes](https://www.openssh.org/txt/release-10.6) state
that a malicious server could return paths that make recursive copy write
outside the target. In 10.5p1, `sftp-client.c:794-804` rejects directory entry
names containing directory separator characters, but `sftp-client.c:1930-1966`
appends accepted server entries to the local destination and
`sftp-client.c:1635` opens the resulting path for writing. The upstream
disclosure establishes that the 10.5p1 checks are insufficient in some cases;
this review did not establish the exact bypass path. Prerequisites are a
recursive download from a malicious or compromised server and user write access
to an escaped path. Impact is creation or overwrite of files with the client's
privileges. Upgrade to a version containing the 10.6 fix or a verified backport,
then test adversarial returned paths against the intended destination boundary.
The configured `ForwardAgent = false` and host-key checks do not address this
server-controlled file path.

## Cppcheck and focused path triage

`continuation-cppcheck-exhaustive.xml` records Cppcheck 2.18.3 and five entries
at two source sites. Four inconclusive `nullPointerRedundantCheck` warnings
point to `sftp-client.c:2175-2185`: a missing request at line 2172 calls
`fatal()` at line 2173, and `log.h:78-79,115` declares/maps that call to
nonreturning `sshfatal`. The later `ack` dereferences are unreachable on the
null branch. The `memleakOnRealloc` entry at `sftp-glob.c:172` is not a leak: on
realloc failure, the original allocation remains in `pglob->gl_pathv[0]`; only
local `s` becomes null, and the function returns the glob for caller cleanup.
These alerts do not establish a high or critical defect. The XML does not retain
the exact scanner invocation or full preprocessing coverage, so its scan cannot
be reproduced from that artifact alone.

Focused review of
`ssh-agent.c:467-569,840-979,1345-1452,1555-1681,1685-1758,1838-2005` found
request-length limits, same-user/root peer checks, provider restrictions, and
checks for destination-constrained signing. `ssh.c:1123-1130,1437-1445` and
`readconf.c:3443-3461` validate command-line or expanded usernames, but 10.5p1
still permits `$` and `\` in them; the
[10.6 release notes](https://www.openssh.org/txt/release-10.6) describe
shell-context injection when such untrusted usernames reach configured
`ProxyCommand` or `Match exec`. The reviewed dotfiles declare neither command
hook, so an applicable high-severity path was not confirmed here.
[10.5 release notes](https://www.openssh.org/txt/release-10.5) place the agent
lock/session-bind flaw in versions before 10.5; it is not applicable to 10.5p1.
The
[10.6p2 critical password-bypass advisory](https://www.openssh.org/txt/release-10.6p2)
requires a Linux musl build with PAM disabled; the prior report verifies glibc
and PAM for this installed output, and this configuration declares no SSH
server. Remaining lower-severity observations were skipped in aggregate.

## Identity, packaging, and limits

The local tarball SHA-256 is
`d44d28a839ea9daf969cc69150fde59910b2b39361dad81a3bd6cbd19218db11`, equivalent
to the upstream and pinned nixpkgs hash
`sha256-1E0oqDnqna+WnMaRUP3lmRCys5Nh2tgaO9bL0ZIY2xE=`. `tar --diff` found no
content differences between the archive and extracted tree; its output contained
only group ID differences. `flake.lock` pins nixpkgs at
`cd4ea8d57de16f4810bc5f14207bac45fbf19f67`. At that revision,
[default.nix](https://github.com/NixOS/nixpkgs/blob/cd4ea8d57de16f4810bc5f14207bac45fbf19f67/pkgs/tools/networking/openssh/default.nix)
selects 10.5p1 and the tarball hash;
[common.nix](https://github.com/NixOS/nixpkgs/blob/cd4ea8d57de16f4810bc5f14207bac45fbf19f67/pkgs/tools/networking/openssh/common.nix)
applies `locale_archive.patch`, `dont_create_privsep_path.patch`, and
`ssh-keysign-8.5.patch` (the last via `default.nix`), enables PAM on this Linux
build, disables build tests, and performs a version-only install check. The
patches touch `session.c`, `Makefile.in`, `pathnames.h`, and `sshconnect2.c`;
none changes the reviewed SFTP or agent paths. No source-to-binary rebuild or
attestation was performed.

Exact local files reviewed: `AGENTS.md` (as data), `openssh-report.md`,
`openssh-scanner.txt`, `continuation-cppcheck-exhaustive.xml`, `flake.nix`,
`flake.lock`, `home/options/programs/ssh.nix`, `home/modules/cli-utilities.nix`,
`home/options/programs/nushell/extra-env.nu`, and extracted
`openssh-10.5p1/{README,INSTALL,configure.ac,log.h,sftp-client.c,sftp-glob.c,sftp.c,scp.c,ssh.c,readconf.c,ssh-agent.c}`.
Upstream archive control files and pinned nixpkgs packaging/patches were
inspected as data. Limits: no private SSH configuration, live agent/socket,
effective `ssh -G` state, server deployment, linked-library vulnerability
coverage, exploit test, or comprehensive source review. The retained Trivy
result in `openssh-scanner.txt` has zero recognized packages and supplies no
clean-scan conclusion. No optional Kimi model call was made.
