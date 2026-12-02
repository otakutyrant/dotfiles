# Networking module continuation audit

- Entity: `module/nixos/options/networking.nix`.
- Date: 2026-11-26 UTC. Status: **partial; one high-severity finding**. No
  critical finding identified in the reviewed scope.
- Exact module: SHA-256
  `75f1669260b583d1dda7b45445fd08de3a875033ae4c29a56f98d946379aed8d`, Git blob
  `069c5e142fcc96c576cda18c8fec62c9baf87ff4`, 1,142 bytes. Checkout commit
  `83c4a8ca04e157dce758c35f995feccfe4fba065`.
- Host release: evaluated `system.nixos.release = "26.05"`,
  `system.nixos.version = "26.05.20261020.cd4ea8d"`. Supplying package set for
  the NixOS networking and LocalSend options: stable `nixpkgs` at locked
  revision `cd4ea8d57de16f4810bc5f14207bac45fbf19f67` (NAR hash
  `sha256-vhe2jyvRCgufWPqDuDq1S3t3ypE+ka46IFutV02xKso=`). The flake also locks
  `nixpkgs-unstable` at `02c087f3fe673c9e317f206a627cb6b910336dbe` and Home
  Manager at `7bfff44b465909f69a442701293bc0badcf476dc`; neither supplies this
  NixOS option. Evaluated related package versions: LocalSend 1.17.0,
  NetworkManager 1.56.0, Clash Verge 2.4.7.
- Trust/control check: the checkout is of the user-declared trusted dotfiles
  repository; its origin points to the explicitly trusted local
  `~/Projects/dotfiles`. Read `AGENTS.md`, `flake.nix`, `flake.lock`, `nurfile`,
  `.envrc`, and `process-compose.yaml` as data. No malicious control content was
  observed. The prior [networking report](nixos-networking-module-2026-11-17.md)
  and [scanner evidence](nixos-networking-module-2026-11-17-scanner.txt) were
  reused for unchanged file identity and context, without treating their partial
  result as complete coverage.
- Working tree before audit output: no tracked edits or unrelated untracked
  files observed. Audit files are separate from source.

## NW-2026-11-26-01 — High: LocalSend is opened on every firewall interface

The target adds TCP and UDP 53317 only to
`networking.firewall.interfaces.wlp7s0`, with a comment that Docker, Clash TUN,
and future links should stay closed. However, `nixos/modules/desktop.nix` sets
`programs.localsend.enable = true` and does not set
`programs.localsend.openFirewall = false`. The locked stable nixpkgs LocalSend
module defaults that option to `true` and adds TCP and UDP 53317 to the global
`networking.firewall.allowedTCPPorts` and `allowedUDPPorts`. Read-only
evaluation of this exact flake returned `localSendOpenFirewall = true`, both
global port lists `[53317]`, firewall enabled, and both Wi-Fi interface lists
`[53317]`. The global list definitions point to the nixpkgs LocalSend module,
not to a declaration in the target.

Evidence locations: `nixos/options/networking.nix:19-24`,
`nixos/modules/desktop.nix:177-180`, and stable nixpkgs
`nixos/modules/programs/localsend.nix:17-27`. The effective-option evidence
gives **high confidence** in the configured global opening; actual host
reachability is unverified. This violates the stated interface restriction and
exposes the LocalSend listener to inbound traffic through any interface on which
the host firewall applies the global allowance. Exploitation of LocalSend itself
would require that its user service is running and reachable on such an
interface, plus an application vulnerability or an unwanted transfer
interaction; this review does not establish either. Severity is **high** because
it defeats an explicit network boundary for a persistent file-transfer service
on potentially less trusted interfaces, although no critical exploit was
demonstrated. Set `programs.localsend.openFirewall = false` in the owning NixOS
declaration. Acceptance check: read-only evaluation returns `[]` for both global
port lists and `[53317]` for both `wlp7s0` lists, followed by authorized runtime
rule inspection before relying on the boundary. No source fix was made in this
audit-only checkout.

## Other observations and limits

Read-only evaluation confirmed NetworkManager enabled with `dns = "none"`, the
target's six ordered public nameservers, `services.resolved.enable = false`,
`networking.resolvconf.enable = true`, and Clash Verge service/TUN modes
enabled. The target itself contains no execution hook, fetcher, credential read,
file write, package build/update hook, or privilege grant. Its security effects
are privileged network configuration at activation. The prior report's
firewall/resolver/LocalSend context was checked narrowly; no broad source or
dependency audit was repeated. Lower-severity observations were skipped in
aggregate.

Trivy 0.72.0 performed a fresh secret-rule scan of the exact target with exit 0
and no reported results. A fresh Trivy misconfiguration attempt detected zero
supported configuration files, so it provided **no Nix policy coverage**. The
exact commands, times, release checksum, exits, and sanitized evidence are in
[scanner evidence](nixos-networking-option-2026-11-26-continued-scanner.txt).
CodeQL was not run: this single Nix module has no supported CodeQL extractor or
appropriate query suite, so there is no database, SARIF, or alert count. The
report remains partial because available Trivy policy checks do not parse this
Nix module; secret patterns are not a substitute for Nix option or vulnerability
coverage. This local module has no dependency lockfile or separately published
artifact to scan or compare against the source. The read-only Nix evaluation is
useful configuration evidence, but no build, activation, live host
firewall/resolver inspection, or LocalSend runtime test was performed. The
sandbox exposes a private environment, not the host's live network state. The
sandbox's shared networking was not gateway-only filtered or tested as such;
gateway-only isolation was not requested. Its full outer launcher invocation and
mount list were not visible to this worker, so neither is represented as
verified. No source, inventory, or ledger files were edited. The inspected
module has one coherent networking responsibility and no separate product-scope
issue was identified within this narrow review.

Next step: fix the high-severity global firewall opening in the owning
declaration, then re-evaluate the effective firewall options and continue
policy/runtime verification in an authorized environment. Preserve this partial
report and scanner evidence with the audit record.

## Remediation follow-up — 2026-11-29 CST

The current `nixos/modules/desktop.nix` explicitly sets
`programs.localsend.openFirewall = false` while leaving the Wi-Fi-specific rule
in `nixos/options/networking.nix` intact. The changed desktop module has SHA-256
`199fbfeadb312b58bfe77b4801a09b51d029f877b6ad3c509f541c846ac9a6e5`. Read-only
evaluation of the current `nixos-26.05` flake, with stable nixpkgs locked at
`5b31ff946309736077f0c4ee23bb85d0a0a1c181`, returned `openFirewall = false`,
global TCP/UDP port lists `[]`, and Wi-Fi interface TCP/UDP port lists
`[53317]`; the exact command and output are in the
[remediation evidence](nixos-networking-option-2026-11-29-remediation-eval.txt).
This resolves finding NW-2026-11-26-01 in the proposed configuration. The
original partial audit and its high finding remain historical evidence for the
previous identity. No NixOS activation or live firewall inspection was done;
current runtime state and full re-audit coverage remain unverified.
