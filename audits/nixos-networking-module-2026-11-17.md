# Networking module audit worker report

- Entity: `module/nixos/options/networking.nix`
- Exact target SHA-256:
  `75f1669260b583d1dda7b45445fd08de3a875033ae4c29a56f98d946379aed8d` (verified
  from file bytes)
- Date: 2026-11-17 UTC
- Checkout revision: `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`; target Git blob
  `069c5e142fcc96c576cda18c8fec62c9baf87ff4`; last target commit
  `91745c60096d6d61d7f4ac169bdcdd92cf984e4c` (2026-10-04)
- Provenance: user-declared trusted, user-owned dotfiles checkout; `origin` is
  the local `/home/otakutyrant/Projects/dotfiles` checkout. Git metadata records
  provenance, not independent trust. No separately published module artifact
  exists for source-to-release comparison.
- Working tree before report creation: clean. Source files were not edited.
- Status: **partial**. No critical finding identified in the inspected scope.
  Trivy scanned the exact file for secrets, but its Nix misconfiguration scan
  detected no supported configuration file; Nix policy conclusions are manual
  only.

## Scope and observations

Read root `AGENTS.md` and root manifests (`flake.nix`, `flake.lock`, `nurfile`,
`.envrc`, and `process-compose.yaml`) as data before the target review. No
malicious control content was observed. Read the target, its NixOS configuration
entrypoint, the nearby LocalSend enablement and user service, its preference
helper, the system security options, and the relevant README paragraph. No
repository or upstream code, build, evaluation, activation, install hook, or
update hook was executed. The project security audit skill's read-only workflow
was applied.

The module pins the internal Wi-Fi adapter path `pci-0000:07:00.0` to `wlp7s0`,
enables NetworkManager with `dns = "none"`, defines six ordered public DNS
resolvers, and opens TCP/UDP port 53317 only through
`networking.firewall.interfaces.wlp7s0`. The NixOS desktop module enables
LocalSend but leaves its module-wide firewall opening disabled. The Home Manager
user service starts LocalSend hidden and changes only the tray preference. These
adjacent declarations support the intended interface-scoped exception; this was
not verified by evaluating a NixOS configuration or observing live firewall
rules.

The module contains no command execution, fetcher, package build/update hook,
credential read, file write, setuid grant, or direct persistence mechanism. Its
network egress is DNS traffic to the six declared resolvers; its inbound
exposure is LocalSend's TCP/UDP port on the named Wi-Fi interface.
NetworkManager and firewall rules are system-level configuration and therefore
privileged when activated. The target grants no broad firewall port opening and
no extra filesystem, device, or IPC access. It does not itself bind the
LocalSend process to `wlp7s0`; the firewall declaration controls accepted
inbound traffic by interface. The match depends on the adapter's stated PCI path
and the host applying the link rule. Resolver behavior, precedence, and fallback
during Clash TUN operation remain runtime assumptions because NixOS evaluation
and activation were prohibited.

## Findings and scanner

Critical findings: **0**. No evidence of malicious behavior or a critical
least-privilege violation was found in the reviewed text. Noncritical findings
skipped: **0**. This is a scoped static assessment, not a claim that the host is
secure.

Trivy 0.72.0 secret scanning of the exact 1,142-byte target completed with exit
0 and zero reported secrets. Its debug log confirms a streaming scan of
`networking.nix` with 105 secret rules. The separate misconfiguration attempt
returned exit 0 but detected zero supported config files, so it supplies no Nix
policy evidence. Exact commands, times, checks-bundle digest, sanitized output,
and limitations are in
[scanner evidence](nixos-networking-module-2026-11-17-scanner.txt). CodeQL was
not run because this single Nix configuration file has no applicable CodeQL
language extractor in the requested scope.

The trusted launcher provided a sandbox view in which
`/home/otakutyrant/Projects` was absent and the dedicated `~/tmp` checkout was
present. The sandbox's shared networking was not separately restricted or tested
for gateway-only egress; no gateway-only isolation was requested or claimed. No
source or scanner data was uploaded by this worker. The Trivy misconfiguration
scan downloaded its checks bundle at the recorded time.

## Limitations and next step

No Nix evaluation, live resolver/firewall inspection, package behavior test, or
upstream source review was performed. Trivy secret scanning covers pattern
matches in the target text, while its policy scan does not cover Nix. The audit
owner should retain this report as partial coverage and, if stronger assurance
is needed, validate the rendered firewall and resolver behavior in an authorized
environment without treating this scanner result as a Nix policy pass.
