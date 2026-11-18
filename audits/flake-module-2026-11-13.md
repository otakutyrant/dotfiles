# Root `flake.nix` integration audit

Date: 2026-11-12 UTC. Scope: this copied dotfiles source snapshot's root
`flake.nix` at SHA-256
`5e5916480d26ff734b51cb978ca12241ae3b14a594a851a24c9faadfce59000d`. The snapshot
has no `.git` directory, so no enclosing commit or working-tree status could be
verified. The user explicitly classified this repository as trusted. The worker
inspected `AGENTS.md`, the root manifests/control files, and the local workflow
and architecture documents as data before scanning or any possible evaluation.
No malicious control-file content was identified.

## Result

No critical finding was identified in the inspected root integration module.
Noncritical findings skipped: 0. This is a completed static review of the
specified module, not a vulnerability assessment of its upstream inputs or
transitive packages. No flake evaluation, build, activation, upstream program,
project task, or deployment command was run.

## Integration and boundary review

- Five root inputs are declared and all five have nodes in `flake.lock`
  version 7. The lock records exact revisions and NAR hashes. `home-manager`
  follows the root `nixpkgs`; `zhongdou-sans` is a trusted local Git input with
  a locked revision. The root `tyrant-skills` input is owned by the trusted
  GitHub owner. Other upstream inputs remain separate entities for their own
  audits.
- The local overlay adds `pkgs.local` and `pkgs.unstable`; it does not replace
  ordinary nixpkgs package names. Its local derivations and the unstable package
  set were identified but their internals were outside this audit.
- NixOS imports `nixos/configuration.nix`, Home Manager's NixOS module, and the
  user's `home/configuration.nix` with global packages and the shared overlay.
  Standalone Home Manager imports the same user module with a separate nixpkgs
  import using the same overlay and `extraSpecialArgs`. The user module receives
  `username` and the pinned skills input; the NixOS module receives `username`
  and `hostname`. No root-level path grants or privilege escalation hook was
  found. Privileged settings and activations belong to downstream modules.
- `workflow-templates` links four Home Manager rendered sources. Its
  `builtins.match` expects the Nushell `extraEnv` string's documented
  `source-env <path>` shape; a changed shape would fail evaluation rather than
  execute arbitrary session code. The Nushell check in `nurfile` builds these
  derivations for static diagnostics. The root output itself does not run the
  installed scripts. Home Manager activation was not invoked.
- The root module contains no credential literal, environment-variable read,
  network command, service permission, or activation hook. Network fetches can
  occur when Nix resolves locked inputs or builds dependencies; those operations
  were not performed here. Downstream modules manage secrets, network services,
  and activation separately.

## Scanner and limits

[Scanner evidence](flake-module-2026-11-13-scanner.txt) records the exact Trivy
0.76.2 commands, exit statuses, times, scope, and sanitized results. Offline
secret scans of `flake.nix` and `flake.lock` returned zero findings. Trivy's
result does not cover Nix lock vulnerabilities. Scanner JSON is retained beside
the report. No CodeQL run was applicable to this Nix-only root module. No
dynamic test or exploit validation was performed. The worker was invoked in an
already-provided workspace; its outer sandbox launcher, mount list, and network
policy were not visible for independent verification, so no claim about their
enforcement is made.

Next step: reconcile this worker result into the durable audit ledger from the
parent audit workflow, keeping lock-input and local-package audits separate.
