# Security audit — `module/home/options/env.nix`

| Field              | Value                                                                                     |
| ------------------ | ----------------------------------------------------------------------------------------- |
| Entity             | `module/home/options/env.nix`                                                             |
| Identity           | `eb613ee82cbff9867095de3100f8d1202c860f830ab4e2fb156f6753b43d92c1`                        |
| Host NixOS release | `nixos-26.11` (stable input `8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`)                   |
| Date               | 2026-12-10 (UTC)                                                                          |
| Agent              | OpenCode                                                                                  |
| Model (actual ID)  | `opencode/deepseek-v4.1-flash-free`                                                       |
| Scope              | This repository-owned Home Manager option plus every artifact it owns or renders          |
| Status             | `completed` — no critical finding in the recorded scope; applicable scanner run succeeded |

## 1. Scope and identity verification

The audited option is a Home Manager module that exports a fixed, public
allowlist of session variables, generates a POSIX environment fragment, a greetd
login profile, and a desktop-session launcher, and creates two state directory
sentinels.

Every owned artifact was hashed and compared with `assignment.json`. All five
matched exactly:

| Artifact                                      | Declared / observed SHA-256                                        |
| --------------------------------------------- | ------------------------------------------------------------------ |
| `home/options/env.nix`                        | `f8bfa34099775acb55490234fd797e3730a066c79b940134b43c279d43c6c871` |
| `lib/session-environment.nix`                 | `f3893e1548ef08dee689a4284226d4bc61f31ed3a052bfae09ef9f434d203a9a` |
| `lib/render-template.nix`                     | `c520c3348da2e16c507d246cc43799668e1cc16a25b962490bf344bc1dbbf53f` |
| `home/files/session/profile`                  | `176d2259b1096d378fcb4ba03d2070527dc4a0c80a10051f70ad8cd5e17d46cd` |
| `home/files/libexec/start-desktop-session.sh` | `17c7d4a78ab0d632c0b1d66d4047576366663142c54c53671706a9360a881078` |

`lib/render-template.nix` is a thin wrapper over `pkgs.replaceVars`; it performs
only literal, evaluation-time placeholder substitution and introduces no shell
semantics of its own.

## 2. Method

The Home Manager configuration was evaluated with the real, pinned flake inputs.
The only override was `zhongdou-sans`, whose real input path
(`/home/otakutyrant/Projects/Zhongdou-Sans`) is not present inside this sandbox;
an audit-local stub flake supplied the same package shape. Zhongdou Sans is
selected only for fonts and is not referenced by this option, so the override
cannot affect the audited rendering.

Rendered outputs inspected (all store paths, mode `0444` unless noted):

- `environment.sh` →
  `/nix/store/24dihfh64a72svpyd567wzw0rn1379hc-hm_sessionenvironment.sh`
  (SHA-256 `e841cd61364e2d781e15318653d979b04c105a8dda584d767b1c5ad4fe3261d8`)
- `environment.d/10-home-manager.conf` →
  `/nix/store/ba27xbxvbzn7j10l0vmjwlj5c7gz0w97-hm_environment.d10homemanager.conf`
- `environment.d/90-desktop-path.conf` →
  `/nix/store/sn0x7453wjhnv1aml4qkxammqipnqfd2-hm_environment.d90desktoppath.conf`
- `.profile` → `/nix/store/s4ars7s6n9lh742vzn2hp7vajc9209dn-profile` (SHA-256
  `e6dca471141bc8849f46f89dcbbd383bbdc74cb83ebab5ec80a869526b110f9c`)
- `.local/libexec/start-desktop-session` →
  `/nix/store/n74ym40j08c5y7fv3wi7qalnlmf71lnv-start-desktop-session.sh`
  (SHA-256 `6136d9033770c8248ad70657e148e95ae60971cb76c55ded4cf0eb90b86e724c`)
- `bash/.keep` → `/nix/store/f8bfhr9xjr4sn6lq20m6l6vbvcijnjfy-hm_bash.keep`
- `X11/.keep` → `/nix/store/4y5yig5bc7zk9skg2h04sal1rbv5sic9-hm_X11.keep`

`sh -n` parsed all three sourced/generated files without error.
`shellcheck 0.11.0 -s sh` on the launcher reported only one `SC1091`
informational note for the intentionally unresolved rendered path; there was no
warning-level finding.

## 3. Assessment

### 3.1 Allowlist and secret leakage

`systemd.user.sessionVariables` receives only
`lib.getAttrs desktopNames config.home.sessionVariables`. The rendered set
contains 33 names; the generated `environment.sh` exports the 30 that originate
from this option. The allowlist is composed of XDG roots, cursor settings,
editor/pager, and per-tool state/cache/directory pointers (`CARGO_HOME`,
`RUSTUP_HOME`, `GOPATH`/`GOBIN`/`GOMODCACHE`/`GOCACHE`/`GOENV`,
`TRITON_CACHE_DIR`, `CODEX_HOME`, `KIMI_CODE_HOME`, `GROK_HOME`,
`NPM_CONFIG_USERCONFIG`) plus the static desktop defaults from
`lib/session-environment.nix`.

A search for `proxy`, `token`, `secret`, `password`, `api key`, and `auth`
across the rendered environment, the systemd variable map, and the quoting
fixture found only the `XAUTHORITY` path name; there is no proxy, token, hook,
or credential value in the exported set. Proxy variables exist in this
configuration only for the `nix-daemon` service (`nixos/options/nix.nix`), not
in this user environment.

The explicit exclusion of `TERMINFO`, `TERMINFO_DIRS`, and `HISTFILE` from
`desktopNames` is deliberate and correct: those stay in the interactive shell
only. The exported agent home variables are directory paths, not secrets —
credentials inside those directories remain protected by ordinary file
permissions and are not copied into the session bus or user-manager environment.
Because every consumer runs as the same UID, exporting these paths crosses no
privilege boundary.

Home Manager also merges `LOCALE_ARCHIVE_2_27` and `XDG_DATA_DIRS` from other
modules into `systemd.user.sessionVariables`; the allowlist cannot exclude them,
but both values are benign and contain no secret material.

### 3.2 Quoting and escaping of generated assignments

`environment.sh` is generated exclusively from Nix data with
`lib.escapeShellArg (toString value)` per assignment, and the PATH prefix is
also wrapped in `escapeShellArg`. Values are single-quoted, with embedded single
quotes escaped as `'\''`.

A hostile-value fixture was rendered through the same expression and sourced
under `/bin/sh` with values containing `'`, `"`, `$(…)`, backticks, a newline,
`;`, spaces, and `$`. No command executed (`eval/PWNED*` was not created), every
value round-tripped byte-for-byte, and the pre-existing PATH survived. This
confirms the quoting contract, including for newline and command substitution
payloads.

### 3.3 PATH growth guard

The fragment is wrapped in `if [ -z "${DOTFILES_DESKTOP_ENV_LOADED-}" ]` and
sets `DOTFILES_DESKTOP_ENV_LOADED=1` before exporting. The harmless `-` default
keeps the test safe under `set -u` (the launcher uses `set -eu`). Re-sourcing
the fragment in the same process tree left PATH byte-identical and the marker
still `1`, so nested login shells cannot grow PATH. The marker is user-writable
state; clearing it only re-runs idempotent exports and re-prefixes PATH once,
which stays within the same-user boundary.

The PATH line uses `"${PATH:+:}$PATH"`: the `${PATH:+:}` expansion inside double
quotes prevents a leading/trailing empty field, and the unquoted `$PATH` is safe
because assignment context does not word-split. An empty inherited PATH yields a
single trailing separator, which is benign.

### 3.4 `.profile` and desktop-session launcher

`home/files/session/profile` contains exactly one command: a POSIX `.`
(dot-source) of the rendered `environment.sh`. It does not start an interactive
shell, does not load Nushell startup files, and contains no user-controlled
expansion beyond the fixed XDG path substituted at evaluation time. The path
comes from `config.xdg.configHome`, not from the environment at runtime.

`home/files/libexec/start-desktop-session.sh` is a fixed `/bin/sh` script with
`set -eu`. It sources the same fragment, then invokes rendered absolute store
paths:

- `dbus-update-activation-environment --systemd <allowlist> PATH DISPLAY WAYLAND_DISPLAY SWAYSOCK XDG_CURRENT_DESKTOP`
- `systemctl --user start sway-session.target`
- `systemctl --user start xdg-autostart-if-no-desktop-manager.target`

`environmentNames` is produced with `lib.escapeShellArgs desktopNames`, so the
name list is a static, properly quoted set of identifiers. The executable paths
are evaluation-time `pkgs.dbus` / `pkgs.systemd` store paths, not PATH lookups,
so a poisoned PATH cannot redirect them. The script is installed
`executable = true`; the store source itself is mode `0444` and the activation
symlink is owned by the user, matching Home Manager's normal model. There is no
`eval`, no unquoted variable expansion, no temporary-file creation, and no write
outside the user's own configuration.

`dbus-update-activation-environment` forwards the allowlist plus `DISPLAY`,
`WAYLAND_DISPLAY`, `SWAYSOCK`, and `XDG_CURRENT_DESKTOP`. Passing a variable
that is unset (for example `DISPLAY` under a pure Wayland login) is a functional
warning from that tool, not a security issue; it cannot inject a value because
the arguments are literal names.

### 3.5 `.keep` state sentinels

`xdg.stateFile."bash/.keep"` and `xdg.stateFile."X11/.keep"` render empty
regular files (mode `0444` in the store) and are installed as Home Manager
symlinks under `$XDG_STATE_HOME/{bash,X11}/`. They contain no data and no
executable content. Their purpose is to force Home Manager to create the parent
state directories so `HISTFILE` and `XAUTHORITY` parents exist before first use.

The files are immutable store symlinks, so a later process cannot rewrite the
sentinel content through the link. The containing directories remain user-owned
and user-writable, as required for mutable history and Xauthority state. Home
Manager's putter owns collision and symlink handling at the target path; this
option uses the default `force = false`, so an existing unmanaged target is not
overwritten. That behavior is a Home Manager property, not a weakness introduced
here.

### 3.6 Runtime ordering with `graphical-session.target`

The comment in `env.nix` states the intended contract: the user manager is not a
child of Sway, so its static environment must be present before
`graphical-session.target` starts launcher services. The design matches that:
`systemd.user.sessionVariables` feeds `10-home-manager.conf` before targets
start, and the launcher runs after the compositor is up.

NixOS's user-manager module installs upstream `graphical-session.target`,
`graphical-session-pre.target`, and `xdg-desktop-autostart.target` units, and
the evaluated NixOS configuration contains both `sway-session` and
`xdg-autostart-if-no-desktop-manager` user targets, so both
`systemctl --user start` calls in the launcher resolve to real units. The
ordering is therefore consistent: environment first, compositor/session target
next, autostart last. This was verified from the evaluated
`nixosConfigurations.nixos` and the pinned nixpkgs `systemd/user.nix` unit list.

The `90-desktop-path.conf` fragment deliberately loads after
`50-systemd-path.conf` so the personal PATH prefix survives NixOS's PATH
baseline; the `${PATH}` expansion there is supported systemd `environment.d`
syntax.

### 3.7 Supply context

Selected outputs `kitty 0.51.1`, `dbus 1.16.4`, and `systemd 262.2` match the
assignment. Advisory scanning and its adjudication are recorded in
`scanner.txt`; no applicable critical vulnerability was identified in those
closures.

## 4. Findings

No critical behavior, credential/token/proxy leakage, command injection,
insecure file creation, or privilege-boundary violation was identified within
the recorded scope.

Non-critical observations were skipped as a group under the audit instruction;
they were not expanded, remediated, or individually reported. They include
advisory matches below the critical threshold in transitive closure packages and
the functional (non-security) rendering caveats listed under limitations.

## 5. Limitations

- The evaluation used a stub `zhongdou-sans` input because the real local input
  path is outside this sandbox. The option does not reference that input, so
  this does not affect the audited rendering.
- `vulnix` matches advisories without honoring CPE vendor/target software, so
  its raw output contains false positives. Every `>=9.0` match was adjudicated
  manually against the NVD configuration and the actual derivation identity (see
  `scanner.txt`); remaining matches are version/advisory matches, not binary or
  SBOM proof, and the absence of a match is not proof of safety.
- Home Manager merges `sessionVariables` from all modules, so this option's
  allowlist governs only the names it selects; other modules can add benign
  values such as `LOCALE_ARCHIVE_2_27` and `XDG_DATA_DIRS`. The `XDG_DATA_DIRS`
  value in `10-home-manager.conf` contains shell-only `${XDG_DATA_DIRS:+…}`
  syntax from the upstream Home Manager xdg module. That is a pre-existing
  functional quirk outside this entity, not a security finding.
- The rendered files use literal `/home/otakutyrant` XDG paths computed at
  evaluation time. Relocating the account or overriding `HOME` at runtime would
  leave stale paths; this is a functional property, not a boundary crossing.
- Symlink/collision handling at install targets is implemented by Home Manager's
  putter, which is outside this entity's owned artifacts.
- The NVD window covers the 2021–2026 yearly feeds supplied to vulnix; older
  CVEs are outside that scanner run.

## 6. Next step

No follow-up is required for this identity. The monitor may integrate this
result into the inventory and ledger. If the option, any owned artifact, the
selected package versions, or the enabled configuration changes, the identity
changes and a fresh audit is required.

## 7. Result

`completed` — no critical finding within the recorded scope, and a real `vulnix`
1.12.5 scan of the selected runtime closures succeeded. Scanner details,
evidence, and the critical-score adjudication are in `scanner.txt`.
