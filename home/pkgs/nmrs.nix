{
  lib,
  fetchFromGitHub,
  rustPlatform,
  stdenv,
  glib-networking,
  pkg-config,
  wrapGAppsHook4,
  libxkbcommon,
  wayland,
  glib,
  gobject-introspection,
  gtk4,
  libadwaita,
}:

# #WORKAROUND: Package nmrs-gui locally while the pinned nixpkgs lacks it.
# Date: 2026-12-18
# Status: https://github.com/NixOS/nixpkgs/pull/601343 Open at 2.3.0, head 8809c509. Both pins lack nmrs-gui. The stable-pin recipe passed 40 tests; private Sway demo registered a StatusNotifierItem, toggled a mock Wi-Fi profile off and on through DBusMenu, and opened its window from the tray. Wait for packaging to ship, then verify actual connections.
# nmrs-gui is not packaged in the pinned nixpkgs release. Build the upstream
# GTK4 application from a fixed revision so it remains reproducible locally.
rustPlatform.buildRustPackage {
  pname = "nmrs-gui";
  version = "1.5.1";

  src = fetchFromGitHub {
    owner = "networkmanager-rs";
    repo = "nmrs-gui";
    rev = "9ff7f8f3759e876b4488102c192a31886581020f";
    hash = "sha256-sA4D98pVdwu7vjxj4UOWBrT1GzMVxJc4ckoojmpIdaw=";
  };

  cargoHash = "sha256-/i9+33zs6wJWMZfjYhRg/SzYD0n7XuuD0FbbnOMyfQg=";

  nativeBuildInputs = [ pkg-config ] ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook4 ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    glib-networking
    libxkbcommon
    wayland
    glib
    gobject-introspection
    gtk4
    libadwaita
  ];

  doCheck = false;
  doInstallCheck = true;

  # no-bash-allow: Nix stdenv runs this build or wrapper phase through its shell interface.
  postInstall = ''
    install -D nmrs.desktop -t $out/share/applications
  '';

  meta = {
    description = "GTK4 GUI for managing NetworkManager connections";
    homepage = "https://github.com/networkmanager-rs/nmrs-gui";
    license = lib.licenses.mit;
    mainProgram = "nmrs-gui";
    platforms = lib.platforms.linux;
  };
}
