# Continued audit: `package/gnome-keyring`

- Date: 2026-11-27 CST (scanner runs 05:47–05:50 UTC). Status: **partial**.
- Host release: `nixos-26.05`. Supplier: stable `nixpkgs` at locked revision
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`.
- Version and artifact: GNOME Keyring `50.0`,
  `/nix/store/jfgn992hs3kp1bpfxv0hys4l3zff2i0a-gnome-keyring-50.0`, NAR hash
  `sha256-raMzMLYGBOqbq74L28bCEyUW1iqR0ukVs7NI/K9ZYgI=`. This matches the
  [2026-11-17 partial review](gnome-keyring-2026-11-17.md), which records the
  pinned GNOME source hash
  `sha256-y9cgYsU8lwK8LEczmRrV8FHKaCiCswkFooKbzxqOzHw=`.
- Configuration identity: `home/options/services/gnome-keyring.nix` selects
  `useWrappedDaemon = false` and only the `secrets` component. Checkout commit
  `37360702005f8fad244f642d02464af81a354e4f`.
- Dedicated trusted-dotfiles checkout:
  `~/tmp/dotfiles-audit-gnome-keyring-20261127`. Repository controls and prior
  report were inspected as data. The required trusted
  `codex-sandbox --no-nix-daemon exec` worker inspected the package and scanner
  inputs. Its first attempt used shell commands contrary to the repository's
  Nushell policy, so it was stopped; the resumed worker invoked checks through
  `nu -c`. Both attempts were read-only apart from audit evidence in the
  dedicated checkout. Upstream programs, builds, and lifecycle scripts were not
  executed.

## Scanner evidence and limits

The worker generated a
[CycloneDX input](gnome-keyring-2026-11-27-input.cdx.json) with 133 Nix output
identities derived from Nix's closure-path listing. In its no-daemon sandbox,
Nix printed the paths but then failed output validity, so their exact runtime
reachability was not confirmed there. The GNOME Keyring output itself was
independently hash-checked.

- OSV-Scanner 2.3.3 (`osv-scalibr` 0.4.2) ran
  `osv-scanner scan source --sbom audits/gnome-keyring-2026-11-27-input.cdx.json --format json --all-packages`
  from its exact
  `/nix/store/bplkg3hyn8mqyxrv3p1wxp0737nd76yb-osv-scanner-2.3.3/bin/osv-scanner`
  path. It exited 0. The [run record](gnome-keyring-2026-11-27-osv-scan.json)
  has exact command, start/end timestamps, stdout, and stderr. It parsed 133
  packages but filtered 132 local or unscannable identities; result ecosystems
  were empty. No vulnerability coverage of GNOME Keyring or its Nix dependencies
  is claimed. The scanner did not provide a database update date; retrieval was
  2026-11-27 05:48:09–05:48:11 UTC.
- Vulnix 1.12.4 ran
  `--closure --json --cache-dir audits/gnome-keyring-2026-11-27-vulnix-cache` on
  the exact output in the no-daemon worker. It exited 1 before scanning because
  the private Nix store database could not validate the output. See
  [run record](gnome-keyring-2026-11-27-vulnix-no-daemon.json).
- The coordinator then ran
  `timeout 120 /nix/store/b2vgx6c015fx59vvb7f7msffcx49v0p0-vulnix-1.12.4/bin/vulnix --closure --json /nix/store/jfgn992hs3kp1bpfxv0hys4l3zff2i0a-gnome-keyring-50.0`
  through the trusted generic `sandbox` with its default Nix-daemon access. The
  launcher accepted the daemon trust check, but Vulnix exited 1 on an NVD HTTPS
  read timeout before producing vulnerability results. See the
  [run record](gnome-keyring-2026-11-27-vulnix-daemon.json), 2026-11-27
  05:49:57–05:50:08 UTC. No database freshness or advisory coverage was
  established.

The earlier review covers source, packaging, credential and D-Bus access,
persistence, network references, and least privilege for this same identity.
This continuation found no confirmed high or critical issue. Noncritical
observations were skipped in aggregate. The scanner gap remains, so the audit is
not completed. Optional Kimi review was skipped because existing quota/status
information was unavailable without a model-call probe.

Next step: obtain a reachable vulnerability database and scanner that maps the
exact Nix output or verified closure to supported advisory identities; triage
any matches against the enabled `secrets` path. Retain the dedicated checkout
and evidence until coverage is complete.
