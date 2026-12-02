# GNOME Keyring configured-option audit — 2026-11-29 UTC

**Entity:** `home/options/services/gnome-keyring.nix`, SHA-256
`6a93fcaf6379464b0ab2d1e1ddb27fd747503950c906028c91f82c7e9e5ae5b5`.
**Identity:** `nixos-26.05`, stable nixpkgs revision
`5b31ff946309736077f0c4ee23bb85d0a0a1c181` and Home Manager revision
`6480d7d8533b88c78cc6dcda395ab89cd546e450` from `current-flake.lock`; selected
outputs GNOME Keyring 50.0
`/nix/store/123zwr000c55d2mjy0kdji3ravy8zl4d-gnome-keyring-50.0` and GCR 3.41.2
`/nix/store/aydkdvj3pg2jmzv411ykxcwq7hbcwdz4-gcr-3.41.2`.

**Conclusion: partial; the bounded configured-option audit cannot be marked
completed.** No confirmed high or critical issue or malicious control file was
found in the inspected option, activation files, ELFs, or supplied advisory
matches. The supplied nonempty `current-vulnix.json` has no preserved exact scan
command, Vulnix version, retrieval/database time, exit status, or proof of the
input closure. Prior Trivy scans recognized no dependencies
(`audits/gnome-keyring-2026-11-17-scanner.txt`,
`audits/gcr-2026-11-17-scanner.txt`), so they do not fill that gap. No code,
daemon, prompter, tests, build, or secrets were executed; this is static
evidence, not runtime validation. Noncritical findings were skipped in
aggregate.

## Configuration and path evidence

The option selects `pkgs.gnome-keyring.override { useWrappedDaemon = false; }`,
enables only `components = [ "secrets" ]`, and publishes two user D-Bus service
files via `xdg.dataFile`. The current `org.freedesktop.secrets` file executes
the unprivileged package path
`bin/gnome-keyring-daemon --start --foreground --components=secrets`; the
current `org.gnome.keyring.SystemPrompter` file executes GCR's
`libexec/gcr-prompter`. These match the prior reports' _behavior_ but point to
new store outputs (`audits/gnome-keyring-module-2026-11-14.md`,
`audits/gnome-keyring-2026-11-17.md`, `audits/gcr-2026-11-17.md`). The two
visible executables are Nix C wrappers that invoke hidden `*-wrapped` ELFs. The
hidden daemon directly needs GLib/GIO, GCR base/GCK, libgcrypt, libcap-ng, and
libc; the hidden prompter needs GCR UI/base, GLib/GIO, GTK 3, and libc
(`readelf -d`). Both hidden files are mode `r-xr-xr-x`; no setuid bit is shown.
The new dependency paths include GLib 2.88.3 and glibc 2.42-103, so the old
store-output identity cannot be reused unchanged.

The Home Manager activation entry runs after `linkGeneration` and before
`reloadSystemd`; it checks for a user bus socket under `XDG_RUNTIME_DIR` (or
`/run/user/<uid>`) and invokes `busctl` against that explicit Unix socket to
call `org.freedesktop.DBus.ReloadConfig`. It neither requests root privileges
nor reads keyring contents. The fallback path and `id -u` use are bounded to
locating the current user's bus. The option adds no network listener or broad
filesystem permission. Secret Service access is intentionally on the user's
session bus; live bus policy and per-client authorization were not tested.

## Advisory applicability

`current-vulnix.json` reports high or critical scores for Avahi, Brotli, GLib,
glibc, SQLite, and zlib. The Brotli 1.2.1 match for CVE-2026-111497 is
version-inapplicable on the advisory's own text: affected versions end at 1.2.0
and 1.2.1 is listed as fixed. The zlib 1.3.2 match for CVE-2026-27820 describes
the _Ruby zlib gem_ and `Zlib::GzipReader`, not this C library. The SQLite
matches require the CLI `.recover`, FTS5 crafted databases, or changeset APIs;
no such path is provided by the selected secrets daemon or prompter. The Avahi
match concerns Debian's network hook packaging, not this user service. These are
scanner leads, not demonstrated findings in this entity.

GLib CVE-2026-58016 describes malformed D-Bus introspection XML passed to
`g_dbus_node_info_new_for_xml()` and a denial of service. GLib is loaded by both
actual ELFs, but this review found no evidence that an untrusted D-Bus peer can
supply introspection XML to that parser in the selected daemon or prompter. The
glibc advisories require specific caller APIs and inputs (`%mc` with width over
1024, unusual `iconv` encodings, `wordexp` flags, `ungetwc` encoding, DNS
lookup/printing); both ELFs load libc, but the required call paths were not
established. These remain applicability limits, not confirmed high or critical
defects. No scanner score alone was treated as exploitability.

**Next step for completed coverage:** retain a nonempty scanner run against the
exact current resolved closure/artifacts with exact command, tool/version,
database or retrieval time, exit status, and input mapping; then finish
source/call-path review for any still-applicable high or critical match. This
worker changed only this conclusion file.
