# GCR 3.41.2 audit continuation

- Entity: `package/gcr`, selected by `home/options/services/gnome-keyring.nix`
  for the session D-Bus password prompt.
- Host release and package set: `nixos-26.05`, stable `nixpkgs` revision
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`.
- Trusted dotfiles checkout: `37360702005f8fad244f642d02464af81a354e4f`;
  dedicated workspace `~/tmp/dotfiles-audit-gcr-20261127`.
- Package identity retained from the [prior report](gcr-2026-11-17.md): version
  `3.41.2`, output `/nix/store/qxav6hssh1fgf8qclphnf0i7iglayk12-gcr-3.41.2`,
  measured NAR `sha256-+2h4DOug2A14XGoLVqZ6it9Kgn3A2icqoJPHqHa9TfU=`. The
  current declaration still selects `pkgs.gcr`; this continuation remeasured the
  same output hash.
- Continuation: 2026-11-26 UTC (2026-11-27 Asia/Shanghai). **Status: partial.**
  No new high or critical finding was established.

The first required `codex-sandbox exec` worker was interrupted before a new
scan. After the model window reset, a fresh trusted
`codex-sandbox --no-nix-daemon exec` worker completed a read-only review of the
pinned source, local package selection and D-Bus service configuration. It found
no confirmed high or critical issue in the inspected scope. It checked
caller-bound D-Bus prompt handling, the Meson post-install hook, and the
Cppcheck parser leads. Its statement that the launcher was unavailable referred
to an attempted _nested_ sandbox invocation inside the worker; the worker itself
was launched through the trusted wrapper. The coordinator used the trusted
generic `sandbox` launcher to evaluate the pinned GCR source and Cppcheck tool
paths, then realized both from the locked Nix package set. The fixed GCR source
archive at `/nix/store/2m60splx81qnv4a7lmffx4z90a24wpc4-gcr-3.41.2.tar.xz`
measured `sha256-utEPPFU6DhhUZJq1nFskNNoiyhpUrmE48fU5YVZ+Grc=`; the archive
contains 712 entries. It was inspected as archive data, not executed.

Cppcheck 2.18.3 scanned the pinned 3.41.2 source tree inside the trusted
sandbox. Its 120 diagnostics include 95 parse or unknown-macro errors, so the
source scan is materially limited. The remaining leads did not establish a high
or critical issue on review. The earlier Trivy scan of the installed output
recognized zero dependency or scannable files, so it provides no clean
vulnerability result. Dependency vulnerability review remains necessary. The
prior static review of the D-Bus prompt sender checks, session-bus activation,
and service integration remains in scope; runtime D-Bus behavior was not tested.
No source or configuration was changed; the dedicated workspace is retained.

Commands, tool paths and coverage limits are in
[scanner evidence](gcr-2026-11-27-continued-scanner.txt); the bounded
[worker outcome](gcr-2026-11-27-continued-worker.txt) is retained separately.
