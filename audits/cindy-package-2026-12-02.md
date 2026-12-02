# Cindy 0.1.153 package audit — 2026-12-02

- **Status:** partial. No critical issue was confirmed in the inspected scope.
- **Identity:** NixOS 26.11; local recipe called with `nixpkgs-unstable`
  `78cc855faf4382e44b781c23bf9f456b924ef0e2`; Cindy global release 0.1.153,
  Debian SHA-256
  `7b9e867639b76ce353ca0a9a2067389e8919c089f6f1cb4ce8d99e1b1466422f`, recipe
  SHA-256 `fba57aedbc6a6f796692b61f9c21ee6883e1590af3c31ed7864401386b855d1f`.
  The subsequent unstable lock update to
  `e713fda5ec9fad59317d86214b1ee646a11896ea` selected the same Cindy store
  output, so this partial artifact review still applies.
- **Codex worker:** `codex-sandbox exec` from `~/tmp/audit-cindy-20261202`;
  reviewed Debian control metadata, payload, Electron archive, launcher,
  permissions, provenance, runtime capabilities, and dependencies as data. No
  application or installer code was executed.
- **Scanner:** Trivy 0.76.2 scanned the exact installed output and a 148-item
  npm component inventory extracted from its ASAR. See the
  [sanitized scanner record](cindy-package-2026-12-02-scanner.txt) for commands,
  database time, exit status, and coverage. No critical match was reported in
  that npm inventory. Non-critical observations were skipped in aggregate.
- **Limits:** The direct filesystem scan could not parse ASAR. The component
  scan did not cover Electron/Chromium, bundled native libraries, or the Nix
  runtime closure. Static inspection cannot prove application authorization
  boundaries or source-to-binary equivalence. The audit therefore does not
  establish full current-version coverage.
- **Next step:** obtain verifiable build provenance and review the released
  authorization paths and native/Electron dependencies in isolation. Retain the
  dedicated workspace while coverage is partial.

Kimi's independent review was skipped: existing status information does not
establish available quota, and a model call was not spent to probe it.
