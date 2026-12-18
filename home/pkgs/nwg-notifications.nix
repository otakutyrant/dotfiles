{
  lib,
  rustPlatform,
  fetchCrate,
  pkg-config,
  wrapGAppsHook4,
  gtk4,
  gtk4-layer-shell,
}:

# Build the Rust notification daemon from a fixed crates.io release. GTK's
# wrapper supplies the GSettings and icon paths needed outside a full desktop.
rustPlatform.buildRustPackage {
  pname = "nwg-notifications";
  version = "0.7.0";

  src = fetchCrate {
    pname = "nwg-notifications";
    version = "0.7.0";
    hash = "sha256-Hgr6lrtpvyO1JEY+WW5K1kdkkU65KFWU13TjNoiE5jY=";
  };

  cargoHash = "sha256-wOkPp3KY/8lRPK7Q3O07EBsGzS4YP7Mks+0pc2iMn8Q=";

  # #WORKAROUND: Patch nwg-notifications for multiline summaries and readable action labels.
  # Date: 2026-12-18
  # Status: https://github.com/jasonherald/nwg-notifications/pull/98 Open at 5812981, approving review required; main still locks serde_json 1.0.151. Default-1 review 8dd6db7 plus #98 at 96ff475 passed full lint and 6 D-Bus integration tests. Private Adwaita/Sway rendering showed one wrapped line by default and three readable lines with the option, with the latter screenshot identical to the local patch. Rebase and retest after #98 merges.
  # Track label contrast separately from the summary-line change.
  # Upstream limits titles to one line and GTK themes can wash out action
  # labels. Fix both in the package so no per-user theme file is needed.
  patches = [ ./nwg-notifications-popup.patch ];

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook4
  ];
  buildInputs = [
    gtk4
    gtk4-layer-shell
  ];

  meta = {
    description = "Rust notification daemon and history panel for Sway";
    homepage = "https://github.com/jasonherald/nwg-notifications";
    license = lib.licenses.mit;
    mainProgram = "nwg-notifications";
    platforms = lib.platforms.linux;
  };
}
