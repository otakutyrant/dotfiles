# AccountsService 23.13.9 audit continuation

- Entity: `package/accountsservice`, selected by `programs.regreet` in
  `nixos/modules/desktop.nix`.
- Host release and package set: `nixos-26.05`, stable `nixpkgs` revision
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`.
- Trusted dotfiles checkout: `756390439992d84555f901c2edc1730c1e127aa2`,
  dedicated workspace `~/tmp/dotfiles-audit-accountsservice-20261126`.
- Exact installed output:
  `/nix/store/cl0mxr0l99516fxji27ip3i7q7x26ndr-accountsservice-23.13.9`,
  `nix hash path` `sha256-5OkxCBGdgyKf90BTcTq01akLC7yZ2hROF/v0hYhheYA=`. The
  fixed source archive hash is
  `sha256-rdpM3q4k+gmS598///nv+nCQvjrCM6Pt/fadWpybkk8=`.
- Continuation: 2026-11-26 UTC (2026-11-27 Asia/Shanghai). **Status: partial.**
  No new high or critical finding was established.

## Work performed

The required bounded `codex-sandbox exec` worker ran from the dedicated
checkout. It reviewed the [prior report](accountsservice-2026-11-17.md),
[prior scanner evidence](accountsservice-2026-11-17-scanner.txt), pinned
packaging, source archive controls, installed D-Bus policy and systemd unit. It
verified the same installed output and the pinned source archive hash. The
archive's Meson install hook and wrap file were inspected as data; no malicious
control file was identified. The installed package and its NixOS service
integration were already reviewed in the prior report, including D-Bus
authorization, root service privileges, package patches, filesystem access and
network restrictions. This continuation did not broaden those conclusions.

The worker was interrupted by the Codex usage limit before producing a report or
completing its first Vulnix run. A second bounded worker was started in the same
checkout; its Vulnix run remained stalled on advisory data and was interrupted
after a bounded wait. The coordinator then ran a timed scan through the trusted
`sandbox` launcher, which is permitted for the external scanner after the
required Codex worker. The final sandboxed identity check confirmed Vulnix
1.12.4, the exact artifact and source hashes above, and **38 store paths** in
the output's runtime closure. The scope is the AccountsService output and its
runtime dependencies, not the whole NixOS system.

## Findings and coverage

No high or critical finding was substantiated in the reviewed source, packaging,
installed files or service integration. Lower-severity observations were skipped
in aggregate. **The attempted Nix-aware vulnerability scan yielded no advisory
result:** the first timed attempt without daemon access failed because its
isolated chroot store did not consider the installed output valid; the
daemon-enabled attempt timed out after 180 seconds with zero output and zero
scanner stderr. This is not a clean dependency result. A successful Nix-aware
closure scan remains required. Independent comparison of the fixed release
tarball with an upstream Git tag also remains unverified; the pinned archive
hash establishes the exact package input, not tag equivalence.

The prior Trivy scan traversed the installed output but recognized no Nix
dependency target. Its empty result does not close this gap. No exploit or live
D-Bus behavior was tested, and no repository source or system configuration was
changed. Exact commands, times, exit statuses and scanner limitations are in
[scanner evidence](accountsservice-2026-11-27-continued-scanner.txt). Retain the
dedicated workspace while coverage is partial.
