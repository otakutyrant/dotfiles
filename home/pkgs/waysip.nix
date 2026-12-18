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
# Status: https://github.com/NixOS/nixpkgs/blob/master/CONTRIBUTING.md#automationai-policy Await accountable human review of 918e54b0a, confirmation of id3v1669's willingness to maintain the package or another consenting maintainer, and human-written submission prose. Patch applies to master 2aba0900f; stable-pin build and private Sway output/drag tests passed.
# https://github.com/NixOS/nixpkgs/pull/512624 remains closed without merge. The previous author listed themselves as maintainer.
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
