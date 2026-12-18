{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  glib,
  pango,
}:

# #WORKAROUND: Package WaySip locally while the pinned nixpkgs lacks it.
# Date: 2026-12-18
# Status: https://github.com/NixOS/nixpkgs/pull/512624 Author closed without merge. Exact draft rebased as 918e54b0a on 417f3dae7. Rebuilt on the stable pin. Private Sway output selection returned 800x600 and drag returned the expected 200x200 region. Review code and maintainer willingness under https://github.com/NixOS/nixpkgs/blob/master/CONTRIBUTING.md#automationai-policy before submission.
# Package the Rust Wayland selector because it is not yet available in the
# pinned nixpkgs release. Its combined mode replaces Slurp for screenshots.
rustPlatform.buildRustPackage rec {
  pname = "waysip";
  version = "0.7.0";

  src = fetchFromGitHub {
    owner = "waycrate";
    repo = "waysip";
    rev = "b234585439de04d762ad93018088629f91bdb665";
    hash = "sha256-kd3jovJXmRlz70LPlskS7nVo8TO+5UAVfTPEoPKXzYc=";
  };

  cargoLock.lockFile = "${src}/Cargo.lock";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    glib
    pango
  ];

  meta = {
    description = "Wayland-native area and output selector";
    homepage = "https://github.com/waycrate/waysip";
    license = lib.licenses.mit;
    mainProgram = "waysip";
    platforms = lib.platforms.linux;
  };
}
