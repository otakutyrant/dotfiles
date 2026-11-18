# Codex Home Manager module audit

- Date: 2026-11-14 UTC. Checkout: `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`;
  source tree was clean before report creation.
- Entity: `home/options/programs/codex.nix`, SHA-256
  `135853476f09bd7050f9ba8887735bded065c1a97418c6dc50fd6d4820dde2ac` (verified).
  This review also read `home/files/AGENTS.md` and
  `home/files/Projects/AGENTS.md` as data. The checkout is explicitly trusted by
  the user and its owner is `otakutyrant`. Control files inspected as data
  showed no malicious instructions.
- Result: **completed within the stated module scope; no critical issue
  identified.** Noncritical findings skipped: 1 in aggregate. No source was
  changed or application code run.

The module selects `pkgs.unstable.codex`, wraps its executable with the fixed
`--config tui.mouse_scroll_speed=3.0` argument, and preserves the package
version for Home Manager's TOML/XDG selection. The wrapper adds no extra
filesystem, network, process, or privileged capability. Codex itself, the
package build, and the imported rule module are separate entities and were not
audited here.

Home Manager's Codex module, as present in the pinned store source, installs the
wrapper in the user profile, writes global context to `$CODEX_HOME/AGENTS.md`,
links skill directories beneath `$CODEX_HOME/skills`, and exports `CODEX_HOME`
as `${config.xdg.configHome}/codex` when `home.preferXdgDirectories = true`.
This checkout sets that preference. Its session environment also publishes
`CODEX_HOME` for desktop and service launches. The mutable `config.toml`,
credentials, and sessions remain under Codex's own control. No module-level
sandbox or network restriction is configured; the CLI inherits the invoking
user's ordinary authority and environment. The separately managed sandbox
launcher is outside this entity.

The two AGENTS.md source files contain workflow and data-preservation
instructions, not executable hooks. The global context is read from the
checked-in source; project routing is linked at `~/Projects/AGENTS.md`. Skills
are declared from the `tyrant-skills` flake input pinned to owner `otakutyrant`,
revision `cd959e922dfd5082eaa974f47bc168fc8d0a3d73`, with a lockfile NAR hash.
Home Manager links these directories into the user's Codex home; Nix store
sources are read-only. Skill contents and the Codex binary were outside this
audit. The module adds user-profile development tools, including `strace`,
`rsync`, `lsof`, and `iproute2`; their binaries and dependencies were not
audited. It declares no setuid, root service, new credential, or automatic
network endpoint.

No critical credential, network, privilege, or process boundary breach was
identified in this module scope. Noncritical observations are recorded only in
aggregate, per the requested reporting threshold.

Trivy 0.76.2 scanned the exact three source files for secret patterns. All three
commands exited 0 with zero results; see
[scanner evidence](codex-module-2026-11-14-scanner.txt). Trivy did not provide a
Nix module vulnerability or dependency assessment, and no binaries, runtime
behavior, Home Manager activation, or installed skill contents were executed or
scanned. The exact package version listed in inventory is 0.163.0, but binary
provenance and internals were excluded. No exploit validation was performed.
