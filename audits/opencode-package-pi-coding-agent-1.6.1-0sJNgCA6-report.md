# Security audit: `package/pi-coding-agent` 1.6.1

| Field               | Value                                                                                                              |
| ------------------- | ------------------------------------------------------------------------------------------------------------------ |
| Entity              | `package/pi-coding-agent` (declared by `module/home/options/programs/pi.nix`)                                      |
| Identity            | `1.6.1`; upstream `earendil-works/pi` tag `v1.6.1`; source `sha256-0sJNgCA6p1ZwsxI3tumtPu2LEqECt1Hqv1jQ+ASe2EY=`   |
| Installed artifact  | `/nix/store/i4hn62n2fr1nr2nzncx3njnfcwkjgpnp-pi-coding-agent-1.6.1`                                                |
| Host release line   | `nixos-26.11`; `nixpkgs-unstable` locked at `e713fda5ec9fad59317d86214b1ee646a11896ea`                             |
| Audit agent / model | OpenCode / `opencode/deepseek-v4.1-flash-free`                                                                     |
| Date                | 2026-12-10                                                                                                         |
| Status              | **completed**; no critical finding for this Linux host, one Windows-only critical-severity advisory recorded below |

## Scope

The single entity `package/pi-coding-agent`, selected from the pinned unstable
package set by `home/options/programs/pi.nix`, together with:

- the nixpkgs recipe `pkgs/by-name/pi/pi-coding-agent/package.nix` and its build
  inputs (the fixed-output source, `npmDepsHash`, and the hydrated model catalog
  from npm);
- the upstream source tree at tag `v1.6.1`, read as data;
- the complete `package-lock.json` dependency graph and the pruned production
  closure actually present in the installed artifact;
- the CLI's privilege and trust boundaries: tool execution, project trust,
  extension/skill/package loading, credential storage, network egress, install
  and version telemetry, and the absence of a built-in sandbox;
- the Home Manager declaration and comment that select the package and its agent
  directory.

Upstream is a third-party repository (`earendil-works`, not `otakutyrant`) and
was treated as untrusted: control files (`AGENTS.md`, `SECURITY.md`, `.husky`,
`.github/workflows`, `package.json`, `.npmrc`, `.pi`) were inspected as data. No
upstream code, install script, build script, test, or repository-supplied
sandbox command was executed. The nix package was evaluated and built through
the trusted Nix path only; this session already runs inside the trusted
`opencode-sandbox` (bubblewrap: read-only `/nix/store`, tmpfs root, repository
bind mount), so no nested launcher was needed.

## Identity evidence

| Identity input         | Recorded                                                                                | Verified here                                        |
| ---------------------- | --------------------------------------------------------------------------------------- | ---------------------------------------------------- |
| Recipe                 | `package.nix` `sha256 ef4ffe9cb94693d2dc965bc1cf5c569cc798852e3cd8def9caca937135eb43aa` | `sha256sum` of the nixpkgs recipe = same ✓           |
| Upstream source        | `sha256-0sJNgCA6p1ZwsxI3tumtPu2LEqECt1Hqv1jQ+ASe2EY=`                                   | fixed-output `fetchFromGitHub` hash in the recipe ✓  |
| npm dependency graph   | `npmDepsHash sha256-WLez4/tAmJIQysd/0J6qHm64vo6zCgaaubrtcoVXBsk=`                       | pinned in the recipe ✓                               |
| Model catalog artifact | `sha256-GSxAe9acBjWMaFGapikK3INisTK+6RF0gMdgRFbVBzs=`                                   | pinned `@earendil-works/pi-ai` 1.6.1 tarball ✓       |
| Installed artifact     | NAR `sha256-aXJ8DA4miAJTEn0g3SrSlp6ZQbjF0UpJONDU7E7OQDc=`                               | `nix hash path` of the store output = same ✓         |
| Selecting option       | `home/options/programs/pi.nix` `sha256:38b0f5f8…9ff5d`                                  | `sha256sum` = same ✓                                 |
| Skill discovery option | `home/options/programs/agent-skills.nix` `sha256:98997f6e…03713`                        | `sha256sum` = same ✓                                 |
| Declared version       | `1.6.1`                                                                                 | `package.json` and artifact `bin/pi` version check ✓ |

The store output is produced from the reviewed source tree; the only content not
in the git tarball is the provider model catalog, restored from the matching npm
package under a separate fixed hash.

## Build and provenance

`buildNpmPackage` fetches the tag tarball, installs from the pinned lockfile
with lifecycle scripts disabled, runs the repository's own `build:offline`
workspace build, prunes development dependencies, and copies the runtime
workspaces into the output. No dependency install hook runs during the Nix build
(`npmRebuildFlags = [ "--ignore-scripts" ]`), no network access is needed during
the build, and `doInstallCheck` runs the wrapper's `--version`. The wrapper adds
the pinned `ripgrep` and `fd` to `PATH`, sets `PI_SKIP_VERSION_CHECK=1` and
`PI_TELEMETRY=0` as defaults, and launches the bundled CLI. There are no local
patches.

## Security model observed

- **Tool execution:** the read, bash, edit, and write tools intentionally run
  with the invoking user's full permissions and without per-call approval. The
  upstream `SECURITY.md` states there is no built-in sandbox and that the whole
  user account is inside the trust boundary.
- **Project trust:** `defaultProjectTrust` is `"ask"`; print/JSON/RPC modes deny
  protected project resources when no decision exists. Trust gates project
  settings, `mcp.json`, `.pi` extensions/skills/prompts/themes, system-prompt
  files, and project package installation. The documented exception is that a
  project `sessionDir` is read before trust is resolved, so it can influence the
  session location but not execute code.
- **Extensions and skills:** user extensions are loaded in-process with `jiti`
  from the agent directory; project extensions require trust. The agent
  directory is `$XDG_CONFIG_HOME/pi/agent`, and global skills resolve from
  `<agent-dir>/skills`, matching the declaration's discovery link. Global
  `AGENTS.md` loads from the agent directory regardless of project trust, which
  is why it is installed there.
- **Credentials:** OAuth tokens and API keys live in `auth.json`, created with
  mode `0600` in a directory created `0700`. Project trust and session exports
  do not read that file.
- **Network egress:** provider API endpoints, plus `pi.dev` for version checks,
  install telemetry, model-catalog refresh, user-initiated session sharing, and
  user-initiated bug-report upload. The Nix wrapper disables version checks and
  install telemetry by default; `PI_OFFLINE` disables startup network
  operations. The model catalog refresh still contacts `pi.dev` with the version
  string and provider id every four hours unless offline mode is set.
- **Managed binaries:** the source can download `fd` and `ripgrep` archives from
  GitHub releases without a checksum when they are absent from `PATH` or
  `<agent-dir>/bin`. The Nix wrapper supplies both tools, so the reviewed
  install does not use this path.

## Dependency scan

OSV-Scanner 2.3.3 (osv-scalibr 0.5.3) scanned the exact `package-lock.json` of
the reviewed source against the live OSV database on 2026-12-10 at 08:40 UTC. It
parsed 463 packages and filtered 18 local workspace packages. The scan completed
and reported seven advisories in three packages; exit status 1 is OSV's
vulnerabilities-found signal, not a failed run. The three affected package
versions were confirmed present in the installed artifact's production
`node_modules`.

The full lockfile is a superset of the shipped runtime closure (the artifact has
115 top-level production entries), so the scan covers the shipped npm
dependencies.

### Critical-severity advisory, not applicable to this host

`cross-spawn` 7.0.6 is affected by GHSA-ghv9-86vm-4v8m / CVE-2026-137199
(critical), GHSA-m6qr-m48x-3xhh / CVE-2026-137198 (high), and
GHSA-w3gc-668g-rf8f / CVE-2026-137197 (high). All three are command or argument
injection through `cmd.exe` when spawning batch files on **Windows**; 7.1.1
fixes them. On Linux, `cross-spawn` delegates directly to `child_process.spawn`,
so the vulnerable `cmd.exe` escaping is not reached. The CLI uses `cross-spawn`
only on `win32` in `utils/child-process.ts`; the MCP stdio transport calls it on
all platforms but still reaches it only with commands and arguments from the
user's own `mcp.json`. Exploitation additionally requires a Windows host and
untrusted arguments passed to a batch file.

Because the declared entity is a Linux NixOS Home Manager package and the
affected code path is Windows-only, this is a critical-severity upstream
advisory but not a critical finding for this deployment. Recommended follow-up:
let the next upstream release (or a nixpkgs dependency override) move
`cross-spawn` to 7.1.1 or later, then re-audit the changed dependency identity.

### Other advisories skipped

`minimatch` 11.0.3 (three advisories, fixed in 11.0.7/11.0.8) and `ws` 8.21.0
(one advisory, fixed in 8.23.0) were recorded as non-critical for this scope and
were skipped in aggregate per the audit policy. Their reachable uses are local
ignore pattern matching and WebSocket transports for user-configured servers or
MCP, not an exposed service.

## Result

No critical issue identified for the declared Linux host within the recorded
scope. The recipe, source, dependency pins, and installed artifact match the
audited identity; the build does not execute dependency install hooks or fetch
at build time; credentials are mode-restricted; project code execution is gated
by project trust; and telemetry and version checks are disabled by the wrapper.

This is not proof of safety. The upstream project explicitly does not sandbox
the agent, and model-generated commands share the user's permissions. Running Pi
against untrusted repositories, content, extensions, or skills remains outside
the protected boundary, and this repository's policy expects untrusted work to
run only through trusted sandbox launchers.

## Limitations

- OSV coverage is limited to published advisories for the locked npm graph; no
  call-graph analysis was performed, and no runtime exploitability testing was
  done.
- The upstream source, build scripts, and tests were not executed; behavior was
  reviewed statically.
- The scan cannot prove the absence of unpublished or future vulnerabilities.
- The model catalog content restored from npm was verified only by its fixed
  hash, not separately reviewed entry by entry.

## Scanner evidence

- [Sanitized scanner evidence](opencode-package-pi-coding-agent-1.6.1-0sJNgCA6-scanner.txt)
- [Result JSON](opencode-package-pi-coding-agent-1.6.1-0sJNgCA6-result.json)
