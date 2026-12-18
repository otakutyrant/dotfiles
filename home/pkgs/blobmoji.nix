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
  # Status: https://github.com/NixOS/nixpkgs/issues/579923 The 17r1 draft rebased as b7fa6be77 on 417f3dae7 produces the exact local font bytes and Noto Color Emoji family (1499 code points). Pinned 15.0 exposes Blobmoji and misses 14 local code points. The built 18r2 alternative 36463e799 has the same family and all 1499 code points plus 9. Human review must choose whether to preserve exact bytes or use the new release and address the family change for existing consumers.
  # Blobmoji is not packaged by this nixpkgs revision. Pin the upstream commit
  # so a rebuild cannot silently change the emoji glyphs it installs.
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
