# GNOME Keyring Home Manager option — continuation

- Entity: `module/home/options/services/gnome-keyring.nix` (P0).
- Host release and package set: `nixos-26.05`; stable `nixpkgs` locked at
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`.
- Reviewed checkout: trusted user-owned dotfiles commit
  `83c4a8ca04e157dce758c35f995feccfe4fba065`, in
  `~/tmp/dotfiles-audit-gnome-keyring-option-20261126`.
- Module SHA-256:
  `6a93fcaf6379464b0ab2d1e1ddb27fd747503950c906028c91f82c7e9e5ae5b5`, unchanged
  from the [2026-11-14 review](gnome-keyring-module-2026-11-14.md).
- Selected GNOME Keyring: `50.0`, unwrapped daemon output
  `/nix/store/jfgn992hs3kp1bpfxv0hys4l3zff2i0a-gnome-keyring-50.0`, NAR hash
  `sha256-raMzMLYGBOqbq74L28bCEyUW1iqR0ukVs7NI/K9ZYgI=`. Selected GCR: `3.41.2`,
  output `/nix/store/qxav6hssh1fgf8qclphnf0i7iglayk12-gcr-3.41.2`, NAR hash
  `sha256-+2h4DOug2A14XGoLVqZ6it9Kgn3A2icqoJPHqHa9TfU=`.
- Outcome: **partial**. No new high or critical issue was established. This
  continuation does not close the binary/dependency vulnerability gap.

The required `codex-sandbox --no-nix-daemon exec` worker inspected the current
control files, prior module/package reports, exact module digest, installed
artifact hashes, and the package-provided D-Bus activation files as data. The
activation commands still point to the unwrapped user daemon and GCR prompter
reviewed previously. The worker was interrupted by a Codex usage-limit response
before producing a complete report or running a vulnerability scanner. Its
partial observations do not broaden the scope of the older static reports.

The prior [module report](gnome-keyring-module-2026-11-14.md) and separate
[GNOME Keyring](gnome-keyring-2026-11-17.md) and [GCR](gcr-2026-11-17.md)
package reports remain the static evidence. They found no critical issue in
their inspected paths, but their Trivy artifact scans recognized no
dependency/package input. This continuation attempted Grype 0.112.0 against the
exact GNOME Keyring output inside the trusted generic sandbox. Database
retrieval did not complete; the scan was stopped after about three minutes with
no result. The empty JSON output is not evidence of zero vulnerabilities. See
[scanner evidence](gnome-keyring-option-2026-11-26-continued-scanner.txt).

No daemon, D-Bus service, upstream binary, build, or exploit was run. No live
credentials were read. The installed GNOME Keyring and GCR outputs, their
resolved dependency closure, and current advisories still need a nonempty,
supported vulnerability scan and triage. Keep the dedicated checkout until
coverage is completed; do not mark the option completed from the static review
or the failed scanner attempt. Noncritical observations were skipped in
aggregate; none were individually developed in this continuation.
