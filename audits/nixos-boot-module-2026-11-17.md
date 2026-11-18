# Boot module audit worker report

- Entity: `module/nixos/options/boot.nix`
- Exact file SHA-256:
  `87391a7305543d92a8a4640a3f72a7eec07b08adb56da82e570b67fe308d26a6`
- Checkout commit: `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`
- Date: 2026-11-17 UTC
- Outcome: **Partial coverage; no critical finding identified in the inspected
  scope.**

## Scope and method

Inspected root `AGENTS.md`, `flake.nix`, `flake.lock`, and `nurfile` as data
before the module review. No malicious control content was identified. Manually
reviewed the target and the narrow context in `nixos/configuration.nix`,
`nixos/hardware-configuration.nix`, `nixos/options/security.nix`, `users.nix`,
`nvidia.nix`, and `graphics.nix`. These adjacent files informed the target's
effective exposure; they were not audited as separate entities. No source code,
repository command, Nix evaluation, build, activation, or upstream code was
executed. The working tree was clean before writing the worker artifacts.

## Critical findings

None identified. Noncritical observations skipped: **1**.

## Evidence and security boundaries

- `boot.nix:4-7` enables systemd-boot and sets
  `boot.loader.efi.canTouchEfiVariables = false`. The latter constrains NixOS
  boot installation's firmware variable changes; it does not establish Secure
  Boot, EFI integrity, or root filesystem encryption. The generated hardware
  configuration mounts `/boot` as VFAT with `fmask=0022` and `dmask=0022`, with
  no evidence here of unprivileged write access.
- `boot.nix:8-18` makes NVIDIA modules available in the initrd and requests them
  after boot. The adjacent NVIDIA module selects the open kernel module and a
  pinned driver source through the flake package sets. This increases early
  kernel driver exposure, but the reviewed configuration provides no evidence of
  a critical exploitable vulnerability or malicious behavior.
  `availableKernelModules` alone does not prove each driver loads in the initrd.
- `boot.nix:19-20` loads `uinput`; the adjacent security and user modules define
  its device group and membership. No critical exploit was demonstrated in the
  reviewed scope.

No direct network egress, credentials, install hooks, persistence service, or
shell execution is declared by the target module. The boot loader and kernel
module choices have privileged effects at activation, which was expressly
excluded.

## Scanner and limits

Trivy 0.72.0 scanned the exact target file on 2026-11-17 02:56:49–02:56:53 UTC.
It exited 0 and reported zero secret matches. Its misconfiguration scanner
detected zero supported configuration files; **Nix policy was not covered**.
Exact command, checks-bundle retrieval time, output counts, and coverage are in
[scanner evidence](nixos-boot-module-2026-11-17-scanner.txt). No dependency
vulnerability database result applies to this source-only target. The audit
remains partial because there was no supported Nix policy scan or runtime
validation, and evaluation/build/activation were excluded by the request.

No source changes or remediation were made. Any later review of Secure Boot
posture, runtime device permissions, driver loading, or actual boot behavior
would require separately authorized scope and, for runtime claims, execution
evidence.
