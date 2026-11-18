# Audit worker report: `module/nixos/options/users.nix`

- **Date (UTC):** 2026-11-17
- **Status:** critical-found; static review complete within the stated scope,
  with Nix policy scanning unsupported by the external scanner used.
- **Identity:** `nixos/options/users.nix`, SHA-256
  `ff96869a363fd21cf96156f00301333dfa13763f4a0aee3da5a13d85b27d58f5`; checkout
  commit `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`.
- **Provenance:** dedicated user-owned dotfiles checkout; Git remote is the
  local `/home/otakutyrant/Projects/dotfiles` checkout. The file has no separate
  release artifact. The target digest matched the requested digest before
  review.
- **Working tree:** clean before the audit; only `audit-worker-report.md` and
  `scanner-evidence.txt` were added.
- **Scope:** the target, its NixOS import entrypoint, and narrowly needed
  Docker, sudo/polkit, NetworkManager, uinput, and Nushell settings. Root
  `AGENTS.md`, `flake.nix`, `flake.lock`, and `nurfile` were inspected as data
  first; no malicious control content was found. No repository or upstream code
  was executed, and no Nix evaluation, build, or activation occurred.

## Critical finding USR-001: Docker group grants root-equivalent daemon control

**Evidence.** `nixos/options/users.nix:11-16` places the normal user in
`docker`. `nixos/modules/development.nix:7` enables the system Docker daemon.
The scoped NixOS files contain no rootless Docker or daemon socket restriction
override. Docker documents that its rootful daemon socket is accessible to
`docker` group members and that the group grants root-level privileges:
[Docker Linux post-installation](https://docs.docker.com/engine/install/linux-postinstall/),
[Docker daemon security](https://docs.docker.com/engine/security/), and
[NixOS Docker guidance](https://wiki.nixos.org/wiki/Docker).

**Prerequisites and impact.** On an activated system with the rootful Docker
daemon and its group-accessible socket running, a process under this user
account can ask the daemon to launch a container with host filesystem mounts and
gain effective host root access. This bypasses the password requirement declared
for `wheel` in `nixos/options/security.nix:5`. The audit did not inspect the
live daemon or evaluate the NixOS result; the conclusion concerns the declared
configuration and Docker's documented behavior.

**Severity and confidence.** Critical least-privilege violation, high confidence
in the declared configuration and Docker's documented access model. Routine user
processes obtain a path to full host control, including privileged filesystem
and credential access, through a local IPC socket without sudo authentication.
Live activation and exploitation were not verified. No evidence of malicious
intent or exploitation was found.

**Recommended action.** Remove routine membership in the rootful daemon's
`docker` group and grant Docker access only through an explicitly authorized
privileged path, or use rootless Docker and disable the system daemon if the
workload permits. Verify the effective socket ownership and daemon mode after a
separately authorized deployment.

**Acceptance check.** After an authorized configuration change and deployment,
confirm the routine user cannot open the rootful Docker socket without an
explicit privilege grant, and confirm any intended rootless Docker workflow
still functions.

## Other scoped review

The module has no install/update hooks, network calls, credential literals,
persistence command, or executable payload; it declares one user and a Nix store
login shell. The adjacent settings make `wheel` sudo password-protected and
enable polkit; enable NetworkManager; configure a group-writable uinput device
for input injection; and configure Nushell to source a user-private API-key file
if present. These facts inform the privilege, device, network, and credential
assessment but do not establish another critical finding in this scope.
Noncritical findings individually skipped: **0**.

The target has no package dependency lock or release binary to compare. No
dependency vulnerability scan was applicable to this single local Nix module.
The Trivy secret scan covered the exact target and returned no matches; the
misconfiguration scan recognized no Nix config file, so a clean Nix policy
result is **not** claimed. See
[scanner evidence](nixos-users-module-2026-11-17-scanner.txt) for commands,
times, exit codes, bundle identity, and sanitized output.

The target's single responsibility is user account membership and shell
selection, consistent with the project's personal NixOS configuration purpose.
Broader design and product-scope review, CodeQL, live socket inspection, and
exploit validation were outside this one-entity audit. The worker's outer
sandbox invocation and network policy are not visible inside this session;
`scanner-evidence.txt` records the observed isolation facts and exact scanner
commands without reconstructing an unseen launcher command.

**Next step:** the critical issue was promptly reported to the user. Continue
the queue under the user's explicit ongoing authorization. Retain this dedicated
workspace and the evidence because it contains a critical finding.
