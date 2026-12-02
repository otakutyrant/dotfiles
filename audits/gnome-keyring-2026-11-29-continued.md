# GNOME Keyring 50.0 audit continuation

- Entity: `package/gnome-keyring`, selected by
  `home/options/services/gnome-keyring.nix` for an unwrapped daemon with only
  the `secrets` component.
- Identity: `nixos-26.05`; stable `nixpkgs`
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`; fixed GNOME 50.0 source hash
  `sha256-y9cgYsU8lwK8LEczmRrV8FHKaCiCswkFooKbzxqOzHw=`; output
  `/nix/store/jfgn992hs3kp1bpfxv0hys4l3zff2i0a-gnome-keyring-50.0`, NAR
  `sha256-raMzMLYGBOqbq74L28bCEyUW1iqR0ukVs7NI/K9ZYgI=`.
- Date: 2026-11-29 CST. Status: **completed for the exact selected `secrets`
  daemon scope**. No confirmed high or critical issue was established. Other
  package executables and the separate GCR prompt are outside this conclusion.

The [original](gnome-keyring-2026-11-17.md) and
[prior continuation](gnome-keyring-2026-11-27-continued.md) inspected source,
package recipe, D-Bus sender/session binding, secret-file permissions,
activation and credential exposure. Their missing Nix dependency scan is now
closed: Vulnix 1.12.4 ran successfully on the exact output closure with a
same-day cache, yielding 12 package rows. The
[scanner evidence](gnome-keyring-2026-11-29-continued-scanner.txt) records
command, exit and cache; [JSON](gnome-keyring-2026-11-29-continued-vulnix.json)
is retained.

A bounded `codex-sandbox --no-nix-daemon exec` worker in dedicated
`~/tmp/dotfiles-audit-gnome-keyring-20261127` fetched the exact GNOME source
archive as data, verified its fixed SHA-256, then reviewed the actual wrapped
daemon ELF and `secrets` source path. Its
[separate triage](gnome-keyring-2026-11-29-continued-worker.md) found no loaded
Brotli, libsoup or SQLite dependency in the inspected daemon chain, and no
source call consuming attacker-supplied compressed data, network frames or SQL.
GLib/GIO are loaded, but no caller XML path to the affected introspection parser
was identified. The glibc special formats and inputs likewise were not
established in the reviewed daemon source; indirect GIO uses remain a limit.
Noncritical observations were skipped in aggregate.

The worker labeled its focused triage partial because it did not itself have the
successful scanner invocation or all earlier source/packaging evidence. The
coordinator combined that evidence with its actual Vulnix run and the original
report, sufficient for this **bounded configured daemon audit**. No live D-Bus
exploit, full dynamic module trace, or source-to-binary reproduction was
performed. This result does not resolve the separate option audit's full GCR
plus GNOME Keyring integration scope. The dedicated workspace was removed after
archiving evidence.
