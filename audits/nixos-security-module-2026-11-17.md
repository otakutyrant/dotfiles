# Audit worker report: NixOS security module

- **Entity:** `module/nixos/options/security.nix`
- **Exact target SHA-256:**
  `0ea06542750e91d25e63c6b6bb49d0aaeb10ee9f330e438263a37877c1f70cb6`
- **Checkout revision:** `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`
- **Review date:** 2026-11-17 UTC
- **Initial working tree:** clean (`git status --short` produced no entries)
- **Status:** Partial. No critical issue identified in the inspected scope; Nix
  policy and installed controller-rule contents received no scanner coverage.

## Scope and controls reviewed

The root `AGENTS.md`, `.envrc`, `flake.nix`, `flake.lock`, and `nurfile` were
inspected as data before the target review. No apparent malicious control
content was found. This is an explicitly user-owned trusted dotfiles checkout.
The requested target hash matched the file on disk. No repository or upstream
code, tests, builds, Nix evaluation, or activation were run. Source files were
not edited.

Manual review covered `nixos/options/security.nix` and narrowly needed context:
`nixos/configuration.nix` module loading, `nixos/options/users.nix` group
membership, `nixos/options/boot.nix` loading `uinput`,
`home/options/services/default.nix` polkit agent,
`home/options/services/swayidle.nix` swaylock invocation, relevant README
desktop description, and the pinned nixpkgs identity in `flake.lock`
(`cd4ea8d57de16f4810bc5f14207bac45fbf19f67`). The package
`pkgs.game-devices-udev-rules` is selected from that nixpkgs input; its
installed rule contents were not present in the reviewed source and were not
evaluated or built.

The module keeps sudo password authentication for wheel, enables polkit, creates
a swaylock PAM service, installs controller udev rules, and grants mode `0660`
on the static `/dev/uinput` node to group `uinput`. The named normal user
belongs to both `wheel` and `uinput`; the kernel module is loaded, making that
device grant effective. Swayidle invokes swaylock with `-f`, and Home Manager
enables a graphical polkit agent. The module contains no evident install/update
hooks, secret literals, network egress, file persistence, or general process
execution. Its privileged effects are NixOS policy declarations for PAM, polkit,
sudo, groups, and udev. `uinput` grants group members virtual input injection
through a device node; no physical input-device read grant is visible in this
module. The exact controller udev permissions and evaluated PAM/polkit policy
remain unverified.

## Findings

Critical findings: **0**. Noncritical observations skipped: **1**. No malicious
behavior was evidenced by the inspected source. This is not a claim about the
full built configuration or the upstream package contents.

## External scanner

Trivy 0.72.0 was run on the exact target with its secret and misconfiguration
scanners. The exact command, UTC report time, exit status, diagnostics, and
coverage are retained in
[scanner evidence](nixos-security-module-2026-11-17-scanner.txt). Its secret
scan returned no findings. It detected zero supported configuration files and
therefore did not assess Nix privilege policy. It used embedded checks after
finding no cached downloadable checks bundle; no vulnerability DB was used. The
scanner result does not establish a clean Nix policy audit.

## Limitations and next step

This review did not evaluate the NixOS module graph, inspect the realized
`game-devices-udev-rules` files, verify runtime `/dev/uinput` ownership, inspect
effective polkit rules or PAM stack, or test a running session. Those checks
would require the separately authorized environment/build/runtime scope. The
review is limited to the exact source file and stated narrow context. The worker
operated in the supplied dedicated checkout; the outer sandbox's mount and
network enforcement were not independently verified by this report.
