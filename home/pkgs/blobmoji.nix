{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "blobmoji";
  version = "unstable-2025-09-29";

  # #WORKAROUND: Package Blobmoji locally while the pinned nixpkgs lacks the selected glyphs.
  # Date: 2026-12-18
  # Status: https://github.com/NixOS/nixpkgs/blob/master/CONTRIBUTING.md#automationai-policy Await accountable human review of b7fa6be77 (17r1, exact local font bytes) or 36463e799 (18r2, nine additional cmap code points and different bytes), including the existing package's family-name change and human-written submission prose. Both patches apply to master 2aba0900f.
  # The existing 15.0 package exposes Blobmoji and lacks 14 local cmap code points.
  # The archive tracking issue https://github.com/NixOS/nixpkgs/issues/579923 remains open.
  # Pin the selected commit to preserve its Noto Color Emoji family and glyphs.
  src = fetchFromGitHub {
    owner = "DavidBerdik";
    repo = "blobmoji-magisk";
    rev = "2c0082184ed2af9558ed2f5b83d84732441359fa";
    hash = "sha256-nBAZjXC5P1E/txgXdYcI5SGKoqJZTXEoVa5peNq3GCU=";
  };

  # no-bash-allow: Nix stdenv runs this build or wrapper phase through its shell interface.
  installPhase = ''
    runHook preInstall
    install -Dm444 system/fonts/Blobmoji.ttf "$out/share/fonts/truetype/Blobmoji.ttf"
    runHook postInstall
  '';

  meta = {
    description = "Noto Color Emoji with extended Blob emoji support";
    homepage = "https://github.com/DavidBerdik/blobmoji-magisk";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
}
