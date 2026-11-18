# Hardware configuration audit worker report

- Entity: `module/nixos/hardware-configuration.nix`
- Exact file SHA-256:
  `2e3612b1a961e7fa07b52d1eb28f64ac492022d8c4bd4f221f94b7e2f11d5b0e`
- Checkout commit: `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`
- File provenance: tracked at mode `100644`; latest file commit
  `74be3a9de1300668b9eaeff97c577ffc79e74a31` (2026-06-22); generated-header
  claim is present but generator execution was not verified.
- Date: 2026-11-17 UTC
- Status: **partial**. No critical issue identified in the inspected scope;
  external secret scanning succeeded, while Trivy provided no NixOS
  misconfiguration coverage.

## Scope and method

Read the root `AGENTS.md`, `flake.nix`, `flake.lock`, and `nurfile` as data. The
checkout is explicitly user-owned and trusted under the supplied instructions.
The fetched pinned nixpkgs source is not thereby trusted; its root `flake.nix`
and `default.nix`, and the Trivy package declaration, were inspected as data
before using its packaged binary. No malicious control-file content was
identified in the inspected files. No repository workflows, upstream application
code, system evaluation, activation, or tests were run. Nix evaluated the pinned
Trivy package expression for realization; the substituted Trivy binary then ran
within this sandbox.

Reviewed the exact module plus `nixos/configuration.nix`,
`nixos/options/boot.nix`, `nixos/options/storage.nix`, and the pinned
`installer/scan/not-detected.nix` import. This covers the module's direct import
and narrow boot/storage context, not the full NixOS configuration or live host.

## Result

The module contains standard kernel module selections, UUID-based root and EFI
mounts, an empty local swap list, an x86_64 host default, and an AMD microcode
default tied to redistributable firmware. The narrow context adds systemd-boot,
disables writes to firmware boot variables, enables redistributable firmware by
default, and declares zram plus a swap file. No credential literal, network
endpoint, persistence command, unexpected import, privileged service
declaration, or critical least-privilege violation was found in the inspected
scope.

**Critical findings: 0. Non-critical observations skipped: 2.** The skipped
observations were not expanded or remediated under the requested reporting rule.
No evidence of malicious behavior was found.

Trivy 0.72.0 scanned the exact file with 105 secret rules and returned no
results. Its misconfiguration scanner reported `Detected config files num=0`;
thus no NixOS policy result can be inferred. Exact commands, times, exit
statuses, sanitized output, retrieval time, and coverage are in
[scanner evidence](nixos-hardware-module-2026-11-17-scanner.txt).

## Limits and next step

This static review cannot verify that UUIDs resolve to intended devices,
firmware Secure Boot state, boot artifacts, actual encryption, effective merged
NixOS options, microcode delivery, or runtime permissions. The scanner does not
support this Nix module as a configuration target in the recorded run. Retain
this as a partial audit of the exact SHA-256; a later review would need a
NixOS-aware static policy tool or authorized system evidence to close those
gaps. Source files were not edited.
