# Cindy 0.1.121 audit continuation

- Entity: `package/cindy`, international edition selected by
  `home/modules/development.nix` and `home/pkgs/cindy.nix`.
- Identity: `nixos-26.05`; stable `nixpkgs`
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`; local recipe SHA-256
  `1ec7006d8952f786fa6990e417059caee484ddd5f5db3a13a85464c0fc1fdd5d`; pinned
  Debian source hash `sha256-t1ZmPD8w1s+KddTY6jgzaEJomlBLaC1ixt09a6AeBmM=`;
  installed output `/nix/store/8p40ssh2qz4vdyc6pj3y0fc10h297zby-cindy-0.1.121`,
  NAR `sha256-M1gwWdxBqty1JZgwXl0Zz1vQjHGLNVOC4DO/KzLzCsQ=`.
- Date: 2026-11-29 CST. Status: **partial**. No confirmed high or critical
  exploit was established in this continuation.

The [prior review](cindy-package-2026-11-27-continued.md) used a Trivy database
past its update date. This continuation ran OSV Scanner 2.3.3 against the same
installed-ASAR-derived 150-component SBOM through the trusted sandbox. It
returned 47 advisory records across six name/version pairs. The
[scanner evidence](cindy-package-2026-11-29-continued-scanner.txt) records the
corrected command, exit status and coverage;
[raw JSON](cindy-package-2026-11-29-continued-osv.json) is preserved.

The required bounded `codex-sandbox --no-nix-daemon exec` worker in dedicated
`~/tmp/dotfiles-audit-cindy-package-20261117` parsed the exact ASAR as data and
checked the higher-severity Sharp, Undici and brace-expansion leads. Its
[separate triage report](cindy-package-2026-11-29-continued-worker.md) found
that the local bridge's image codec can pass decoded image bytes to Sharp before
checking the format; the bundled libvips metadata reports libheif and librsvg
versions below the cited fixes. An attacker-controlled route into that bridge
and the exploit prerequisites were not established. It also found actual Undici
fetch paths, including mobile preview, but did not establish that the
advisory-specific malformed response or TLS preconditions produce a high-impact
outcome in this app. Brace-expansion versions are present under archive/glob
dependencies, with no untrusted glob-pattern route established. These are
concrete reachability questions, not confirmed high or critical findings.
Noncritical matches were skipped in aggregate.

The remaining work is bounded source-to-sink tracing for bridge image producers
and preview URLs, exact native decoder and runtime hardening validation, then
review of any still-uncovered high-severity dependency leads. The prior
Electron/webview IPC and privilege boundaries also remain unverified. No Cindy
app, installer, upstream script or native decoder was run on the host. Retain
the dedicated checkout and this evidence while coverage is partial.
