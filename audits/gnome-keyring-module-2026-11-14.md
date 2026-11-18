# GNOME Keyring Home Manager module audit

- **Entity:** `module/home/options/services/gnome-keyring.nix`
- **Audited file:** `home/options/services/gnome-keyring.nix`
- **SHA-256:**
  `6a93fcaf6379464b0ab2d1e1ddb27fd747503950c906028c91f82c7e9e5ae5b5` (verified
  locally)
- **Date:** 2026-11-14 UTC
- **Outcome:** Partial audit. The static module review and file secret scan
  completed, with no critical issue identified; dependency vulnerability
  scanning and upstream binary review remain uncovered.
- **Critical findings:** 0
- **Noncritical findings skipped:** 0

## Scope and evidence

I read `AGENTS.md`, `flake.nix`, `nurfile`, and the repository's TOML control
manifests as data before related work. They contained no apparent malicious
control instructions. I did not run repository code, activate services, read
live secrets, or run upstream code. I inspected the pinned Home Manager service
module, pinned nixpkgs package expression, and already present Nix store D-Bus
activation files as static data.

The target module overrides `pkgs.gnome-keyring` with
`useWrappedDaemon = false`, enables Home Manager's `services.gnome-keyring` with
only `components = [ "secrets" ]`, and publishes package-provided
`org.freedesktop.secrets` and GCR `org.gnome.keyring.SystemPrompter` D-Bus
activation files through `xdg.dataFile`. The pinned Home Manager service
definition starts the configured daemon as a user service with
`--start --foreground --components=secrets`; it has no privileged service
setting. The pinned nixpkgs package expression gives the default wrapped daemon
a `cap_ipc_lock` wrapper, while this override avoids that wrapper and the D-Bus
activation file inspected in the store points to the ordinary daemon path. The
package expression pins GNOME Keyring 50.0 to a source hash. No package-specific
patch or build/install hook is added by the target module; upstream
source-to-release equivalence was not independently verified.

The module's activation entry runs between `linkGeneration` and `reloadSystemd`.
It checks for a user bus socket under `XDG_RUNTIME_DIR`, falling back to
`/run/user/$(id -u)`, and calls D-Bus `ReloadConfig` on that explicit Unix
socket. If no bus exists during Home Manager activation, it does nothing; a
later user bus can discover the installed activation files. This activation step
does not request elevated privileges or access keyring contents. The profile's
desktop entry sources a declared public environment, updates D-Bus/systemd
activation environment before starting session targets, and the Sway
configuration calls that entry. The greeter's separate `dbus-run-session` is for
the `greeter` account. The same Home Manager configuration is imported by
integrated NixOS and standalone Home Manager outputs in `flake.nix`; the module
does not depend on NixOS's daemon wrapper or PAM integration. There is no
automatic PAM unlock in the inspected configuration, so first use may require an
interactive keyring prompt through GCR.

Credential access is intentionally exposed through the user's Secret Service
D-Bus API. The module does not add network egress, device access, filesystem
permissions, root service privileges, or a separate credential export.
Persistence is limited to declarative user D-Bus activation files and the Home
Manager user service. No malicious behavior or critical least-privilege
violation was evident in the reviewed text. The review does not establish the
safety of the GNOME Keyring, GCR, D-Bus, Electron, or systemd binaries
themselves, nor inspect live bus ownership or secrets.

## External scan

Trivy 0.76.2 scanned the exact module file with its secret scanner at 2026-11-14
15:23:23 UTC and exited 0 with no findings. The command, sanitized output, and
coverage limits are in
[scanner evidence](gnome-keyring-module-2026-11-14-scanner.txt). This module has
no directly owned static file or dependency lock. Trivy reported zero
language-specific dependency files; a Nix module dependency vulnerability scan
is unsupported by this file scan. No vulnerability database was queried, so
there is no database date. Dependency and upstream binary vulnerability coverage
remains outside this worker's static module result.
