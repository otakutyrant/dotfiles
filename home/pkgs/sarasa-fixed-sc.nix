{
  lib,
  stdenvNoCC,
  fetchurl,
  p7zip,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "sarasa-fixed-sc";
  version = "1.0.44";

  src = fetchurl {
    url = "https://github.com/be5invis/Sarasa-Gothic/releases/download/v${finalAttrs.version}/SarasaFixedSC-TTF-${finalAttrs.version}.7z";
    hash = "sha256-SiHaD4dh8IleKEqzrZpikRaJLgnHGRQBCMnUt4le4nc=";
  };

  nativeBuildInputs = [ p7zip ];

  dontUnpack = true;

  # This packages upstream's dedicated archive directly; it is not a nixpkgs workaround.
  # no-bash-allow: Nix stdenv runs this build or wrapper phase through its shell interface.
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/fonts/truetype"
    7z x "$src" -o"$out/share/fonts/truetype" -y
    runHook postInstall
  '';

  meta = {
    description = "Sarasa Fixed SC font family";
    homepage = "https://github.com/be5invis/Sarasa-Gothic";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
})
