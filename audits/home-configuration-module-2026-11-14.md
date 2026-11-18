# Bounded audit: `home/configuration.nix`

- Date: 2026-11-14 UTC. Checkout: `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`;
  target SHA-256:
  `29a50e8296cc423c3125e85ffdd89768725bc50ba0054982a079b40175674bab`.
- Scope: import discovery, profile identity, session PATH and XDG interface,
  integrated and standalone Home Manager wiring, activation implications, and
  least privilege. Imported module internals and package dependencies are
  separate entities. Read-only source review; no application code, evaluation,
  build, or activation executed.
- Control files inspected as data: `AGENTS.md`, `flake.nix`, `flake.lock`,
  `.envrc`, and `nurfile`. No malicious control content observed. The repository
  identifies as the user's trusted dotfiles checkout; this is not a trust
  inference from Git metadata. Working tree was clean before these report
  artifacts.
- Prior quota-exhausted sandbox attempt is not credited as coverage. This worker
  ran in the isolated checkout mount; `~/Projects` was absent. The trusted
  launcher's exact outer invocation is unavailable inside this worker, so its
  full network and mount policy was not independently verified here.

## Result

No critical issue identified in the inspected scope. Noncritical findings
skipped: 0. This is a bounded static review, not proof of safety for imported
modules, packages, activation scripts, or dependencies.

`home/configuration.nix` imports `../lib/import-modules.nix` and applies it to
`./modules` and `./options`. The helper recursively selects regular `.nix` files
in sorted attribute-name order; the entrypoint does not import `nixos/` or
dynamically execute an external path. Automatic inclusion of new files is
intentional and makes repository write access the relevant trust boundary.

The profile sets `home.username` from the flake-supplied `username`, fixes
`home.homeDirectory` to `/home/${username}`, and keeps `home.stateVersion` at
`26.05`. `flake.nix` passes the same `homeSpecialArgs` to the integrated NixOS
Home Manager user and the standalone `homeManagerConfiguration`, both importing
this entrypoint. The entrypoint itself does not require NixOS-only arguments.

`home.sessionPath` adds the user's local bin, the Home Manager profile bin, and
Cargo/Go bins under `config.xdg.dataHome`. `home.preferXdgDirectories` is a
module preference, not a global environment export; the imported
`home/options/env.nix` separately declares XDG base variables and
desktop/session propagation. Activation of the full profile would include the
imported modules and cursor theme; this review did not run activation or
establish their runtime behavior.

The entrypoint grants no network, IPC, device, service, credential, or elevated
process capability directly. Its broadest authority is importing all regular Nix
modules under the two trusted trees. `pkgs.bibata-cursors` is selected for a
cursor theme; its package contents are outside this entity's scope.

## Scanner and limits

Trivy 0.76.2 secret-scanned the exact target file at 2026-11-14T14:26:31Z with
exit status 0 and zero reported findings. See
[scanner evidence](home-configuration-module-2026-11-14-scanner.txt) for the
exact command and sanitized output. No vulnerability database was used. Trivy
did not establish Nix dependency vulnerability or Nix misconfiguration coverage.
No Kimi review was performed by this worker; quota availability was not
established here.
