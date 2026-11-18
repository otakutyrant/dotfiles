# AccountsService 23.13.9 audit worker report

- **Status:** Partial; no critical issue identified in the inspected scope.
  Vulnerability scanner did not recognize a dependency inventory in this Nix
  artifact.
- **UTC date:** 2026-11-17.
- **Entity:** `package/accountsservice`, indirectly enabled by
  `programs.regreet` in `nixos/modules/desktop.nix:30` through pinned nixpkgs
  `nixos/modules/programs/regreet.nix:155` and
  `nixos/modules/services/desktops/accountsservice.nix`.
- **Dotfiles identity:** trusted user-owned checkout, commit
  `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`. Root `AGENTS.md`, `flake.nix`, and
  `nurfile` were inspected as data; no malicious controls found. No source files
  were changed.
- **Installed identity:**
  `/nix/store/cl0mxr0l99516fxji27ip3i7q7x26ndr-accountsservice-23.13.9`;
  `nix hash path` = `sha256-5OkxCBGdgyKf90BTcTq01akLC7yZ2hROF/v0hYhheYA=`;
  derivation
  `/nix/store/d9w6ciqjprv1sr3vv17ib5l7kjcqxgc5-accountsservice-23.13.9.drv`.

## Provenance and build

Pinned nixpkgs revision `cd4ea8d57de16f4810bc5f14207bac45fbf19f67` (lock NAR
hash `sha256-vhe2jyvRCgufWPqDuDq1S3t3ypE+ka46IFutV02xKso=`) declares a
fixed-output tarball from
`https://www.freedesktop.org/software/accountsservice/accountsservice-23.13.9.tar.xz`.
The fetched derivation input is
`/nix/store/ad8draxgppm6jbwb8hrmzmwrkn210azz-accountsservice-23.13.9.tar.xz`;
`nix hash file` matches the pinned
`sha256-rdpM3q4k+gmS598///nv+nCQvjrCM6Pt/fadWpybkk8=`. Upstream is untrusted
under repository policy. The release archive contains no `AGENTS.md`; its Meson
files, `meson_post_install.py`, and `subprojects/mocklibc.wrap` were inspected
as data. The wrap names external test input, but the installed derivation has
`doCheck` unset. The install script would create `/var/lib/AccountsService`
directories upstream; nixpkgs `no-create-dirs.patch` removes those effects. No
suspicious download or persistence hook was observed in inspected build
controls. Independent comparison of the release tarball to an upstream Git tag
was not performed; the tarball hash verifies the nixpkgs input, not upstream
release equivalence.

The pinned package applies five patches: `fix-paths.patch` pins
account-management helpers to Nix store paths; `no-create-dirs.patch` disables
install-time `/var` creation; `Disable-methods-that-change-files-in-etc.patch`
gates several mutators on `NIXOS_USERS_PURE`;
`drop-prefix-check-extensions.patch` accepts extension symlinks without the
upstream prefix restriction; `get-dm-type-from-config.patch` changes
display-manager detection. The derivation uses Meson and a patched shebang for
its install helper. No local dotfiles override of AccountsService packaging was
found.

## Runtime and authorization

The installed D-Bus service owns `org.freedesktop.Accounts` as root; its bus
policy permits callers to send requests but reserves service-name ownership for
root. Mutation paths in `src/daemon.c` and `src/user.c` call
`daemon_local_check_auth`, which binds the Polkit subject to the D-Bus sender.
Own-user checks compare the sender UID to the target UID; account administration
uses `org.freedesktop.accounts.user-administration`. The installed Polkit policy
allows own-user-data changes by default, requires administrator authentication
for own-password and account administration actions, and was reviewed for action
defaults. The enabled NixOS module supplies the D-Bus package, systemd unit, and
data path. `users.mutableUsers` evaluates to `true` for this checkout, so the
`NIXOS_USERS_PURE` mutator guard is not active; this matches the chosen
mutable-user configuration.

The installed `accounts-daemon` is a regular `0555` ELF, with no setuid/setgid
files found in the artifact. Its direct shared libraries are GLib/GIO, Polkit,
and libc via Nix store RUNPATH. The packaged unit runs as root for user account
management; it uses `StateDirectory=AccountsService`, `ProtectSystem=strict`,
`PrivateDevices=true`, `PrivateNetwork=true`, `RestrictAddressFamilies=AF_UNIX`,
and other kernel/system-call restrictions. It also allows `/etc`, selected
`/var` paths, and home access for account-management operations. Root execution
means compromise of the D-Bus daemon would be high impact, but the broad access
is not by itself evidence of a critical violation. No direct network egress path
was identified in the inspected daemon and the unit denies network
namespaces/address families beyond Unix sockets. Persistence consists of the
graphical-target/system-bus activation and `/var/lib/AccountsService` account
data. Credential-related operations invoke pinned Shadow helpers or the system
password wrapper after authorization; the daemon can read account metadata and
store password hints.

## Scanner and conclusion

Trivy 0.72.0 scanned the exact installed artifact with vulnerability and secret
scanners. It exited 0 but emitted no `Results` or recognized package targets.
Thus it provides no Nix dependency vulnerability coverage and does not establish
a clean dependency result. See
[scanner evidence](accountsservice-2026-11-17-scanner.txt) for exact command,
timing, database metadata, and sanitized output. Scanner coverage is the reason
this audit is **partial**; a supported Nix SBOM or artifact-aware vulnerability
scan is the next step. No critical finding was identified within the inspected
source, packaging, binary/data, and service-integration scope. Noncritical
observations skipped: 0. No remediation or source edit was made.
