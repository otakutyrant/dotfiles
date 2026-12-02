# Polkit 127 audit continuation

Date: 2026-11-28 UTC. Status: **partial**. Host release line: `nixos-26.05`;
supplier: stable `nixpkgs` revision `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`.
The selected `127` bin output
`/nix/store/j60ficc8brjjf89bphgh2v69bzdn3l06-polkit-127-bin` rehashed to
`sha256-hlHfp5Wu3U+UrZWUdBehustJ7aKBoT5sLe/a4HURonw=`, and main output
`/nix/store/j3p0ihpnzyd4cmyr2ils1sf0hb7s5h29-polkit-127` to
`sha256-9pHkPf5fC50HTo/gzahIF4ZNsmeXnuJswdVlEI1b3Mo=`. Both match the
[original partial review](polkit-2026-11-18.md). The current
`nixos/options/security.nix` and `home/options/services/default.nix` SHA-256
values are `0ea06542750e91d25e63c6b6bb49d0aaeb10ee9f330e438263a37877c1f70cb6`
and `0cf014fedb150ddf41036215857c930ebf4e65954f3bf89a16f9221c61964776`, equal to
the retained dedicated checkout.

The required trusted `codex-sandbox --no-nix-daemon exec` worker resumed in
`~/tmp/dotfiles-audit-polkit-20261117`. It downloaded the official tag archive
there, inspected its controls as data, and verified that the unpacked source
hash `sha256-YTugETy0rqu/bv53jV1UeGqSK79bRXR52EJNcTblvzo=` equals the pinned
nixpkgs recipe. It reviewed the D-Bus authority checks, `pkexec`, PAM helper,
authentication agent, pinned NixOS module and patches. No upstream code was
executed. The worker's full path notes are retained as
`polkit-continuation-worker.md` in that workspace; no Kimi quota probe was made.

[Cppcheck 2.18.3](polkit-2026-11-28-continued-scanner.txt) checked six relevant
C files inside that trusted worker, with preprocessing limits.
[Vulnix 1.12.4](polkit-2026-11-28-continued-vulnix.json) separately scanned the
**real runtime closure** of both exact outputs inside the trusted generic
sandbox, using a freshly retrieved NVD archive. It returned three affected
package records and ten CVE matches. Its highest scanner rating concerns a glibc
`scanf` format condition absent from the Polkit source. Polkit passes static
literal XML to the GLib introspection parser named in another high-rated
advisory; the GCC advisory targets AArch64, while the audited outputs are
x86_64. No dependency advisory was established as an applicable high or critical
issue in the recorded package scope. Scanner matches and upstream reports were
triaged as leads; lower observations were skipped in aggregate.

The review did **not** confirm a new high or critical vulnerability. An upstream
authorization-subject parsing concern still needs a controlled D-Bus and
PID-lifetime analysis before its exploitability and severity can be resolved.
The upstream local daemon availability issue has a reproduced crash report, but
no privilege escalation evidence; it is not individually reported under the
requested threshold. The live host exposes a `pkexec` wrapper and
`/etc/pam.d/polkit-1` stack, but filesystem user IDs are remapped in this review
environment, and live state cannot prove every deployment of the pinned
configuration. No isolated daemon test, full source-to-binary reconstruction, or
complete runtime policy test was performed. These central authorization
uncertainties keep the entity **partial**. Retain its dedicated workspace and
downloads. Next: reproduce or rule out the authorization-subject concern against
an isolated 127 daemon and verify the actual wrapper owner, mode, and PAM stack
in the target generation.
