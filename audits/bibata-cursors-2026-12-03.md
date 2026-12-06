# Bibata Cursors 2.0.7 security audit

**Partial. No critical issue identified in the reviewed controls and selected
cursor assets.**

NixOS 26.11 and stable nixpkgs 8ffbc60b79e394393670d18a3c9a6b3d72aac6eb. Offline
Home Manager evaluation resolved the current output in the ledger. The
derivation is 0n3dp9wqy4ibb1h2h7k0qdhkfbh4wmxq-bibata-cursors-2.0.7.drv. The
upstream
[v2.0.7 source](https://github.com/ful1e5/Bibata_Cursor/releases/tag/v2.0.7)
matched the pinned recursive SHA-256
9082a2770d6f762b69bb13b5815b997943dd581ce48a4b0efead91ffe0d47447. The separate
bitmaps input pins sha256-4VjyNWry0NPnt5+s0od/p18gry2O0ZrknYZh+PAPM8Q= but its
source store path was absent.

Home Manager selects Bibata-Modern-Ice at size 24. XCURSOR_PATH and the GUI
wrapper point at the package's immutable theme directory. Independent review
confirmed the package runs Clickgen 2.2.5 with two local TOML control files to
generate twelve X11 themes. These files describe local images, sizes, delays and
aliases. The install phase copies the themes into share/icons. The repository's
build.sh and asset-generating JavaScript are outside that recipe.

The [static asset check](reports/p3-static-assets-2026-12-03.py) ran with the
trusted generic sandbox, using Python 3.14 and the selected output as its sole
input. It checked the bounds of 672 Xcursor files, resolved 1,068 aliases inside
the output, and found 24 theme indexes and no executable output. This check
validates basic binary layout and file references.

Offline Trivy 0.76.2 ran from the retained workspace
/home/otakutyrant/tmp/p3-bibata-cursors-20261203 at 2026-12-03 15:23:43 UTC,
exit 0. Its yarn.lock inventory had 178 entries and zero secret hits. Yarn
tooling is present upstream but does not run in the selected Nix build. The scan
queried no vulnerability database.

    /home/otakutyrant/.local/bin/sandbox --no-nix-daemon /nix/store/8j3xrr3fmdlsngmpq54gnvcw91p21pla-trivy-0.76.2/bin/trivy fs --scanners secret --offline-scan --skip-version-check --disable-telemetry --quiet --format json exact-source

Bitmap-to-output reproducibility, Clickgen/transitive dependency advisory
coverage, and loader behavior remain unverified. Dedicated model-worker coverage
with local inputs is limited by the approval decision recorded in the adw-gtk3
report. No Kimi quota probe was run.
