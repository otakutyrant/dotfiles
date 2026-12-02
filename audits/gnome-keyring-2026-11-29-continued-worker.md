# High-score closure advisory triage: package/gnome-keyring 50.0

2026-11-28 UTC. **Result: no confirmed high or critical daemon issue in this
bounded static review. Coverage remains partial.** The 12 rows in
`keyring-vulnix.json` describe packages in a proposed Nix closure, not 12
demonstrated daemon vulnerabilities. This review only follows the selected Home
Manager `secrets` daemon. GCR's separate prompt process and other closure
consumers are outside scope.

## Identity and method

- Installed output:
  `/nix/store/jfgn992hs3kp1bpfxv0hys4l3zff2i0a-gnome-keyring-50.0`; prior NAR
  SHA-256: `sha256-raMzMLYGBOqbq74L28bCEyUW1iqR0ukVs7NI/K9ZYgI=`. The 2026-11-17
  report records the GNOME 50.0 source hash
  `sha256-y9cgYsU8lwK8LEczmRrV8FHKaCiCswkFooKbzxqOzHw=`. I downloaded the 50.0
  tarball from
  `https://download.gnome.org/sources/gnome-keyring/50/gnome-keyring-50.0.tar.xz`
  as data and verified its SHA-256 hex
  `cbd72062c53c9702bc2c4733991ad5f051ca682882b30905a2829bcf1a8ecc7c`, matching
  the source derivation and prior report.
- `home/options/services/gnome-keyring.nix` sets `useWrappedDaemon = false` (no
  privileged NixOS capability wrapper) and `components = [ "secrets" ]`. The
  executable path is still a Nix `makeCWrapper` ELF: `bin/gnome-keyring-daemon`
  calls `bin/.gnome-keyring-daemon-wrapped`. All ELF conclusions below concern
  that hidden target, not just the small entrypoint wrapper.
- Evidence was obtained with `readelf -d`, `readelf -Ws`, `strings`, and `rg` on
  the installed ELF files and verified source tarball. No daemon, upstream
  test/build, or upstream tool was executed. Prior context:
  `audit-worker-report.md`, `audits/gnome-keyring-2026-11-17.md`, and
  `keyring-vulnix.json`.

## Reachability of the named advisories

| Advisory family                                                                         | Static evidence and trigger check                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 | Assessment for the selected daemon                                                                                                                                         |
| --------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Brotli `CVE-2026-111497` (9.8)                                                          | The vulnerable operation is decoding an attacker-supplied Brotli stream. The daemon target has no `libbrotli*` `DT_NEEDED` entry or Brotli undefined symbol. The inspected direct dependencies (`libgio`, `libglib`, `libgobject`, `libgcrypt`, `libcap-ng`, `libgck`, `libgcr-base`, libc) and their inspected transitive dependencies do not introduce Brotli. `rg` found no Brotli call in the daemon, PKCS#11, or egg source.                                                                                                                                                                                 | Closure presence does not establish that this process decodes Brotli data. No caller-controlled Brotli stream path was found.                                              |
| GLib `CVE-2026-58016` (7.5)                                                             | The trigger is malformed _introspection XML_ passed to `g_dbus_node_info_new_for_xml()`, especially nested `node` elements. The daemon target has no undefined reference to this function; source search found no call in daemon, PKCS#11, or egg. Source XML files under `daemon/dbus` are packaged definitions, not incoming XML. The daemon does make GDBus calls and receives D-Bus messages, but an ordinary D-Bus message is not itself input to this XML parser.                                                                                                                                           | GLib is loaded, but no path from a caller-supplied XML document to the vulnerable parser was identified. Internal GLib/GCR paths were not exhaustively proven unreachable. |
| glibc special APIs, including `CVE-2026-5450` (9.8)                                     | The 9.8 trigger requires `scanf` `%mc` with an explicit width above 1024. Other high-score rows require `wordexp` with `WRDE_REUSE` plus `WRDE_APPEND`, `iconv` with IBM1390/IBM1399, reverse DNS `gethostbyaddr*`, or the deprecated DNS debug printers; `ungetwc` has a distinct unusual-encoding trigger. The daemon target has no undefined references to those APIs, and source search found none. `libgio` does import `__isoc23_sscanf` and `g_iconv`; its ELF strings showed no `%mc` or explicit-width `%mc` format. Neither import alone establishes the advisory trigger or a caller-controlled route. | No affected special-API invocation was confirmed in the daemon. The exact `libgio` `sscanf` call formats and any dynamic module behavior were not fully traced.            |
| libsoup `CVE-2026-102555`–`102560` (8.2–8.6)                                            | The listed issues need a crafted data URI or WebSocket traffic, including large frames/messages. The target and inspected ELF dependency chain have no `libsoup` `DT_NEEDED` entry or `soup_*` undefined symbol. Source search found no `soup_*` call. The selected Secret Service daemon has no established libsoup HTTP/WebSocket client or listener path.                                                                                                                                                                                                                                                      | No caller-controlled data URI or WebSocket path into this daemon was found. GCR prompt and unrelated closure consumers are excluded.                                       |
| SQLite high-score rows (`CVE-2026-11824`, `119373`, `119374`, `119379`, `119586`, etc.) | These require attacker-controlled SQL/database/changeset input, particular extensions, or the `sqlite3` CLI `.recover` pipeline. The target and inspected dependency chain have no `libsqlite3` `DT_NEEDED` entry or `sqlite3_*` undefined symbol; source search found no SQLite call. The Secret Service store reads keyring files through its own PKCS#11 secret-store code, rather than a SQLite database.                                                                                                                                                                                                     | No SQLite trigger path was identified for this process. The CLI-specific `.recover` advisory is not a daemon path.                                                         |

The inspected `DT_NEEDED` chain included GCR/GCK, GIO, p11-kit, libmount,
libselinux, libgcrypt, and their immediate dependencies. This is stronger than
treating every Nix closure member as loaded, but `DT_NEEDED` does not enumerate
all `dlopen` and GIO module loading. The wrapper sets `GIO_EXTRA_MODULES` to a
dconf module path; inspection of that module's `DT_NEEDED` entries showed
GLib/GIO/GObject/libc, not Brotli, libsoup, or SQLite. A source
`dlopen(argv[1])` occurrence is in
`pkcs11/rpc-layer/gkm-rpc-daemon-standalone.c`, a separate standalone executable
source, not the selected daemon call path.

## Precise gaps

1. This was static analysis. It did not observe the process's actual mapped
   objects, GIO module discovery, PKCS#11 provider loading, or D-Bus call graph
   at runtime. Thus it does not prove that no dynamically loaded module can use
   an affected library.
2. The named advisories were triaged against the selected daemon and their
   specific trigger conditions. This does not establish complete coverage of all
   closure advisories or of the package's other executables and GCR prompt.
3. The previous scanner report was partial. The fresh Vulnix JSON supplies
   advisory leads, but package matching and closure membership alone cannot
   establish exploitability; no controlled runtime reproducer was run. The
   `libgio` `sscanf` and conversion call sites deserve further source-level
   inspection if full glibc closure coverage is required.

No high or critical issue was confirmed here. This result does not supersede the
prior partial audit status. Noncritical advisory rows were skipped in aggregate.
