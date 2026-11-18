# Kimi Code Nix definition audit

Date: 2026-11-12 UTC. Scope: the standalone `kimi-code.nix` in this workspace
and MoonshotAI/kimi-code commit `0523bafb39101d471683f4f53e052767f3add2ef`. The
workspace is not a Git repository. Upstream was cloned under this `~/tmp`
workspace with
`git -c core.hooksPath=/dev/null clone --no-checkout https://github.com/MoonshotAI/kimi-code.git upstream-kimi-code`.
Source was read as data. No upstream script, build, install, or application was
run; no input was changed.

## Conclusion

No malicious control file or malicious behavior was identified in the inspected
package path. Trivy reports five **critical advisories** in the pinned lockfile.
Their package-specific reachability remains unproven without building or running
the application. The definition gives the installed CLI the invoking user's
ordinary filesystem, credential, process, and network authority; it does not
create a runtime sandbox.

## Trust and provenance

- MoonshotAI is not a trusted owner under the supplied policy. Before any source
  review, all pinned `AGENTS.md` files, package manifests, and
  `pnpm-workspace.yaml` were inspected as data. No malicious control file was
  found. The repository was never executed outside a sandbox.
- `kimi-code.nix:22-27` pins the full commit and source hash. `git rev-parse`
  confirmed the commit object. An archive made from that exact commit, without
  running source, returned `sha256-nq7HwY1rskKqOtfs/fMGItH+WZbAhAagPkQ7NEtaN1w=`
  from `nix hash path pinned-source`, matching the definition. This verifies the
  local archive content against the source hash, not GitHub account integrity or
  the provenance of committed prebuilt web assets.
- The pinned app manifest is version 2.0.2. The lockfile Git blob is
  `72aa08c5cf90a6493e45b1ae3f944e4f1d3a71b6` and its SHA-256 is
  `7b9643cee40805bdb4ce191dc8271f5729d3055f1e3dff7c62fcbc1cee68aea9`. Lockfile
  v9 contains 1897 integrity entries and no external tarball URL entries.
  `kimi-code.nix:62-68` pins `fetchPnpmDeps` with `fetcherVersion = 3` and
  `sha256-xrn34bQ76s+ouOZPHZ4TBkpTHxG7gZejmx8RqSii2uA=`; the pinned upstream
  `flake.nix:157-162` has the same dependency hash. The dependency fetch hash
  was not independently recomputed because that would require
  fetching/installing dependencies.

## Critical lockfile leads

These severities are Trivy's advisory severities, not verified exploit severity
of this Nix output. All five are fixed upstream according to the scanner.
Attacker-controlled input and an affected call path would be required; neither
was demonstrated here. The concrete acceptance check is to update the lock and
dependency hash, rebuild in the trusted Nix sandbox, and rescan the resulting
lock and output before deployment.

| ID                  | Locked package      | Dependency path and package impact                                                                                                                                                                                                                                                                                             |
| ------------------- | ------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| GHSA-cg2g-xh64-v4q7 | `dompurify@3.4.7`   | Via `mermaid@11.15.0` in the shared lock. `mermaid` is a direct dependency of the docs workspace; the CLI uses the separate `lovely-mermaid` package. No CLI runtime path to this `dompurify` version was identified. Fix: `3.4.17`.                                                                                           |
| CVE-2026-41242      | `protobufjs@7.5.4`  | Via `@google/genai@1.49.0`; the agent core imports that SDK (`packages/agent-core-v2/src/human/llm/requester/bases/google-genai/requester.ts:1`). This is a plausible bundled runtime path. Fix: `7.5.5` on the 7.x line.                                                                                                      |
| CVE-2026-90711      | `proxy-addr@2.0.7`  | Via `express@5.2.1` in the shared lock. No Express import was found in the inspected CLI or agent-core source paths, so Nix-output reachability is unresolved. Fix: `2.0.8`.                                                                                                                                                   |
| CVE-2026-9277       | `shell-quote@1.8.3` | Via `concurrently@9.2.1`, a development dependency of `apps/vis`. No call to `concurrently` occurs in the inspected native build path. Fix: `1.8.4`.                                                                                                                                                                           |
| CVE-2026-59873      | `tar@7.5.13`        | Direct dependency of agent core, imported by `rgLocator.ts:9`. The inspected extraction path (`rgLocator.ts:176-239`) uses a pinned archive name and verifies SHA-256 before extraction, limiting attacker control of the archive. The wrapper supplies `rg` on PATH, which normally avoids this download path. Fix: `7.5.19`. |

Trivy full scan: 277 findings, including **272 non-critical findings in
aggregate**. Individual non-critical findings are omitted. See
`scanner-evidence.txt` for exact commands, version, DB timestamp, exit status,
and scan coverage. The scanner covers the whole monorepo lock, including
packages outside the final CLI. It does not prove bundling or reachability.

## Build, lifecycle, and wrapper boundary

- `kimi-code.nix:70-75` adds Node 24, pnpm 10, the pnpm config hook, and
  `makeWrapper`. The installed Nix hook source
  `/nix/store/m8aq3fv5qn4f8q70nymhv5iff3jrbn4s-pnpm-config-hook.sh:97-101`
  invokes `pnpm install --offline --ignore-scripts --frozen-lockfile`; this
  suppresses root `prepare`/`postinstall`, app `postinstall`, and dependency
  lifecycle hooks at that step. The app's global-install postinstall would
  otherwise inspect and rename legacy `kimi` shims, but the hook does not run
  it.
- `kimi-code.nix:80-86` explicitly executes upstream `check-web-assets.mjs`,
  then `pnpm --filter=@moonshot-ai/kimi-code run build:native:sea`. The latter
  runs `scripts/native/build.mjs --profile=local`; its bundle step runs
  `build-vis-asset.mjs`, which invokes
  `pnpm --filter @moonshot-ai/vis-web exec vite build` through a static shell
  command, followed by tsdown bundling, SEA blob creation, `postject`, checksum
  writing, and Linux verification skip. These are repository-controlled build
  commands. The local profile does not take the release-only catalog fetch or
  Windows signing path. No source script was run during this audit.
- The build imports the committed `dist-web` assets into the SEA executable
  (`scripts/native/web-assets.mjs:107-117`). Their external code-app origin is
  described upstream but is not independently attested by this definition. The
  fixed source hash freezes their bytes. `dontStrip = true` protects the
  injected SEA blob from post-build stripping.
- `kimi-code.nix:89-105` installs only the generated `kimi` executable and wraps
  it with `ripgrep` and `fd` prefixed to PATH. No setuid, service account,
  daemon, capability grant, environment secret, or automatic launch is
  configured. The native bundle config force-bundles non-Node dependencies; the
  final output was not built or inspected, so actual embedded packages are not
  verified.

## Runtime authority and persistence

The definition does not constrain the executable's runtime home, current
directory, environment, subprocesses, or egress. It runs with the invoking
user's privileges and can reach ordinary user credentials and network endpoints.
Relevant pinned source paths show OAuth credential storage under
`KIMI_CODE_HOME` or `~/.kimi-code` (`packages/oauth/src/region.ts:125-163`,
`storage.ts:45-109`), telemetry endpoints
(`packages/oauth/src/region.ts:46-62`), remote-control and local server
features, and an optional ripgrep download/cache
(`packages/agent-core-v2/src/os/backends/node-local/tools/rgLocator.ts:58-69, 93-132`).
These are application capabilities, not proof of unauthorized access or
exfiltration. No runtime sandbox or persistence service is added by the Nix
definition itself.

Nix on this host reports `sandbox = true` and `trusted-users = root`. The normal
derivation build therefore has the configured Nix build sandbox, while
fixed-output source/dependency fetches have network access to acquire pinned
content. This audit did not run a build or verify actual build-time
mount/network isolation. A user who installs the result does not inherit the
build sandbox.

## Limits

This was static review of the package definition and selected pinned source
paths relevant to its build and runtime boundaries. It was not a general
application security audit. No dependency package source, generated binary,
source-map bundle, tests, or runtime behavior was inspected. The scan used the
actual pinned lock but includes all workspaces; advisory presence alone does not
establish package exploitability. No CodeQL database was built because it would
require broader extraction and work outside the requested package-definition
scope.
