# Docker 29.9.1 audit continuation

- Entity: `package/docker`, selected by `nixos/modules/development.nix`.
- Identity: `nixos-26.05`; stable `nixpkgs`
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`; Docker CLI output
  `/nix/store/kmjc4q8yylkr0xgdc7f344zbhnrbf66v-docker-29.9.1`, NAR
  `sha256-rvdJnRQtKS9oYeGNJs0tQpjRTO85uZSoYqS/GQO9bRY=`; linked component output
  identities retained in the
  [prior evidence](docker-2026-11-27-continued-scanner.txt).
- Date: 2026-11-29 CST. Status: **partial**. No new confirmed high or critical
  issue was established in this continuation.

The [prior report](docker-2026-11-27-continued.md) left linked components
without a successful scan. This continuation ran Trivy 0.72.0 through the
installed trusted sandbox against actual containerd, runc, tini, Buildx and
Compose outputs, with a freshly downloaded database. It recognized Go components
in four outputs; tini produced no recognized dependency target and therefore no
vulnerability coverage. Vulnix 1.12.4 also scanned the Docker output's Nix
closure. Exact commands, dates, exits and counts are in
[scanner evidence](docker-2026-11-29-continued-scanner.txt); raw
[containerd](docker-2026-11-29-continued-trivy-containerd.json),
[runc](docker-2026-11-29-continued-trivy-runc.json),
[tini](docker-2026-11-29-continued-trivy-tini.json),
[Buildx](docker-2026-11-29-continued-trivy-buildx.json),
[Compose](docker-2026-11-29-continued-trivy-compose.json), and
[Vulnix](docker-2026-11-29-continued-vulnix.json) JSONs are retained.

The sole scanner CRITICAL record among those Go outputs is grpc-go
`CVE-2026-33186` in Buildx. A bounded `codex-sandbox --no-nix-daemon exec`
worker used the dedicated checkout `~/tmp/dotfiles-audit-docker-20261127` to
inspect the installed binary and pinned Buildx source as data. Its
[triage report](docker-2026-11-29-continued-worker.md) confirms the affected
grpc-go version and a BuildKit session gRPC server, but did not find the
advisory's required path-based deny authorization policy with fallback allow or
a remotely exposed server. Thus the critical authorization bypass is
**unconfirmed for this configuration**. Other HIGH scanner matches still need
applicability review; lower observations were skipped in aggregate. The prior
rootful Docker and docker-group finding remains recorded in its owning
`users.nix` option audit and is not duplicated here.

Tini lacks scanner dependency coverage, high-scoring Go and Nix-closure matches
remain to be triaged, and runtime container isolation/source-to-binary
equivalence were not validated. The dedicated workspace is retained. No Docker
service or upstream binary was executed on the host.
