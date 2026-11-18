# Audit worker report: package/bubblewrap 0.12.0

**Status:** Partial. **UTC review date:** 2026-11-17. **Critical findings:** 0.
**Noncritical findings skipped:** 0.

## Identity and scope

- Trusted, user-owned dotfiles checkout:
  `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`. Root `AGENTS.md`, `.envrc`,
  `flake.nix`, `flake.lock`, and `nurfile` were inspected as data before related
  work; no malicious control content was identified.
- The working tree was clean before the audit; the only resulting untracked
  files are this report and `scanner-evidence.txt`.
- Declared package: `pkgs.bubblewrap` in `home/modules/development.nix`, from
  stable nixpkgs input `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`. The installed
  output is `/nix/store/nnnh2ks97pxsv3cswhmvir8vzi0gc63m-bubblewrap-0.12.0`,
  with verified NAR hash `sha256-vgxXkxZsOF362MyeCF3Qgi8pNZ0JxEk/0Tw4QAj6gyc=`.
- Pinned nixpkgs packaging:
  `/nix/store/x605rbj3d9bjxd3zdnqy0iphq7g6ly50-source/pkgs/by-name/bu/bubblewrap/package.nix`.
  It fetches untrusted upstream `containers/bubblewrap` tag `v0.12.0` as
  `/nix/store/b0x99wa552lsf97jz7zwcv4f89xz14bp-source`, NAR hash
  `sha256-VnhJ5bej3/GTHcU8+AkyR7f3J0KKDuoc94SFxo4grhk=`. Source root contains no
  `AGENTS.md`; `meson.build` and `meson_options.txt` were inspected as data,
  with no malicious controls identified. The derivation has no `patches`;
  `postPatch` only changes `/var/tmp` to `$TMPDIR` in `tests/libtest.sh`.
  Nixpkgs sets `doCheck = false` because its tests are incompatible with the Nix
  build sandbox.
- Reviewed the installed binary, Nix build inputs and source manifest, privilege
  and mount paths in `bubblewrap.c` and `bind-mount.c`, and the directly
  relevant trusted launcher `home/files/bin/sandbox`. No sibling entity was
  audited, no source was edited, and no activation was run.

## Security review

- The installed `bin/bwrap` is a 64-bit PIE ELF, mode `0555`, owner
  `65534:65534`, with no setuid bit or file capabilities (`getcap` returned
  empty). Its direct shared libraries are glibc 2.42, libcap 2.77, and
  libselinux 3.10, resolved through Nix store RUNPATHs. The output's Nix store
  references match those libraries. No package install hook, post-install
  script, daemon, or persistence mechanism was found in the reviewed package
  definition and Meson install targets.
- Source privilege flow rejects setuid use and unexpected file capabilities,
  sets `PR_SET_NO_NEW_PRIVS`, creates user namespaces for a non-root caller,
  drops capabilities before running the target, closes extra file descriptors,
  and unmounts the old root after setup. Bind mounts add `MS_NOSUID` and
  normally `MS_NODEV`; read-only binds add `MS_RDONLY`. These are static
  observations, not a proof that all kernel and path edge cases are safe.
- The trusted launcher selects `--unshare-all --share-net --die-with-parent`; it
  exposes a read-only Nix store and system profile, a private home, `/tmp`, and
  `/run`, a minimal `/dev` and `/proc`, and a read-write bind of only the
  current repository plus explicitly selected agent state. It clears the
  environment before setting a small allowlist. Host SSH/GPG, desktop,
  container, and D-Bus sockets are not mounted. Shared networking deliberately
  permits internet, LAN, and localhost egress.
- The launcher can expose the Nix daemon socket unless `--no-nix-daemon` is
  used. Before doing so, it reads system Nix settings, rejects a trusted user or
  trusted group (including `*`), and warns if the host build sandbox is
  disabled. Daemon access still permits persistent builds and resource
  consumption. The launcher adds no seccomp filter or network policy, so its
  remaining isolation depends on the user/mount namespaces, kernel, and exact
  mounts. No critical least-privilege violation was identified within this
  bounded review.
- The upstream source and build recipe show no network or credential access
  during installation; the program itself configures namespaces, mounts, and
  optionally networking according to caller arguments. This review did not
  execute upstream tests or attempt exploit validation.

## Scanner and limitations

Trivy 0.72.0 scanned the exact fetched source for secrets at
2026-11-17T03:55:28Z; exit status 0, no matches. See
[scanner evidence](bubblewrap-2026-11-17-scanner.txt) for the exact command and
sanitized output. This scan covers source secret patterns only. Trivy reported
zero language-specific dependency files, and its secret scan does not establish
dependency vulnerability coverage of the Nix artifact. CodeQL was not run,
upstream tests were not executed, and the package's tests are disabled in
nixpkgs. The review did not verify a restricted network policy: the launcher
intentionally shares the host network namespace. Thus this audit is **partial**,
with no critical finding identified in its recorded scope. A future review
should use a scanner that can map the exact Nix output and runtime closure to
vulnerability advisories, plus bounded sandbox tests of namespace and mount edge
cases.
