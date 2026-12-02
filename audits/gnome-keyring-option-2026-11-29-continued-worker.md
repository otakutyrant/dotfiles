# Continued audit: GNOME Keyring Home Manager option

- **Date / status:** 2026-11-28 UTC; partial static review. No new confirmed
  high or critical issue in the inspected scope. Noncritical observations were
  skipped in aggregate.
- **Identity:** `module/home/options/services/gnome-keyring.nix`, SHA-256
  `6a93fcaf6379464b0ab2d1e1ddb27fd747503950c906028c91f82c7e9e5ae5b5`
  (rechecked); checkout `83c4a8ca04e157dce758c35f995feccfe4fba065`; host
  `nixos-26.05`. The lock selects nixpkgs
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67` and Home Manager
  `7bfff44b465909f69a442701293bc0badcf476dc`.
- **Control files:** Read root `AGENTS.md`, `flake.nix`, `flake.lock`,
  `nurfile`, and root TOML manifests as data; no malicious control instruction
  identified. `audit-worker-report.md` is absent. Earlier
  [option](audits/gnome-keyring-module-2026-11-14.md),
  [GNOME Keyring](audits/gnome-keyring-2026-11-17.md), and
  [GCR](audits/gcr-2026-11-17.md) reports were used only as prior evidence.

## Findings and boundaries

1. The exact [option](home/options/services/gnome-keyring.nix) selects
   `pkgs.gnome-keyring.override { useWrappedDaemon = false; }`, enables only
   `components = [ "secrets" ]`, and installs the package's Secret Service and
   GCR SystemPrompter activation files through `xdg.dataFile`. The inspected
   nixpkgs `pkgs/by-name/gn/gnome-keyring/package.nix` pins version 50.0 and
   source hash `sha256-y9cgYsU8lwK8LEczmRrV8FHKaCiCswkFooKbzxqOzHw=`; its
   privileged-wrapper substitution is conditional on `useWrappedDaemon`. The
   installed Secret Service file invokes the ordinary
   `/nix/store/jfgn992hs3kp1bpfxv0hys4l3zff2i0a-gnome-keyring-50.0/bin/gnome-keyring-daemon --start --foreground --components=secrets`.
   The inspected Home Manager service module starts the same component set as a
   user service attached to `graphical-session-pre.target`. Neither inspected
   executable has a setuid mode bit (`0555`). This option grants no root service
   or wrapper capability.
2. The installed GCR 3.41.2 `org.gnome.keyring.SystemPrompter.service` points to
   `/nix/store/qxav6hssh1fgf8qclphnf0i7iglayk12-gcr-3.41.2/libexec/gcr-prompter`
   on the user service search path. The prior
   [GCR source review](audits/gcr-2026-11-17.md) reports D-Bus sender/object
   matching and per-prompt secret exchange; the installed service file was
   rechecked here, while those source paths were not independently re-audited.
   GNOME's [GCR 3 API](https://gnome.pages.gitlab.gnome.org/gcr/gcr-3/)
   describes the local secret exchange. Session-bus clients can request Secret
   Service operations and prompts under the user's identity; this is the
   intended credential IPC boundary, not per-application isolation or evidence
   of secret access.
3. The option's Home Manager activation entry checks for a user bus socket at
   `XDG_RUNTIME_DIR/bus` (with `/run/user/<uid>/bus` fallback), then calls
   `org.freedesktop.DBus.ReloadConfig` via `busctl --address=unix:path=...`
   between `linkGeneration` and `reloadSystemd`. It does not read keyring data.
   With no bus socket, it skips the reload; subsequent bus startup is the
   remaining discovery path. The inspected NixOS configuration enables greetd
   and a swaylock PAM stack, but does not declare GNOME Keyring PAM unlock. The
   approved desktop entry sources declared session environment and updates user
   D-Bus/systemd activation variables. No network listener, device grant, new
   secret export, or extra filesystem permission is declared by this option.

## Checks and limits

Read-only checks: `git rev-parse HEAD`, `git status --short`,
`sha256sum home/options/services/gnome-keyring.nix`,
`rg --files --hidden -g "*.toml"`, targeted `rg -n` searches of `home/`,
`nixos/`, and `audits/`, Nushell `open --raw` of the option, configuration
entrypoints, root manifests, Home Manager and nixpkgs module/package text, and
installed D-Bus service files; `stat -c "%a %U:%G %n"` on the two installed
executables. No repository code, build, service, upstream command, or
live-secret access was run. Existing untracked scanner files and
`.gnome-vulnix-cache/` were left untouched and **not interpreted as a
closure-scan result**. This report does not establish dependency/closure
vulnerability coverage, live D-Bus ownership, runtime behavior, or
source-to-binary equivalence. The separately planned external closure scan
remains outstanding; do not mark this audit completed on this report alone.
