# Kimi Code 2.0.2 package audit continuation

- Entity: `package/kimi-code`, local recipe selected in Home Manager.
- Identity: `nixos-26.05`; stable `nixpkgs`
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`; upstream `MoonshotAI/kimi-code`
  revision `0523bafb39101d471683f4f53e052767f3add2ef`; selected output
  `/nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2`, NAR
  `sha256-oj7i8Ip5ESjj7b/rqroDrxio1lx3cJqZJH1px8YrCdE=`; selected SEA ELF
  SHA-256 `359f33da91e82d94be9efee65771f04e0e6241da0d0bea2b0d01cf5358a09cf7`.
- Date: 2026-11-29 CST. Status: **partial**. No confirmed high or critical issue
  was established in this continuation.

The [prior report](kimi-code-2026-11-27-continued.md) has the successful Trivy
0.72.0 scan of the pinned 1,140-package `pnpm-lock.yaml`, with
[exact scanner evidence](kimi-code-2026-11-27-continued-scanner.txt) and
[JSON](kimi-code-2026-11-27-continued-trivy.json). That scan covers the monorepo
lock, not guaranteed SEA membership. This continuation did not claim a fresh
scanner run.

The first `codex-sandbox --no-nix-daemon exec` continuation was interrupted
because it issued shell commands contrary to the repository's Nushell policy;
its partial observations were not credited as a completed worker review. A fresh
bounded worker in the same dedicated `~/tmp/dotfiles-audit-kimi-code-20261127`
checkout used `nu -c` read-only commands and wrote the
[selected-SEA inventory](kimi-code-2026-11-29-continued-worker.md). It
reverified exact ELF bytes and found embedded `tar@7.5.13` code plus a
ripgrep-fallback extraction call. That call checks the archive against a pinned
SHA-256 before extraction, while the installed wrapper supplies ripgrep on
`PATH`; the critical tar advisory's attacker-controlled gzip prerequisite was
not established in normal configured use. The ELF also contains
`@fastify/proxy-addr@5.1.0`; the separate scanner-critical `proxy-addr@2.0.7`
lock entry and its Express trust-proxy path were not established as bundled or
enabled. DOMPurify/Mermaid markers are present, while `protobufjs` identity and
its vulnerable definition-field input path remain unresolved. Noncritical
observations were skipped in aggregate.

The selected ELF is a large SEA and a full installed component inventory or
byte-for-byte build comparison is still missing. Static markers and source
correlation cannot prove all runtime call paths; no SEA, upstream script or
lifecycle hook was run on the host. The dedicated workspace remains retained for
further evidence.
