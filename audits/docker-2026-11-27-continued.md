# Docker 29.9.1 continuation

Date: 2026-11-27 CST. Status: **partial**. No new high or critical finding was
confirmed in this continuation.

## Exact identity

- Host release: `nixos-26.05`; supplier: stable `nixpkgs` at locked revision
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`.
- Entity: `package/docker`, version 29.9.1, enabled by
  `nixos/modules/development.nix:7`.
- Checkout: `~/tmp/dotfiles-audit-docker-20261127`, commit
  `37360702005f8fad244f642d02464af81a354e4f`.
- Installed Docker CLI output:
  `/nix/store/kmjc4q8yylkr0xgdc7f344zbhnrbf66v-docker-29.9.1`. Independently
  recomputed `nix hash path`:
  `sha256-rvdJnRQtKS9oYeGNJs0tQpjRTO85uZSoYqS/GQO9bRY=`, matching the
  [earlier report](docker-2026-11-17.md).

## Continuation result

The required trusted `codex-sandbox --no-nix-daemon exec` worker ran from the
dedicated checkout. It inspected the prior report and resolved the installed
component outputs, including the daemon's symlinks to containerd, runc, and tini
and the CLI plugin paths for Buildx and Compose. The independently recomputed
output hashes are in the [evidence](docker-2026-11-27-continued-scanner.txt).

The worker launched a Trivy 0.72.0 `rootfs` vulnerability scan against the
actual containerd output inside the trusted sandbox. The scan produced no JSON
result before the bounded session was interrupted to conserve the audit budget.
Its execution is therefore **not** counted as completed scanner coverage. The
previous Trivy scan remains valid evidence for the Docker CLI and Moby daemon
only: it covered embedded Go metadata and found no scanner-rated critical
records. The linked components remain unscanned. Noncritical records from the
earlier scan were skipped in aggregate.

The existing rootful Docker and `docker` group consequence remains recorded as
`USR-001` under `module/nixos/options/users.nix`; this continuation did not
reclassify it or issue a duplicate finding. No upstream executable or Docker
service was run on the host.

## Remaining work

Resume scanning the exact installed containerd, runc, tini, Buildx, and Compose
outputs with a completed vulnerability database and preserve successful JSON
output, command status, and coverage. Review any high or critical matches for
applicability. Runtime container isolation, registry interaction, and
source-to-binary equivalence are not established by this static review. Retain
the dedicated checkout while status remains partial.
