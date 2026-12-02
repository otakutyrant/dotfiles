# Continued audit: NixOS Nix option

- Entity: `module/nixos/options/nix.nix`
- Exact file SHA-256:
  `7ca9d09aec02f675b42027f26d7c22e42478d0aab4cfce0df57b51610966cccc` (verified
  in this checkout)
- Host release line: `nixos-26.05`
- Supplying package set: stable `nixpkgs`, locked revision
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`
- Checkout: `756390439992d84555f901c2edc1730c1e127aa2`; working tree clean
  before these two report files
- Review date: 2026-11-26 UTC
- Status: **partial**; effective flake evaluation and a new sandboxed external
  scan blocked

## Result and scope

No high or critical finding was established in the reviewed declarations and
pinned NixOS module defaults. Noncritical findings skipped in aggregate: none
identified for separate treatment. This is a static comparison, not a
verification of the effective flake output, generated `nix.conf`, running
daemon, or cache artifacts. The earlier
[2026-11-17 report](nixos-nix-module-2026-11-17.md) and its
[scanner evidence](nixos-nix-module-2026-11-17-scanner.txt) retain their
original exact-file scope and partial scanner status; neither is upgraded to
effective-configuration coverage here.

The checkout was explicitly designated trusted by the user and is under `~/tmp`.
Root `AGENTS.md`, `flake.nix`, and `flake.lock` were inspected as data before
this work; no malicious control content was identified. Git remote metadata was
not used to establish trust. No source, inventory, ledger, or system
configuration was changed; no build or activation ran.

## Static trust-boundary comparison

The flake declares `nixosConfigurations.nixos` through the stable input and
imports `nixos/configuration.nix`. That entrypoint recursively discovers
`nixos/options/nix.nix`. The target file sets four HTTPS substituters, adds the
CUDA and official cache public keys, and assigns the daemon HTTP(S) and SOCKS
proxy variables to `127.0.0.1:7890`. It also declares Nix feature flags, XDG
profile use, store optimization, and weekly garbage collection. Repository
search found no other `nixos/` declarations for `trusted-users`,
`allowed-users`, `sandbox`, `require-sigs`, or these cache settings.

The pinned upstream NixOS module at
[`nixos/modules/config/nix.nix`](https://github.com/NixOS/nixpkgs/blob/cd4ea8d57de16f4810bc5f14207bac45fbf19f67/nixos/modules/config/nix.nix)
declares `sandbox = true` and `require-sigs = true` as option defaults (lines
208–210, 265–267). With Nix enabled, it contributes
`trusted-users = [ "root" ]`, the official cache signing key, and the official
substituter with `mkAfter` (lines 368–374). The target supplies the same
official cache URL/key plus an additional CUDA signing key. A configured trusted
public key can authorize signed store objects regardless of which listed
substituter serves them; HTTPS and the local proxy do not replace signature
verification. The two mirror URLs have no separate keys in the target, so
acceptance of non-content-addressed objects remains contingent on a configured
trusted key and `require-sigs`. These are source-level conclusions; merged list
order and exact rendered values were not evaluated.

The pinned
[`nix-daemon.nix`](https://github.com/NixOS/nixpkgs/blob/cd4ea8d57de16f4810bc5f14207bac45fbf19f67/nixos/modules/services/system/nix-daemon.nix)
sets the daemon service environment from Nix variables, CA bundle, and
`networking.proxy.envVars` (lines 324–337), and declares
`nix.settings.sandbox-fallback = false` (line 397). The target's
`systemd.services.nix-daemon.environment` supplies proxy values on that service,
but without evaluation the final merge and any systemd overrides remain
unverified. The target's `no_proxy` bypasses the loopback proxy for localhost
and named mirrors; the other cache endpoints use the configured proxy if the
final environment matches the declaration. A process controlling that loopback
service could observe or redirect requests, while Nix signature checks would
still govern ordinary signed store substitution. Proxy ownership, runtime
traffic, and CA changes were not inspected.

The
[Nix 2.35 configuration reference](https://nix.dev/manual/nix/2.35/command-ref/conf-file)
documents `trusted-users` default `root`, `allowed-users` default `*`, `sandbox`
default `true`, and `require-sigs` default `true`; it warns that daemon trusted
users effectively have root authority. The source does not grant the interactive
user daemon trusted status. Ordinary clients may connect under the default
`allowed-users` policy but cannot thereby choose arbitrary untrusted
substituters or import unsigned input-addressed store objects. Build sandboxing
limits ordinary builds; the manual notes that fixed-output derivations can have
network access. This review does not prove the deployed daemon is running these
defaults.

The file contains no credential, secret path, install hook, or custom daemon
executable. Its persistence effects are declared Nix store optimization and
weekly generation garbage collection. The local flake input and packages
selected elsewhere in the configuration are outside this one-entity audit,
except where they block evaluation. No evidence of malicious behavior, privilege
escalation through this option, or a critical least-privilege violation was
found in the reviewed material.

## Evaluation and scanner limit

No trusted `codex-sandbox` or `kimi-sandbox` executable is installed in this
environment: `which` found neither, and `~/.local/bin/codex-sandbox` does not
exist. The flake's `git+file:///home/otakutyrant/Projects/Zhongdou-Sans` input
path also does not exist here. The required sandbox worker therefore could not
run, and no host-side `nix eval` was substituted for it. In particular,
`nixosConfigurations.nixos.config.nix.settings` and
`systemd.services.nix-daemon.environment` were **not** evaluated. A flake
evaluation may also fail on the missing local input even after a launcher is
restored. Generated `nix.conf`, daemon service unit, live daemon settings,
socket permissions, proxy service, and cache content were not observed.

The earlier Trivy 0.72.0 secret scan covered the nonempty exact target and found
no matches. It found zero supported Nix configuration files for misconfiguration
scanning and did not assess Nix policy or dependencies. A new scan could not be
run through the required trusted launcher. See
[continued scanner evidence](nixos-nix-option-2026-11-26-continued-scanner.txt)
for the inherited exact command, version, time, status, and the current blocker.
Kimi was skipped because no known quota evidence was available, as well as the
missing launcher; no quota-probing model call was made.

## Next step

Restore the trusted launcher and make the exact locked local input available to
its sandbox without broadening host access. Then evaluate only the two named
flake attributes and relevant service settings, compare their values with the
source-level expectations above, and run a scanner on supported nonempty input
inside that sandbox. Until then, retain **partial** status; do not treat this
review as completed effective Nix policy coverage.
