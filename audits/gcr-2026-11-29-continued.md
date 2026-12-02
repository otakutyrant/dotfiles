# GCR 3.41.2 audit continuation

- Entity: `package/gcr`, selected by `home/options/services/gnome-keyring.nix`
  for the session D-Bus password prompt.
- Identity: `nixos-26.05`; stable `nixpkgs`
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`; GCR `3.41.2` fixed source archive
  SHA-256 `sha256-utEPPFU6DhhUZJq1nFskNNoiyhpUrmE48fU5YVZ+Grc=`; installed
  output `/nix/store/qxav6hssh1fgf8qclphnf0i7iglayk12-gcr-3.41.2`, NAR
  `sha256-+2h4DOug2A14XGoLVqZ6it9Kgn3A2icqoJPHqHa9TfU=`.
- Date: 2026-11-29 CST. Status: **completed for the selected session
  password-prompt scope and exact identity**. No confirmed high or critical
  issue was established. This does not claim safety of every GCR utility or
  runtime path.

The [original](gcr-2026-11-17.md) and
[prior continuation](gcr-2026-11-27-continued.md) reviewed source, packaging,
D-Bus caller binding, Meson install controls and the installed prompt
integration. Their dependency scan gap is now closed: Vulnix 1.12.4 successfully
matched the exact output's Nix runtime closure against a same-day NVD cache,
returning 12 package rows. The
[scanner evidence](gcr-2026-11-29-continued-scanner.txt) records tool, command,
cache, exit and coverage; [JSON](gcr-2026-11-29-continued-vulnix.json) is
preserved.

A bounded `codex-sandbox --no-nix-daemon exec` worker in dedicated
`~/tmp/dotfiles-audit-gcr-20261127` checked the high-scoring dependency leads
against the selected `gcr-prompter` D-Bus path. Its
[separate triage](gcr-2026-11-29-continued-worker.md) traced Brotli into the GTK
font library load chain and SQLite into GTK/TinySPARQL, but found no route from
caller-supplied prompt fields to compressed font bytes, a crafted SQLite
database/query, libsoup network operations, or malformed D-Bus introspection
XML. The glibc special API triggers were likewise not established in the
reviewed GCR source and direct symbols. Version and library presence alone do
not establish an exploitable prompt flaw. Noncritical observations were skipped
in aggregate.

The worker correctly labeled its focused triage alone partial because it lacked
the scanner invocation and prior source archive in its isolated view. The
coordinator has the successful command, exact source/output identities and
earlier source/packaging reports, so the combined evidence is sufficient to
finish this **bounded selected-flow audit**. No live prompt exploit, full
runtime `dlopen` trace or source-to-binary reproduction was performed; those are
limitations of the conclusion, not a clean bill for all GCR behavior. The
dedicated workspace was removed after evidence archiving.
