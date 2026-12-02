# GCR 3.41.2: high-score closure advisory triage

**Date:** 2026-11-28 UTC. **Scope:** `package/gcr` 3.41.2, specifically the
session D-Bus password prompt. **Result:** no high or critical vulnerability was
confirmed in that flow by this read-only static triage. The dependency
advisories remain leads; this does not complete the package audit.

## Identity and evidence boundary

- Dedicated trusted dotfiles checkout: commit
  `37360702005f8fad244f642d02464af81a354e4f`, with pre-existing untracked
  `gcr-source/`, `gcr-vulnix.json`, `gcr-vulnix.stderr.txt`,
  `.gcr-vulnix-cache/`, and `cppcheck.xml`. This report is the only new file.
  The two requested prior worker files were absent.
  [Earlier GCR worker report](audits/gcr-2026-11-17.md) is partial and records
  the installed output NAR hash
  `sha256-+2h4DOug2A14XGoLVqZ6it9Kgn3A2icqoJPHqHa9TfU=` and source archive
  SHA-256 `bad10f3c553a0e1854649ab59c5b2434da22ca1a54ae6138f1f53961567e1ab7`.
- Inspected installed output
  `/nix/store/qxav6hssh1fgf8qclphnf0i7iglayk12-gcr-3.41.2` and extracted
  `gcr-source/gcr-3.41.2` as data. The fixed `gcr-3.41.2.tar.xz` archive was not
  present under `~/tmp` for rehashing. No upstream `AGENTS.md` was present in
  the extracted source. No source, service, or upstream binary was executed.
- [Fresh vulnix JSON](gcr-vulnix.json), SHA-256
  `75c2f5ace310d1f653b89e7d3f711c24a35c26163dfa84175eb0340347bb0136`, was
  present with 12 Nix closure package rows; file modification time was
  `2026-11-28 21:27:47 UTC`. Its invocation, tool version, database time, and
  exit status were not retained in these inputs; [stderr](gcr-vulnix.stderr.txt)
  was empty. Thus this is nonempty advisory matching, but scanner
  reproducibility and advisory applicability remain unverified. The older
  [Trivy evidence](audits/gcr-2026-11-17-scanner.txt) had no scannable input.
- `nix path-info --recursive` could not validate the local Nix closure: this
  environment's Nix client selected a private chroot store and reported the
  installed output path invalid. Installed ELF files themselves were readable.
  No rebuild or source-to-output byte comparison was done.

## Prompt entry and loaded libraries

Both installed
`share/dbus-1/services/org.gnome.keyring.{System,Private}Prompter.service` files
activate the same session-bus `libexec/gcr-prompter`. That 0555 ELF is a
generated wrapper; its embedded command targets `libexec/.gcr-prompter-wrapped`,
also 0555, and sets `GIO_EXTRA_MODULES` to dconf plus a GdkPixbuf loader cache
and XDG data paths. The wrapped ELF directly needs `libgcr-ui-3`,
`libgcr-base-3`, GLib/GIO, GTK 3, and libc (`readelf -d`).
[Source](gcr-source/gcr-3.41.2/ui/gcr-prompter-tool.c) calls `gtk_init`, creates
`GcrSystemPrompter` with `GcrPromptDialog`, and owns both names on
`G_BUS_TYPE_SESSION` (lines 207–240).

The D-Bus `PerformPrompt` handler reads caller, callback object path, type,
`a{sv}` properties, and secret exchange; it looks up the active prompt by sender
plus callback path before applying properties or showing the password dialog
([source](gcr-source/gcr-3.41.2/gcr/gcr-system-prompter.c), lines 869–944).
Message and description become GTK label text; the password uses
`gcr_secure_entry_buffer_new`
([dialog](gcr-source/gcr-3.41.2/ui/gcr-prompt-dialog.c), lines 625–665). A
same-session caller can therefore supply displayed text and prompt properties;
the reviewed interface does not supply compressed font bytes, a database file,
arbitrary SQL, an HTTP/WebSocket stream, or D-Bus introspection XML.

## High-score leads and actual paths

| Lead in `gcr-vulnix.json`                                                                                                                                            | Installed load/call-path evidence                                                                                                                                                                                                                                                                                                                                                                                                                         | Triage in this password flow                                                                                                                                                                                                                                                                                     |
| -------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Brotli 1.2.0, CVE-2026-111497, score 9.8**: crafted compressed stream to decoder.                                                                                  | `libgtk-3.so.0` needs `libfontconfig.so.1`; fontconfig needs `libfreetype.so.6` and `libbrotlidec.so.1`; FreeType also needs `libbrotlidec.so.1` (`readelf -d` on installed DSOs). GTK text rendering can thus load the affected decoder library.                                                                                                                                                                                                         | **Reachable library, unconfirmed vulnerable input.** The D-Bus prompt fields are label text, not font file bytes. A crafted Brotli-compressed font would require control of a font asset or a font-loading path not established here. Loading the DSO alone does not show decoder invocation with attacker data. |
| **GLib 2.88.3, CVE-2026-58016, score 7.5**: malformed XML passed to `g_dbus_node_info_new_for_xml`.                                                                  | Wrapped prompter directly needs GIO. GCR registers a D-Bus object with `_gcr_dbus_prompter_interface_info()` ([source](gcr-source/gcr-3.41.2/gcr/gcr-system-prompter.c), lines 1014–1034); Meson generates this from the fixed [Prompter XML](gcr-source/gcr-3.41.2/gcr/org.gnome.keyring.Prompter.xml) at build time ([Meson](gcr-source/gcr-3.41.2/gcr/meson.build), lines 107–111). Source search found no direct `g_dbus_node_info_new_for_xml` call. | **No demonstrated XML input path.** `PerformPrompt` accepts typed D-Bus values, not XML. Generated/static interface registration is distinct from parsing attacker-supplied introspection XML. Indirect GTK/GIO module behavior was not traced at runtime.                                                       |
| **glibc 2.42-100**, notably **CVE-2026-5450, score 9.8** (`scanf` `%mc` with explicit width >1024), plus high-score `iconv`, `ungetwc`, `wordexp`, and DNS routines. | Wrapped prompter and GCR libraries need libc. Searches of GCR `gcr/` and `ui/` source and undefined dynamic symbols of the wrapped ELF and GCR UI/base DSOs found no direct vulnerable API call.                                                                                                                                                                                                                                                          | **No demonstrated call path.** A D-Bus string does not itself select a `scanf` format. Transitive library calls and runtime-loaded modules still need checking; libc presence is insufficient evidence of exploitability.                                                                                        |
| **libsoup 3.6.6, CVE-2026-102555–102560, scores 8.2–8.6**: data URI and WebSocket operations.                                                                        | libsoup is a closure row, but is absent from the wrapped prompter's, GCR UI/base, GTK, GIO, GdkPixbuf, and inspected librsvg direct `DT_NEEDED` lists. GCR source search found no `soup_` use; the prompt D-Bus interface contains no URI or WebSocket input.                                                                                                                                                                                             | **No demonstrated load or call path.** The checked prompt process does not open a WebSocket or decode a data URI. Dynamic modules and remaining transitive DSOs were not exhaustively mapped.                                                                                                                    |
| **SQLite 3.51.2**, high-score FTS5/session/SQL shell and crafted database leads (7.8).                                                                               | `libgtk-3.so.0` needs `libtinysparql-3.0.so.0`, which directly needs the installed `libsqlite3.so` (`readelf -d`). This gives a process load path. GCR source search found no `sqlite3_` call.                                                                                                                                                                                                                                                            | **Reachable library, unconfirmed vulnerable operation.** The listed cases require crafted databases, SQL, changesets, FTS tables, or the `sqlite3` shell `.recover` pipeline. None is an argument or file selected by `PerformPrompt`; no GTK/TinySPARQL database call was traced for this dialog.               |

These scores are scanner-provided CVSS leads, not findings of equivalent
severity in GCR. No malicious behavior or confirmed high/critical defect was
observed. Noncritical closure rows were skipped in aggregate under the audit
policy.

## Precise remaining gaps

1. Retain the exact vulnix command, version, exit status, database timestamp,
   and derivation provenance for the fresh JSON. Validate each advisory's
   affected build and fixes rather than relying on name/version matching alone.
2. Trace the full wrapped process's transitive `DT_NEEDED` graph and runtime
   `dlopen` modules, especially any route to libsoup; static checks above cover
   only named DSOs. Confirm installed output identity with a Nix client using
   the host store rather than the private chroot store observed here.
3. If a high/critical GCR-specific conclusion is needed, use a safely isolated,
   instrumented prompt session to observe actual font decoding, GTK/TinySPARQL
   database access, and GIO introspection parsing with controlled D-Bus inputs.
   No such runtime test was performed here.
4. Recheck the original archive hash and packaging recipe against the extracted
   source and installed output. The earlier report's source hash was inherited,
   not independently reproduced in this continuation.

No source change, service activation, or remediation was performed. This
targeted triage should be appended to the existing partial GCR audit rather than
treated as completed coverage.
