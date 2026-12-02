# GNOME Keyring option: Vulnix closure triage

- **Date / scope:** 2026-11-28 UTC; same
  `home/options/services/gnome-keyring.nix` identity and `nixos-26.05` checkout
  recorded in
  [the continued review](gnome-keyring-option-2026-11-29-continued-worker.md).
  Vulnix 1.12.4 ran through the trusted generic sandbox against the exact GNOME
  Keyring 50.0 and GCR 3.41.2 output closures.
  [Sanitized JSON](gnome-keyring-option-2026-11-29-continued-vulnix.json) has 12
  package rows; stderr was empty. The
  [scanner evidence](gnome-keyring-option-2026-11-29-continued-scanner.txt)
  records the exact command, exit status, and vulnerability database retrieval
  time.
- **Enabled path:** `useWrappedDaemon = false`, `components = [ "secrets" ]`;
  the user D-Bus service starts
  `gnome-keyring-daemon --start --foreground --components=secrets`, and the user
  SystemPrompter service activates GCR's `gcr-prompter`. Neither inspected
  executable is setuid. The executable entrypoints are Nix-generated wrappers;
  static `readelf -d` of their `.gnome-keyring-daemon-wrapped` and
  `.gcr-prompter-wrapped` targets shows direct GLib/GIO and glibc linkage. This
  scan maps closure package names and versions, not exploitation or invocation
  of vulnerable functions.

## Confirmed high or critical findings

**None established for this option.** In particular, there is no evidence that
the selected Secret Service daemon or GCR prompt path accepts
attacker-controlled Brotli streams, WebSocket or data-URI payloads, arbitrary
SQL or databases, malformed introspection XML, or the glibc function inputs
described below. This is a reachability limit, not a claim that affected
libraries are patched.

## CVSS 3 score ≥ 7 triage

- **Wrong product or distribution:** `CVE-2026-27820` (9.8) concerns the Ruby
  `zlib` gem's `Zlib::GzipReader` and versions 3.x, while the scanned row is the
  C zlib library 1.3.2. `CVE-2021-26720` (7.8) concerns Debian's root-run
  `avahi-daemon-check-dns.sh` network hook, explicitly not upstream Avahi; the
  Nix `avahi-0.8` closure row is not that Debian package. Neither establishes a
  finding here.
- **Brotli 1.2.0:** `CVE-2026-111497` (9.8) describes a real decoder defect in
  the version named by Vulnix;
  [upstream's 1.2.1 release](https://github.com/google/brotli/releases/tag/v1.2.1)
  identifies the fix. A crafted compressed stream would have to reach the Brotli
  decoder in a process on this selected service or prompt path. The inspected
  option, activation files, and entrypoint linkage do not establish such a path.
  **Conditional unresolved lead**, including the possibility of indirect font or
  image loading by the prompt UI; not a confirmed option-level critical finding.
- **GLib 2.88.3:** `CVE-2026-58016` (7.5) needs malformed introspection XML
  passed to `g_dbus_node_info_new_for_xml()`. GLib/GIO are directly linked, but
  the two inspected entrypoint symbol tables did not reference that function
  directly. Generated D-Bus skeleton export is present. A caller in a linked
  library or a dynamic code path has not been ruled out. **Conditional
  unresolved lead.**
- **glibc 2.42-100:** Six ≥7 entries (`CVE-2025-15281`, `CVE-2026-4046`,
  `CVE-2026-4437`, `CVE-2026-5435`, `CVE-2026-5450`, `CVE-2026-5928`) require,
  respectively, particular `wordexp`, IBM1390/1399 `iconv`, reverse DNS,
  deprecated DNS-printing, `%mc` `scanf`, or `ungetwc` encodings and inputs. The
  option's local D-Bus credential and prompt path does not itself supply these
  prerequisites. glibc is truly linked, so these remain **conditional unresolved
  leads**, not package mismatches.
- **libsoup 3.6.6:** Six 8.2–8.6 matches (`CVE-2026-102555` through
  `CVE-2026-102560`) require crafted data URIs or WebSocket frames and, for
  some, large allocations or an application Pong handler. The selected service
  files expose local D-Bus services, not HTTP or WebSocket endpoints; no libsoup
  call path was established for the daemon or prompter. **Conditional unresolved
  leads** if a linked UI library can process untrusted URI or network input.
- **SQLite 3.51.2:** Five 7.8 matches (`CVE-2026-11824`, `CVE-2026-119373`,
  `CVE-2026-119374`, `CVE-2026-119379`, `CVE-2026-119586`) require FTS5 or
  session-extension operations on malicious SQL/database input; the last is
  specifically a CLI `.recover` pipeline, not the library.
  [SQLite's own CVE notes](https://www.sqlite.org/cves.html) distinguish those
  prerequisites. No selected Secret Service or prompter SQL/database or CLI path
  was established. **Conditional unresolved leads** for the library cases; the
  CLI case does not match this service invocation.

The remaining scanner matches are below 7 and were skipped in aggregate under
the audit policy. No upstream executable, service, build, test, or secret was
accessed for this triage. Read-only checks used Nushell to inspect the JSON,
option, prior reports, and installed file names, and `readelf` to inspect ELF
metadata; the raw scanner output was not modified.

## Completion decision

**Keep the option audit partial.** The nonempty closure scan addresses the prior
missing-input problem, and this triage found no confirmed high or critical issue
in the selected path. Scanner command, exit status, database/retrieval time, and
closure inputs are now in durable evidence. Completion still needs stronger
reachability evidence for the conditional Brotli, GLib, glibc, libsoup, and
SQLite leads. No dotfiles source file was changed here.
