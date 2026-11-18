# Bounded worker audit: package/nix 2.34.9

**Status:** Partial, 2026-11-17 UTC. No confirmed critical issue in the
inspected scope. Scanner dependency coverage is empty and the installed
artifact's NAR identity was supplied, not independently rehashed. No code,
daemon, build, test, or installer was run.

## Identity and scope

- Trusted dotfiles checkout: `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`; working
  tree was clean before worker artifacts. Reviewed `AGENTS.md` as data before
  other repository content.
- Requested installed output:
  `/nix/store/5np0yidzrnyjbb243hvgqpgpss865p0n-nix-2.34.9`; supplied NAR hash
  `sha256-X5mix2xNPouzUKrkhoMG8+RFqrpeii7Nc4Dx75ChOUU=`. This output links
  `bin/nix` to `/nix/store/z4wkkj3ncr69vgrb3020saqx1c8mfsjj-nix-2.34.9/bin/nix`.
  ELF `readelf -d` identifies Nix 2.34.9 component libraries (`libnixutil`,
  `libnixstore`, `libnixexpr`, `libnixfetchers`, `libnixflake`, `libnixmain`,
  `libnixcmd`) through fixed store RUNPATHs. Store output and sampled
  executable/library permissions are read-only.
- Pinned nixpkgs: `cd4ea8d57de16f4810bc5f14207bac45fbf19f67` from `flake.lock`.
  Its `pkgs/tools/package-management/nix/default.nix` selects upstream NixOS/nix
  tag `2.34.9` with fixed fetch hash
  `sha256-ZJwg/qG4M1Impy774HKMZ3Hsq7vlBJy7sXl1fI9QDXI=`; `patches_common`
  applies only on aarch64 Darwin. Linux component derivations and the
  `nix-everything` wrapper are selected through `modular/packages.nix` and
  `modular/packaging/components.nix`.
- Upstream tag archive downloaded from
  `https://codeload.github.com/NixOS/nix/tar.gz/refs/tags/2.34.9` into this
  checkout; archive SHA-256
  `927a50824a2aee3868c00ea641b6022b349fe6e5bb7240d67117e169a48205b4`. Archive
  has no `AGENTS.md` or language dependency lock. Root `meson.build` and
  `flake.nix` were read as data first; no malicious control content was
  observed. The archive hash is not the nixpkgs NAR source hash, so
  source-to-installed-output equivalence remains unverified.
- Scope was package Nix and its installed output, recipe, client/daemon source,
  and relevant declarations in `nixos/options/nix.nix`. The local NixOS module's
  independent audit remains separate. Sibling packages and the live system
  configuration were excluded.

## Security boundary review

- **Daemon RPC and authorization.** `src/libcmd/unix/unix-socket-server.cc`
  obtains peer credentials using `SO_PEERCRED` on Linux.
  `src/nix/unix/daemon.cc` defaults `trusted-users` to `root`, `allowed-users`
  to `*`, rejects build users, and grants trusted status by matching peer
  identity. `src/libstore/daemon.cc` filters untrusted client settings,
  including substituters, and blocks untrusted repair operations. No bypass was
  confirmed in the reviewed paths. Defaults intentionally let local users
  request builds, which is a substantial but expected authority boundary.
- **Substitutes and signatures.** `src/libstore/daemon.cc` restricts untrusted
  client substituters to configured/trusted entries.
  `src/libstore/build/substitution-goal.cc` rejects an unsigned path from an
  untrusted substituter; `src/libstore/local-store.cc` enforces signature
  checking when copying to the store. `require-sigs` defaults true. The dotfiles
  declaration lists two official and two university mirror endpoints and trusts
  the NixOS and CUDA cache public keys. An endpoint or proxy can still observe
  requests and supply signed content; the configured keys, not the mirror name,
  are the integrity boundary. No key compromise or signature bypass was
  established.
- **Build isolation and least privilege.**
  `src/libstore/include/nix/store/local-settings.hh` defaults Linux sandboxing
  on, describes private mount/PID/network/IPC/UTS namespaces, and allows
  fixed-output derivations network access.
  `src/libstore/unix/build/linux-derivation-builder.cc` performs namespace and
  UID/GID setup and canonicalizes configured sandbox paths. Although
  `sandbox-fallback` defaults true in the package, the host's current
  `/etc/nix/nix.conf` explicitly has `sandbox = true`,
  `sandbox-fallback = false`, and `trusted-users = root` (read-only inspection
  on 2026-11-17). Runtime sandbox behavior was not tested. The installed systemd
  service runs the Nix daemon with the normal privileged service boundary and
  the socket in `/nix/var/nix/daemon-socket`; NixOS unit overrides were not
  evaluated. No critical least-privilege violation was confirmed.
- **Paths, store permissions, hooks.** `src/libstore/store-dir-config.cc`
  canonicalizes store paths and requires the parsed parent to equal the store
  directory. `src/libstore/posix-fs-canonicalise.cc` and `local-store.cc`
  contain store metadata normalization. Installed output contains profile
  scripts, a remote-build helper, systemd service/socket units, and tmpfiles
  rules; inspection found no package-owned auto-update or install-time execution
  trigger. The systemd unit executes `nix-daemon` only when activated by the
  system. No malicious behavior was observed in inspected files.
- **Known advisories.** The
  [October 2026 Nix/Lix advisory](https://discourse.nixos.org/t/security-advisory-for-nix-and-lix-october-2026/80547)
  lists 2.34.9 as the fixed release for the disclosed issues. This version check
  is not proof that the installed binary contains those fixes. No confirmed
  critical advisory affecting 2.34.9 was found in the checked upstream advisory
  material.

## Scanner and outcome

Trivy 0.72.0 was run against the exact requested installed output. Exact
command, UTC time, database date, exit code, and sanitized result are in
[scanner evidence](nix-package-2026-11-17-scanner.txt). It reported zero
language-specific files and no package inventory. The scan does **not** cover
the linked executable, Nix component libraries, or their transitive C++
dependencies. No critical finding was confirmed. Noncritical findings were
skipped in aggregate as requested; the scanner produced no findings to classify.

**Limitations / next step:** A dependency-aware scan of the complete Nix closure
or a supported source dependency inventory, with source/artifact identity
validation, is required before this entity can be marked completed. Static
review did not validate daemon runtime settings, signatures on fetched closures,
build isolation, or exploitability. Retain this workspace and report as partial
evidence.
