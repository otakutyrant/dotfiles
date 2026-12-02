# Docker 29.9.1: Buildx CVE-2026-33186 triage

Date: 2026-11-28 UTC. Scope: only `package/docker` 29.9.1 and its shipped Docker
Buildx 0.31.1 plugin. **Decision: vulnerable dependency confirmed; critical
authorization bypass in this configuration unconfirmed.** Do not promote the
scanner's CRITICAL rating to a confirmed local finding. The prior
[Docker audit](audits/docker-2026-11-17.md) remains partial.

## Lead and exploit conditions

The fresh Trivy 0.72.0 JSON report,
[docker-trivy-buildx.json](docker-trivy-buildx.json), was created at
`2026-11-28T21:21:02.968125635Z` for the installed output
`/nix/store/lysra4j49iq5lrp30jqs90vnbmw43cf1-docker-buildx-0.31.1`. Its
`gobinary` result identifies `google.golang.org/grpc` v1.76.0 and flags
CVE-2026-33186 as CRITICAL; the fixed version is 1.79.3. The local Trivy
database metadata records update time `2026-11-28T19:00:28.355904588Z` and
download time `2026-11-28T21:20:47.967083868Z`. The exact Trivy invocation and
exit status were not retained in these JSON files, so this report does not
reconstruct them.

The
[upstream gRPC-Go advisory](https://github.com/grpc/grpc-go/security/advisories/GHSA-p77j-4mvh-x3m3)
requires all of these conditions: a reachable gRPC-Go server, authorization
interceptors that match the raw method path, canonical-path deny rules with a
fallback allow rule, and an attacker able to send raw HTTP/2 frames with a
`:path` missing its leading slash. The
[Go vulnerability record](https://pkg.go.dev/vuln/GO-2026-4762) identifies the
affected server entry points as `Server.Serve` and `Server.ServeHTTP`. A
dependency version alone does not establish those conditions in Buildx.

## Shipped path and local configuration

- The installed plugin is one 90.7 MB binary at
  `libexec/docker/cli-plugins/docker-buildx`. Its Nix derivation names version
  0.31.1, a vendored Go build, no patches, and the same output path as the Trivy
  target. Reading binary strings found `google.golang.org/grpc.NewServer`, so
  the plugin must not be described as client-only. A search of those strings
  found no `google.golang.org/grpc/authz` package path. This negative binary
  search is supporting evidence, not a complete call-graph proof.
- The Buildx v0.31.1 tagged source (`a2675950d46b2cb171b23c2015ca44fb88607531`)
  has no `AGENTS.md`; its `go.mod` declares `google.golang.org/grpc v1.76.0`.
  The manifest and inspected control files contained no malicious instruction.
  This tagged checkout was read as data; its exact identity against the Nix
  source path was not independently verified.
- In that source, `build/build.go:1057` creates a BuildKit session and
  `build/build.go:1101` registers a file-sync provider. Vendored
  `github.com/moby/buildkit/session/session.go:54-70` creates a gRPC server with
  `grpcerrors.UnaryServerInterceptor` and `grpcerrors.StreamServerInterceptor`
  (plus a tracing stats handler when a valid span exists). The interceptor
  implementations in
  `vendor/github.com/moby/buildkit/util/grpcerrors/intercept.go:13-38` translate
  handler errors; they do not inspect `FullMethod`, call `grpc.Method(ctx)`, or
  implement deny/allow rules. The session's `Run` method (`session.go:89-126`)
  dials the builder and serves on that connection; it does not create a general
  network listener. A search of Buildx source outside `vendor/` found no direct
  `grpc.NewServer`, `grpc/authz`, `FullMethod`, or `grpc.Method(ctx)` use.
- This checkout sets `virtualisation.docker.enable = true` in
  `nixos/modules/development.nix:7` and adds the user to the `docker` group in
  `nixos/options/users.nix:12`. The prior Docker report found the default
  rootful daemon on `/run/docker.sock` and no TCP listener override. Searching
  this checkout found no Docker gRPC authorization policy, path-deny rules, or
  Buildx server exposure setting. These facts describe declared local
  configuration, not a live runtime inspection. Docker daemon socket access and
  the Buildx session are distinct from the advisory's path-policy bypass.

The observed BuildKit session server satisfies the _server_ part of the
advisory, but the reviewed server interceptors and local configuration do not
satisfy its path-based deny plus fallback-allow requirement. No raw HTTP/2 probe
or upstream binary was executed. An undiscovered runtime policy, a different
builder deployment, or an unreviewed server path could change this assessment.
The appropriate disposition is **unconfirmed local critical finding**, with the
affected grpc-go dependency retained as a tracked lead.

## Scanner coverage limit

The fresh [docker-trivy-tini.json](docker-trivy-tini.json) records the
`docker-tini-29.9.1` filesystem target but has no `Results` array. It supplies
no package or vulnerability coverage evidence for tini. Do not count tini as
clean or fully scanned on that basis. This triage does not close the earlier
partial Docker audit or assess any other Docker component.
