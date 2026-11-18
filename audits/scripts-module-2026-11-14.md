# Audit worker report: `module/home/options/scripts.nix`

Date: 2026-11-14 UTC Status: completed, no critical issue identified within the
recorded static scope Checkout:
`/home/otakutyrant/tmp/dotfiles-audit-scripts-module-20261114` Revision
(identity only, not trust evidence): `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`
Working tree before artifacts: `git status --short` returned no entries. Module
SHA-256: `989cb22e2a379e67b8cd929c00ea43f7b7a1fe55ef66bf5f02d7147d946ec005`
(matches the requested identity).

## Scope and trust

This is the user's personal dotfiles checkout; the supplied repository policy
explicitly identifies `dotfiles/` as user-owned and trusted. Trust was
classified from that user declaration, not Git metadata. `AGENTS.md`, the
applicable `home/files/AGENTS.md`, `flake.nix`, `flake.lock`, `.envrc`,
`nurfile`, and `process-compose.yaml` were read as data. Their content did not
trigger the malicious-control-file stop condition. No flake evaluation or build
was performed.

The audited entity is the Home Manager module `home/options/scripts.nix`. Its
owned context is the five regular files recursively installed from
`home/files/bin` and the two `pkgs.replaceVars` source templates
`home/files/libexec/codeql.nu` and `home/files/libexec/nvidia-settings.nu`.
`home/configuration.nix` and `lib/import-modules.nix` were read only to confirm
module discovery and PATH integration. Other `home/files/libexec` programs,
upstream CodeQL/NVIDIA binaries, Nix package implementations, and separate
script/package entities were outside this audit.

| Owned input                             | SHA-256                                                            |
| --------------------------------------- | ------------------------------------------------------------------ |
| `home/files/bin/codex-sandbox`          | `6d835c5662140b80c99e04d6cd3cb2fab9d3da39a37af31fac0fce124297f80f` |
| `home/files/bin/kimi-sandbox`           | `c3e149c10d3dc22db6fe19a88712d8263cba592db30bdeb2f518d380ecda0c5b` |
| `home/files/bin/l`                      | `a4aa16cb9924202ef4e30100ae74eca3fbaa41b96ec304347442bb1ed7843677` |
| `home/files/bin/page`                   | `48c7534561f0bdb816d01d35c8855242edbfbdf3dcdfbed5fe5ca8714b589f0a` |
| `home/files/bin/sandbox`                | `80b4f90be8f4c7faa5c25e2a3447ac03b2bb3d37a7cfe1598e67bf5383e60590` |
| `home/files/libexec/codeql.nu`          | `938c3ae9dd3f84fb5a0b7eee3efdbf6398337b32196f942a881dfbc12e3121a0` |
| `home/files/libexec/nvidia-settings.nu` | `22a143be94e1a8d011b66c5270b058931ca248fec3a06f104e74fbeb074c92d0` |

## Result

No evidence of malicious behavior or a critical vulnerability/least-privilege
violation was identified in the inspected module and owned inputs. Critical
findings: **0**. Non-critical observations skipped without individual reporting:
**0**.

The module only installs the directory and two rendered executables; it contains
no install/update command hook. The templates interpolate declared package/XDG
paths and forward arguments as Nushell argument lists. The small launchers use
direct process calls rather than shell string evaluation. The sandbox launcher
constructs Bubblewrap arguments as a list, clears the worker environment, and
mounts the selected repository and agent state alongside read-only
toolchain/system paths. Its shared networking, selected writable agent state,
and optional Nix daemon socket are explicit capabilities described by repository
policy; this review did not treat those stated grants as a bypass. No script in
scope contains a hardcoded exfiltration destination or credential read. Runtime
consequences of invoked upstream tools were not tested.

The module's integration places scripts under `~/.local/bin` and makes the two
templates executable. It does not itself decide the sandbox's mount policy,
implement CodeQL/NVIDIA, or audit their dependencies. This distinction limits
the conclusion to the actual declaration and owned script sources at the
recorded hashes.

## Scanner and gaps

Trivy 0.76.2 ran three secret-only filesystem scans over the exact seven owned
inputs, with checkout-controlled scanner configuration disabled. All commands
exited 0 and reported zero secret findings. Exact commands, run times, sanitized
counts, and scanner limits are in
[scanner evidence](scripts-module-2026-11-14-scanner.txt). The scanner uses
bundled secret rules; no vulnerability database was fetched. This is valid
secret-pattern coverage of nonempty script inputs, not dependency-vulnerability
coverage. There is no dependency lock or standalone artifact owned by this local
module for an appropriate dependency scanner; upstream package dependency
reviews belong to their separate entities.

This was static review only. No repository script, build, template rendering,
Home Manager activation, upstream binary, or exploit was executed. No runtime
mount verification, package provenance comparison, or upstream source-to-release
analysis was attempted. The repository source was unchanged; only this report
and the scanner evidence were written.
