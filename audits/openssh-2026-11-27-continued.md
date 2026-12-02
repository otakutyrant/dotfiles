# OpenSSH 10.5p1 audit continuation

Date: 2026-11-27 UTC. Status: **partial**. Host release line: `nixos-26.05`.
Supplying package set: stable `nixpkgs` locked at
`cd4ea8d57de16f4810bc5f14207bac45fbf19f67`. This continuation preserves the
[2026-11-17 report](openssh-2026-11-17.md) and its original high finding. The
currently selected OpenSSH output is
`/nix/store/43zp0r021jgfnxpp2zmvm59ivfl85w3k-openssh-10.5p1`;
`nix hash path --sri` remeasured
`sha256-Zb4INQ3nbx/j7uAi23GuRPq+og9dLoZU+XR9FDidPIA=`. The relevant dotfiles SSH
option and CLI module digests are
`ff578950651d1e70d5adb2b9b26ecb0421d58f4ee836dd649cad317aa9844666` and
`cf1cd06c9dacd34faac0e44ecdbb60f13d349aea90f317e6b84002703c891e31`, equal to the
retained dedicated checkout. The upstream source archive SHA-256 is
`d44d28a839ea9daf969cc69150fde59910b2b39361dad81a3bd6cbd19218db11`.

## High finding retained

**SSH-10.5P1-01 — recursive SFTP download can write outside its intended target.
High, with high confidence in the upstream disclosure; no local exploit test.**
A malicious or compromised server can return paths that defeat the older
recursive-copy validation; a user downloading recursively with this 10.5p1
client could create or overwrite files outside the selected target with their
own privileges.
[OpenSSH 10.6 release notes](https://www.openssh.org/releasenotes.html#10.6)
state that stricter validation fixes this class of path escape. Upgrade to a
version containing that fix, or verify a backport, and test adversarial
server-returned paths. The reviewed Nix patches do not change the relevant SFTP
code. This finding was already reported in the prior audit; its severity is
unchanged.

## Continuation evidence

The required trusted `codex-sandbox --no-nix-daemon exec` worker ran in the
retained same-entity `~/tmp/dotfiles-audit-openssh-20261117` workspace. It
inspected the upstream tarball as data, the current local SSH/agent
configuration, pinned nixpkgs package and patches, client and agent source
paths, and official release notes. See its
[separate report](openssh-2026-11-27-continued-worker.md) for exact files and
path triage. The source extraction differed from the tar archive only in group
ownership metadata. No upstream code was executed. Kimi was skipped because no
pre-existing quota evidence was available.

[Cppcheck 2.18.3](openssh-2026-11-27-continued-scanner.txt) ran within the
trusted `sandbox --no-nix-daemon` launcher over 315 files from the exact 10.5p1
source and produced 286 raw diagnostics. Its 13 `error` and 19 `warning` labels
are scanner levels, not confirmed vulnerability severities. The previously
retained focused Cppcheck output's SFTP null-pointer lead calls nonreturning
`fatal()` on the null branch; its realloc lead leaves the original allocation
owned by `gl_pathv[0]`. The broad scan includes test and compatibility code,
unconfigured conditional branches, and a 12-configuration analysis limit. Its
[raw XML](openssh-2026-11-27-continued-cppcheck.xml) is preserved. No new high
or critical issue was confirmed; lower observations were skipped in aggregate.

The 10.6 notes also describe username shell-context injection when untrusted
command-line usernames reach `ProxyCommand` or `Match exec`; neither hook is
declared by the reviewed dotfiles configuration. The 10.6p2 critical
password-bypass advisory concerns a musl Linux build with PAM disabled. This
selected output links glibc and PAM, and the dotfiles declare a client and user
agent, not an SSH server. Neither advisory establishes another applicable
critical issue in this recorded scope.

The older Trivy output scan recognized zero packages, so dependency advisory
coverage remains absent. There is no verified linked-library vulnerability scan,
source-to-binary reconstruction, live effective SSH config, private key or agent
inspection, or exploit test. The result remains **partial**, with the dedicated
workspace retained. Next: upgrade or verify the SFTP fix, then obtain a
supported linked-component advisory scan and effective-configuration validation.
This report does not claim that the package is safe.
