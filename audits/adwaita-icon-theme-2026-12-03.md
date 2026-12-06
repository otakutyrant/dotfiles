# Adwaita icon theme 51.0 security audit

**Partial. No critical issue identified in the reviewed source controls or
installed assets.**

The current NixOS 26.11 configuration selects this package for ReGreet's icons
and cursors. Offline evaluation resolved it to the output in the ledger, from
stable nixpkgs revision 8ffbc60b79e394393670d18a3c9a6b3d72aac6eb and derivation
dn0w26id43hijh04vws5i0kgflgw00sn-adwaita-icon-theme-51.0.drv. The inventory
previously pointed to version 50.0. The
[GNOME release archive](https://download.gnome.org/sources/adwaita-icon-theme/51/adwaita-icon-theme-51.0.tar.xz)
matched the derivation's SHA-256
ba561cf3c96305a47179fa5605856ad695c9238ea07f7093aebd9ba80c4e323b. The archive
was inspected without a rebuild.

The Meson install rules, Nix recipe, and cursor enumeration script were reviewed
with an independent Codex pass. The helper lists local Windows cursor filenames
so Meson can exclude them on Linux. The install hook generates an icon cache
using GTK's helper. The recipe sets explicit icon inheritance. The output had
810 regular files and 30 links. Static inspection parsed all 716 SVGs with
Python 3.14 ElementTree and checked every Xcursor output's table offsets, image
dimensions and stored pixel payload bounds (35 cursor files). The single link
leaving the output resolves to the immutable hicolor 0.18 store directory. No
active SVG elements, event attributes, or external-resource references were
identified in that check.

Offline Trivy 0.76.2 exited 0 at 2026-12-03 15:21:34 UTC with no result sets.
Executed from the dedicated workspace:

    /home/otakutyrant/.local/bin/sandbox --no-nix-daemon /nix/store/8j3xrr3fmdlsngmpq54gnvcw91p21pla-trivy-0.76.2/bin/trivy fs --scanners secret --offline-scan --skip-version-check --disable-telemetry --quiet --format json exact-source

This covers embedded secrets in the extracted release source. Full PNG/cache
parser behavior and dependency advisory applicability for GTK 3.24.52,
gdk-pixbuf 2.44.8 and librsvg 2.63.4 remain unverified. The dedicated
model-worker audit with local inputs is unavailable under the approval decision
recorded in the adw-gtk3 report. No Kimi quota probe was run. Retained workspace
is /home/otakutyrant/tmp/p3-adwaita-icon-theme-20261203.
