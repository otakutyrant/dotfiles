# Audit worker report: codex-with-faster-scrolling 0.163.0

- **Status:** Completed for the generated wrapper and local packaging scope; no
  critical finding identified.
- **Date:** 2026-11-17 UTC.
- **Entity:** `package/codex-with-faster-scrolling` 0.163.0.
- **Installed output:**
  `/nix/store/99y4hiy4wjdhj0430mzi4iparj9b4c0k-codex-with-faster-scrolling`.
- **Output identity:** `sha256-oVeUsHA9U/zX1SZq61QK8HxB/8i6DtNMOtE08FMZq1A=`
  (verified with `nix hash path`).
- **Source checkout:** `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`.
- **Base output:** `/nix/store/03h8zqzsxqrvlr143r5h2vzzx8mhqp95-codex-0.163.0`.

## Scope and method

Read `AGENTS.md`, `flake.nix`, `.envrc`, and the base output's
`codex-package.json` as data before inspecting the package. No malicious control
content was identified. The checkout is the user-declared trusted dotfiles
checkout at the specified commit. Reviewed `home/options/programs/codex.nix`,
the exact generated `bin/codex` script, file modes, symlink targets, and the
tree difference from the base output. Did not execute Codex, its wrapper,
repository code, or activation. Base Codex vulnerabilities and sibling packages
remain outside this review.

The Nix expression uses `pkgs.symlinkJoin` over `pkgs.unstable.codex` and
`pkgs.makeWrapper` to add the fixed arguments
`--config tui.mouse_scroll_speed=3.0`. The generated script uses an absolute
Nix-store Bash interpreter and an absolute path to `bin/.codex-wrapped`, with
`exec -a "$0"` and quoted `"$@"`. The extra link resolves to the supplied base
executable. The base and wrapped trees contain 32 and 33 entries respectively:
`bin/codex` changes from ELF to the wrapper script, `bin/.codex-wrapped` is
added, and all other corresponding file contents and resolved symlink targets
match. All output links resolve to existing paths. The wrapper is store-owned
and mode 0555.

The fixed flag is passed before caller arguments; the script does not
interpolate caller arguments into shell syntax, resolve the executable through
`PATH`, source a repository file, alter Codex command policy, or select a
different sandbox. It inherits the caller environment and the base Codex
process's ordinary permissions. No wrapper-specific install or update hook or
additional network operation appears in the generated script or the local
construction. The source-to-output change matches the declared `makeWrapper`
construction.

## Result

No critical malicious behavior, vulnerability, or least-privilege violation was
identified in this bounded wrapper review. Non-critical observations, if any,
were skipped in aggregate under the requested reporting policy. ShellCheck
covered the generated Bash script and returned no diagnostics; see
[scanner evidence](codex-wrapper-2026-11-17-scanner.txt). This result does not
establish the security of the base Codex binary, its dependencies, or runtime
configuration. No dynamic execution was performed by design.
