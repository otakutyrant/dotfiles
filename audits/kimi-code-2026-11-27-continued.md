# Continued audit: `package/kimi-code` 2.0.2

Date: 2026-11-27. Status: **partial**; no critical issue with demonstrated
exploit prerequisites in the inspected scope. Host release `nixos-26.05`;
supplier stable `nixpkgs` at locked revision
`cd4ea8d57de16f4810bc5f14207bac45fbf19f67`, with local recipe
`home/pkgs/kimi-code.nix` and upstream `MoonshotAI/kimi-code` revision
`0523bafb39101d471683f4f53e052767f3add2ef`. The current Home Manager package
selection was evaluated again in the trusted sandbox:
`/nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2`, NAR
`sha256-oj7i8Ip5ESjj7b/rqroDrxio1lx3cJqZJH1px8YrCdE=`. This matches the
[prior partial report](kimi-code-2026-11-17.md). The other locally stored
`/nix/store/b8b0559a7fyr8bilmm2zwq9gxbcdxniv-kimi-code-2.0.2` output is a
different, **unselected** build and does not replace the audited identity.

The dedicated checkout `~/tmp/dotfiles-audit-kimi-code-20261127` was used for
the required trusted `codex-sandbox exec` review and scanner. The upstream
repository is untrusted; root and nested `AGENTS.md`, manifests, npm
configuration, and lifecycle declarations were inspected as data. No malicious
control file was found, and upstream scripts or the installed application were
not executed. The worker initially compared the wrong stored output variant; the
coordinator corrected the selection by direct Home Manager evaluation and
repeated read-only marker checks on the selected ELF. The selected ELF contains
`DOMPurify`, `SAFE_FOR_TEMPLATES`, `node-tar`, `protobuf`, and the named Mermaid
asset markers. Those strings support inclusion hypotheses but cannot prove exact
library bytes or reachable vulnerable calls. The wrapper supplies `rg`, so the
reviewed fallback that downloads and extracts a fixed, SHA-256-checked ripgrep
archive is not the ordinary path.

Trivy 0.72.0 successfully scanned the pinned upstream `pnpm-lock.yaml` with a
vulnerability database updated 2026-11-27 01:08 UTC. It recognized 1,140
packages and returned 216 advisory matches: three scanner-rated critical, 78
high, 109 medium and 26 low. The critical leads were `protobufjs` 7.5.4
(attacker-controlled protobuf definition fields needed), `proxy-addr` 2.0.7
(specific Express trust-proxy configuration and use of spoofed IP needed), and
`tar` 7.5.13 (attacker-controlled gzip archive needed). The scoped source review
did not establish those prerequisites in the enabled app; the fixed-hash ripgrep
fallback further limits the tar path. This is a full monorepo lock scan, **not**
an installed SEA bill of materials. The prior DOMPurify lead is rated below high
in this database, and its required DOM/template conditions remain unproved.
Noncritical matches were skipped in aggregate. Exact scanner command,
timestamps, database details and counts are in
[scanner evidence](kimi-code-2026-11-27-continued-scanner.txt), with
[Trivy JSON](kimi-code-2026-11-27-continued-trivy.json) and an independent
[OSV JSON result](kimi-code-2026-11-27-continued-osv.json).

The prior review of OAuth credential storage, broad agent file/process/network
authority, and the trusted sandbox wrapper remains scoped to the same selected
output and configuration identity. A source-to-SEA component inventory, prebuilt
web asset provenance, and bounded exploit-prerequisite validation are still
missing. Therefore this continuation does not establish completed vulnerability
coverage. No source or configuration was changed. Retain the dedicated
workspace. Next step: derive an SBOM from the selected SEA and compare it with
the pinned lock and committed web assets, then validate the three advisory
prerequisites under isolation.
