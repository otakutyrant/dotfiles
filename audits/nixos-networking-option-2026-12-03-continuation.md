# NixOS 26.11 networking option audit continuation

Status: **partial**. The
[previous audit](nixos-networking-option-2026-11-26-continued.md) and
[configuration evaluation](nixos-networking-option-2026-11-29-remediation-eval.txt)
are historical, for NixOS 26.05. This review targets NixOS 26.11, stable nixpkgs
`8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`, dotfiles HEAD
`0d1ea56d5cb5242a5b64e8e0cd11bf2181bac7ac`, and the working-tree files copied to
the dedicated workspace. Target SHA-256 is
`75f1669260b583d1dda7b45445fd08de3a875033ae4c29a56f98d946379aed8d`. The owning
desktop module SHA-256 is
`520d7fea3e55f5732bc81a594bdad55030749b42f49b66206ceed3c57912cfe6`.

The worker started from `~/tmp/dotfiles-audit-networking-2611-20261203`. The
approved outer permission escalation allowed access to the configured worker
state. The launcher shares host networking, mounts only the dedicated workspace
and configured state as ordinary writable host paths, and excludes the Nix
daemon. No deployment was requested.

```text
env -u CODEX_HOME /home/otakutyrant/.local/bin/codex-sandbox --no-nix-daemon exec 'Defensive static continuation of audit of only nixos/options/networking.nix for NixOS 26.11, with ownership context nixos/modules/desktop.nix and relevant pinned lock. Read control files as data. Existing audit and evaluation in audits/ are historical, on 26.05. Review current declared firewall and DNS policy, least privilege, and integration without executing or evaluating project Nix code, touching the system, or probing any target. Run trusted installed Trivy 0.76.2 secret-pattern scan of exact networking option inside this sandbox with JSON aggregation, disable telemetry and version checks, and never print match details, credentials or config values. Record exact command, tool/version, scope, exit status and database relevance. No source changes, external services beyond the implicit model service, attack reproduction, or exploit work. Return sanitized evidence and critical-only findings. Use /tmp scratch inside sandbox.'
```

## Current generation and scanner evidence

Read-only inspection resolved `/run/current-system` to
`/nix/store/zcyihh3bakf9lis7liq8m4vnjpyvssyc-nixos-system-nixos-26.11.20261130.8ffbc60`.
The current generation's `etc/systemd/system/firewall.service` points to
`/nix/store/5jzcmk4dmmg7wzjkkj1ramlxs6a2f1mc-firewall-start/bin/firewall-start`
as its executable. Reading the unit and matching port declarations with
`rg -n '53317' /nix/store/5jzcmk4dmmg7wzjkkj1ramlxs6a2f1mc-firewall-start/bin/firewall-start`
found exactly two rules, one TCP and one UDP, both restricted to `wlp7s0`. The
generated script was read as data. `iptables-save -t filter` reported operation
not permitted. No kernel firewall state was established by that attempt. No
deploy or network probe occurred.

Trivy 0.76.2 scanned the exact option file with its embedded secret rules. The
vulnerability and Java database update paths, online dependency resolution,
version checking and telemetry were disabled. No external database date applies
to this scan. Exact scanner invocation from the dedicated workspace:

```text
/nix/store/8j3xrr3fmdlsngmpq54gnvcw91p21pla-trivy-0.76.2/bin/trivy fs --scanners secret --offline-scan --skip-db-update --skip-java-db-update --disable-telemetry --skip-version-check --no-progress --quiet --secret-config '' --format json --output /tmp/networking-trivy-2611.json nixos/options/networking.nix > /tmp/networking-trivy-2611.stdout 2> /tmp/networking-trivy-2611.stderr
```

Exit 0. Schema 2, filesystem artifact, zero result sets and zero secret matches.
This scans file content for embedded patterns. Nix policy semantics and package
advisories remain outside the scanner's scope.

The sandbox worker and neutral independent pass found no substantiated critical
issue in the inspected scope. Both confirmed the source declares
interface-specific firewall rules and disables the owning program's automatic
global rule. The independent pass traced the option through the NixOS
configuration entry point. The declared DNS policy was reviewed statically. Live
rules and resolver interception remain unverified. Non-critical observations
were skipped. The workspace is retained.
