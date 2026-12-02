# Boot option audit worker report

- Entity: `nixos/options/boot.nix`
- Target SHA-256:
  `87391a7305543d92a8a4640a3f72a7eec07b08adb56da82e570b67fe308d26a6`
- Trusted dotfiles commit: `83c4a8ca04e157dce758c35f995feccfe4fba065`
- Host release: `nixos-26.05`; supplying package set: stable `nixpkgs` at
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`
- Date: 2026-11-26 UTC
- Outcome: **Completed within the recorded scope. No high or critical finding
  identified.**

## Scope and method

The checkout was clean before these two worker artifacts were written. I read
`AGENTS.md`, the prior [boot report](nixos-boot-module-2026-11-17.md) and
[scanner evidence](nixos-boot-module-2026-11-17-scanner.txt), and the
tyrant-project-security-audit skill and process. I reviewed the target plus
narrow context from `flake.nix`, `flake.lock`, `nixos/configuration.nix`,
`nixos/hardware-configuration.nix`, and the `security.nix`, `users.nix`, and
`nvidia.nix` options. Control files inspected as data showed no malicious
instruction. The current target hash matches the older partial audit, but that
report did not establish Nix policy coverage. No source, build, activation, or
repository script was executed.

Read-only `nix eval --json` queries of individual
`nixosConfigurations.nixos.config` attributes established the effective policy.
Exact queries and results are in
[scanner evidence](boot-option-2026-11-26-continued-scanner.txt). Nix 2.34.9
evaluation succeeded for the queried attributes; this is declarative evaluation,
not a build or observation of the running host.

## Findings

No high or critical finding was established. Lower-severity observations were
skipped in aggregate. In particular, the reviewed settings cannot establish
runtime device permissions, boot integrity, or driver exploitability without
further evidence.

## Security boundaries observed

- `boot.nix:4-7` enables systemd-boot and disables NixOS writes to EFI firmware
  variables. Evaluation confirms both settings, `/boot` as the ESP, and the
  default systemd-boot editor enabled. This setting does not assert Secure Boot
  or protect a person with physical access to an unencrypted disk. The generated
  hardware module mounts the VFAT ESP with `fmask=0022` and `dmask=0022`; no
  unprivileged write permission was established.
- `boot.nix:8-18` adds four NVIDIA modules to initrd availability and post-boot
  loading. Evaluation confirms all four in `boot.initrd.availableKernelModules`
  and `boot.kernelModules`; `boot.initrd.kernelModules` is only `dm_mod`, so
  availability alone does not prove initrd loading. The adjacent NVIDIA option
  selects the open kernel module and version `615.78.08`; the evaluated kernel
  version is `6.18.57`. No exploit or malicious behavior was established from
  these facts.
- `boot.nix:19-20` requests `uinput` after boot. The adjacent udev rule uses
  group `uinput`, mode `0660`, and a static device node, and the named user
  belongs to that group. This grants that user the ability to create virtual
  input events, consistent with the documented `wdotool` use. The target does
  not expose the device to all users through that rule.

The target declares no network egress, credential access, install hook, or
service. It changes privileged boot and kernel policy when activated; activation
was excluded.

## Scanner coverage and limitations

This worker is already inside the trusted `codex-sandbox` launcher. Its
executable is intentionally hidden from the inner environment; its absence here
is not a blocker. The outer launcher completed its trust check before this
session. Inside the sandbox,
`nix build --no-link --print-out-paths --impure --expr "(builtins.getFlake (toString ./.)).nixosConfigurations.nixos.pkgs.trivy"`
realized Trivy 0.72.0 from the pinned NixOS package set. This was tool
realization, not a build of the audited repository.

Trivy scanned the exact nonempty target with secret and misconfiguration
scanners on 2026-11-26 at 13:08:01–13:08:04 UTC. It exited 0 and reported no
secret matches. It downloaded its checks bundle during the scan, but did not
report the bundle's publication time. Its misconfiguration engine recognized
zero config files, so its empty result supplies **no Nix policy coverage**.
Manual review and the effective Nix evaluation recorded in this continuation,
rather than Trivy, support the policy observations above. The exact command and
sanitized output are in
[scanner evidence](boot-option-2026-11-26-continued-scanner.txt).

The completed outcome means no high or critical issue was identified in this
target's reviewed configuration and secret scan; it is not proof of runtime
safety. Runtime boot state, Secure Boot, device nodes, and driver behavior were
not tested. No source edits or remediation were made.
