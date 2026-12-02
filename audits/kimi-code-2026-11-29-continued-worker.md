# Kimi Code 2.0.2 selected SEA static inventory

Date: 2026-11-28 UTC. Scope: only `package/kimi-code` and the selected ELF at
`/nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2/bin/.kimi-wrapped`.
This file records static observations before deeper inspection. The ELF and
upstream scripts are not executed.

## Starting identity and evidence

- The earlier [worker report](worker-report.md) records this ELF as 126,337,440
  bytes, SHA-256
  `359f33da91e82d94be9efee65771f04e0e6241da0d0bea2b0d01cf5358a09cf7`, in an
  output with NAR hash `sha256-oj7i8Ip5ESjj7b/rqroDrxio1lx3cJqZJH1px8YrCdE=`.
  These values are inherited evidence pending a local read-only recheck.
- The pinned upstream source revision is
  `0523bafb39101d471683f4f53e052767f3add2ef`; the Nix recipe is
  `home/pkgs/kimi-code.nix`. Its build uses `build:native:sea` and packages a
  bundled `main.cjs` plus `dist-web` assets, according to the earlier report.
  The prior [partial audit](audits/kimi-code-2026-11-17.md) did not establish a
  byte-for-byte source-to-SEA comparison.
- The user reports static markers for `tar` 7.5.13 and `proxy-addr` in the
  selected ELF. Their presence prevents a lock-only claim that those components
  are absent from the SEA. Exact module identity, bundled operations, and
  reachability remain to be established by the static inspection below.

## Commands already issued in this continuation

All commands were invoked from this checkout via `nu -c`; only files and Git
metadata were read as data. The initial `rg --files` result was rendered by Nu
as bytes, so no conclusion depends on its formatting.

```text
nu -c 'pwd; git remote -v; rg --files -g AGENTS.md -g "*kimi*" -g "*report*" -g "*ledger*" -g "*inventory*" | first 100'
nu -c 'open --raw AGENTS.md'
nu -c 'open --raw worker-report.md'
nu -c 'open --raw /home/otakutyrant/.config/codex/skills/tyrant-project-security-audit/SKILL.md'
nu -c 'open --raw home/options/programs/kimi.nix'
nu -c 'rg -n "kimi-code|kimi-sea|proxy-addr|tar 7|SEA" audits worker-report.md home/pkgs home/options flake.lock'
nu -c 'open --raw /home/otakutyrant/.config/codex/skills/tyrant-project-security-audit/references/audit-process.md'
nu -c 'open --raw audits/kimi-code-2026-11-17.md'
```

## Limits at this point

The prior reports give lockfile vulnerability leads, not an installed SEA SBOM
or proof that vulnerable operations are callable. String matches alone cannot
prove module version, executable data flow, or exploit prerequisites. The
focused findings below add local byte-slice and source evidence.

## Selected ELF and recipe observations

The local read-only recheck returned 126,337,440 bytes and SHA-256
`359f33da91e82d94be9efee65771f04e0e6241da0d0bea2b0d01cf5358a09cf7`. The checkout
remains at `37360702005f8fad244f642d02464af81a354e4f`; `git status --short`
showed the pre-existing untracked worker/scanner files and this new inventory.
The recipe pins the upstream revision above, invokes the SEA build, and wraps
the ELF with `fd` and `ripgrep`. Reading the installed wrapper as text showed
that it prepends
`/nix/store/jmxrpp9mj5l669s0y4f4rfdh10ln51xj-ripgrep-15.1.0/bin` to `PATH`
before invoking `.kimi-wrapped`. The wrapper was not run.

### `tar` 7.5.13: embedded and called in a gated fallback

The selected ELF contains the byte-offset label `82691216:.pnpm/tar@`, with the
full nearby label
`../../node_modules/.pnpm/tar@7.5.13/node_modules/tar/dist/esm/index.min.js` in
the byte window `[82690800,82691900)`. This identifies bundled tar code more
strongly than the lockfile alone. The pinned source declares `tar: "^7.5.13"` in
`packages/agent-core-v2/package.json:85` and imports `extract` in
`src/os/backends/node-local/tools/rgLocator.ts:9`.

The ELF window `[82847000,82849400)` shows the compiled ripgrep download path:
it downloads a fixed archive name, calls
`verifyArchiveChecksum(archivePath, archiveName, expectedSha256)` at byte
82848636, then calls the bundled tar extract function
`co({ file: archivePath, cwd: extractDir, gzip: true, filter: ... })` at
byte 82848904. Window `[82849300,82851000)` shows the checksum function reading
the archive and comparing SHA-256 before that call. The expected Linux x64 hash
`253ad0fd5fef0d64cba56c70dccdacc1916d4ed70ad057cc525fcdb0c3bbd2a7` is present at
byte 82853580. These compiled statements match pinned source
`rgLocator.ts:176-245`. In that source, `resolveRgPath` returns an existing `rg`
first (`:107-120`), and grep/glob tools pass `allowCachedFallback: true`
(`grepTool.ts:139-141`, `globTool.ts:174-176`). The compiled equivalent appears
in `[82844100,82845100)`. Thus the vulnerable gzip extraction operation is
present and callable if ripgrep resolution fails, but the observed path requires
an archive matching the hardcoded digest before extraction. Ordinary use of this
installed wrapper supplies ripgrep first. Static inspection does not prove that
every runtime environment retains that `PATH`, nor does it exercise the archive
parser or quantify resource use.

### `proxy-addr`: Fastify fork observed; critical lock entry unresolved

The pinned workspace lock contains _both_ `@fastify/proxy-addr@5.1.0`
(`pnpm-lock.yaml:1992,10567`) and `proxy-addr@2.0.7` (`:7735,16749`); Express
depends on the latter (`:14476`). The selected ELF has a bundle label at byte
88451521 for
`../../node_modules/.pnpm/@fastify+proxy-addr@5.1.0/node_modules/@fastify/proxy-addr/index.js`.
The neighboring Fastify request module calls `require_proxy_addr()` in
`[88456000,88457800)`, and its trust-proxy branch is present in
`[88458000,88460300)`. This establishes bundled Fastify proxy-address code and a
conditional use by Fastify, not inclusion of the separate vulnerable
`proxy-addr@2.0.7` package.

A fixed-string scan of this ELF returned `.pnpm/@fastify+proxy-addr@` and
`require_proxy_addr`, but no `.pnpm/proxy-addr@`, `.pnpm/express@`,
`require_express`, or `trust proxy` match. Absence of these labels is limited
negative evidence, **not** proof of nonmembership or unreachable unlabeled code.
The pinned `packages/kap-server/src/start.ts:273-277` constructs Fastify without
`trustProxy`, and the compiled call in `[90082400,90083900)` likewise passes
only `loggerInstance`, `disableRequestLogging`, and `genReqId`. The specific
critical lead for `proxy-addr@2.0.7` still lacks an observed bundled instance
and the required trust-proxy subnet configuration; a static review cannot prove
there is no other configuration path.

### Other earlier critical leads in this selected ELF

The full workspace lock also lists `dompurify@3.4.7` and `protobufjs@7.5.4`
(`pnpm-lock.yaml:5564,7731`). In the selected ELF, `DOMPurify` occurs at byte
97050346 and `SAFE_FOR_TEMPLATES` at 97066325; both recur in the web-asset area.
Window `[120692300,120693200)` contains a Mermaid UI configuration with
`SAFE_FOR_TEMPLATES:!0`, strict mode setting `securityLevel` and passing
`dompurifyConfig`. This supports inclusion and a rendering call path, while the
prior report's exact exploit prerequisites remain unproven. There was no
`.pnpm/protobufjs@`, `protobufjs@7.5.4`, or `protobufjs` byte match in the
selected ELF. Generic `protobuf` strings occur, for example at byte 91617447,
but do not identify the vulnerable module or show attacker-controlled
_definition type fields_ reaching its compile/decode operation. Neither an
absence nor a safe path can be concluded from those strings.

## Exact focused commands

The following commands were invoked with `nu -c` in this checkout. Paths and
byte ranges identify the exact installed ELF and pinned source. Output above is
limited to sanitized excerpts; no SEA or upstream code was executed.

```text
nu -c 'git status --short; git rev-parse HEAD; open --raw home/pkgs/kimi-code.nix'
nu -c 'let p = "/nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2/bin/.kimi-wrapped"; let b = (open --raw $p); {size: ($b | bytes length), sha256: ($b | hash sha256)} | to json'
nu -c 'let p = "/nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2/bin/.kimi-wrapped"; rg -a -b -o -F -e ".pnpm/@fastify+proxy-addr@" -e ".pnpm/proxy-addr@" -e ".pnpm/express@" -e ".pnpm/tar@" -e "require_proxy_addr" -e "require_express" -e "trustProxy" -e "trust proxy" $p | complete | get stdout'
nu -c 'let b = (open --raw /nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2/bin/.kimi-wrapped); $b | bytes at 82690800..<82691900 | decode utf-8'
nu -c 'let b = (open --raw /nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2/bin/.kimi-wrapped); $b | bytes at 82847000..<82849400 | decode utf-8'
nu -c 'let b = (open --raw /nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2/bin/.kimi-wrapped); $b | bytes at 82849300..<82851000 | decode utf-8'
nu -c 'let b = (open --raw /nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2/bin/.kimi-wrapped); $b | bytes at 88451000..<88452200 | decode utf-8'
nu -c 'let b = (open --raw /nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2/bin/.kimi-wrapped); $b | bytes at 88456000..<88457800 | decode utf-8'
nu -c 'let b = (open --raw /nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2/bin/.kimi-wrapped); $b | bytes at 88458000..<88460300 | decode utf-8'
nu -c 'let b = (open --raw /nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2/bin/.kimi-wrapped); $b | bytes at 90082400..<90083900 | decode utf-8'
nu -c 'open --raw /nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2/bin/kimi'
nu -c 'rg -n -F -e "ensureRgPath(" -e "allowCachedFallback" /nix/store/7whbw76rnj4vnpw5abibm6v74ss1n74a-source/packages/agent-core-v2/src/agent/tools/os/grep/grepTool.ts /nix/store/7whbw76rnj4vnpw5abibm6v74ss1n74a-source/packages/agent-core-v2/src/agent/tools/os/glob/globTool.ts | complete | get stdout'
nu -c 'rg -n -F -e "proxy-addr: 2.0.7" -e "proxy-addr@2.0.7" -e "@fastify/proxy-addr@5.1.0" -e "express: 5.2.1" /nix/store/7whbw76rnj4vnpw5abibm6v74ss1n74a-source/pnpm-lock.yaml | complete | get stdout'
nu -c 'let p = "/nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2/bin/.kimi-wrapped"; rg -a -b -o -F -e ".pnpm/protobufjs@" -e "protobufjs@7.5.4" -e "protobufjs" $p | complete | get stdout | lines | first 30 | str join (char nl)'
nu -c 'let p = "/nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2/bin/.kimi-wrapped"; rg -a -b -o -F -e "DOMPurify" -e "SAFE_FOR_TEMPLATES" $p | complete | get stdout | lines | first 25 | str join (char nl)'
nu -c 'let b = (open --raw /nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2/bin/.kimi-wrapped); $b | bytes at 120692300..<120693200 | decode utf-8'
nu -c 'let p = "/nix/store/zwyskxdg5gkj6dlqb65kyvsgvxwspb4s-kimi-code-2.0.2/bin/.kimi-wrapped"; rg -a -b -o -F -e "protobuf" -e "ProtoBuf" -e "google.protobuf" $p | complete | get stdout | lines | first 20 | str join (char nl)'
```

## Status and remaining limits

This remains a **partial static inspection**, with no demonstrated critical
exploit prerequisite in the inspected paths. It corrects any inference that
`tar@7.5.13` is absent from the SEA: its code and a gated call are present. It
also distinguishes the observed Fastify proxy-address fork from the lockfile's
separate `proxy-addr@2.0.7` lead without claiming the latter is absent. The
DOMPurify and protobufjs leads remain only partly resolved by string and source
inspection. No binary execution, dynamic reachability test, decompression test,
rebuild, full SEA SBOM, or byte-for-byte source comparison was performed.
