# GNOME Keyring Home Manager option: continuation

**Status:** Partial on 2026-11-29 CST. The previous vulnerability-database gap
is resolved by a nonempty scan of the exact selected GNOME Keyring and GCR
output closures. No new high or critical issue was confirmed in the configured
`secrets` service and prompt path. Several dependency advisories remain
conditional because vulnerable API reachability has not been established; these
require further review before completing this entity. Lower-severity
observations were skipped in aggregate.

The host release is `nixos-26.05`. Stable `nixpkgs` at
`cd4ea8d57de16f4810bc5f14207bac45fbf19f67` supplies GNOME Keyring `50.0` and GCR
`3.41.2`; Home Manager is locked at `7bfff44b465909f69a442701293bc0badcf476dc`.
The current `home/options/services/gnome-keyring.nix` SHA-256
`6a93fcaf6379464b0ab2d1e1ddb27fd747503950c906028c91f82c7e9e5ae5b5` matches the
[prior partial](gnome-keyring-option-2026-11-26-continued.md). Selected outputs
are `/nix/store/jfgn992hs3kp1bpfxv0hys4l3zff2i0a-gnome-keyring-50.0` NAR
`sha256-raMzMLYGBOqbq74L28bCEyUW1iqR0ukVs7NI/K9ZYgI=` and
`/nix/store/qxav6hssh1fgf8qclphnf0i7iglayk12-gcr-3.41.2` NAR
`sha256-+2h4DOug2A14XGoLVqZ6it9Kgn3A2icqoJPHqHa9TfU=`.

The required `codex-sandbox --no-nix-daemon exec` worker ran from retained
`~/tmp/dotfiles-audit-gnome-keyring-option-20261126`. It rechecked the option
identity, user-only Secret Service component, D-Bus activation files, Home
Manager service wiring, executable wrapper modes, and credential access
boundary. A second bounded pass examined the scanner's high-score leads using
the installed wrapper targets and prior package source reports. Its
[integration review](gnome-keyring-option-2026-11-29-continued-worker.md) and
[advisory triage](gnome-keyring-option-2026-11-29-continued-triage.md) contain
the static evidence. Neither pass ran the daemon, a build, a test, or an exploit
or read live secrets. Kimi was skipped because no independent quota evidence was
available.

[Vulnix 1.12.4 scan evidence](gnome-keyring-option-2026-11-29-continued-scanner.txt)
records the trusted `sandbox nu -c` command, cache retrieval time, exact output
paths and exit status. The scan recognized 12 affected dependency package
records and 47 CVE matches; its
[JSON](gnome-keyring-option-2026-11-29-continued-vulnix.json) is retained. A
9.8-scored zlib record concerns the Ruby gem rather than the scanned C library,
and a high Avahi record concerns a Debian-specific hook. Other high-score
records include versions present in the closure but need triggering input and
vulnerable API use; closure membership alone does not establish an issue in this
option. No confirmed high or critical result is attributed to them here.

Next: trace the selected daemon and prompter's loaded libraries and input paths
for the Brotli decoder, GLib XML introspection, glibc special APIs, libsoup
data-URI/WebSocket processing, and SQLite FTS/session interfaces; then check
whether any user or remote input can reach a vulnerable operation. The option
remains partial until those leads are resolved or bounded with stronger
evidence. Retain the dedicated checkout and scanner cache.
