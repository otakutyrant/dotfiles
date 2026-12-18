{
  lib,
  python3Packages,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "zhongdou-sans";
  version = "3.001";

  src = fetchFromGitHub {
    owner = "otakutyrant";
    repo = "Zhongdou-Sans";
    rev = "v${finalAttrs.version}";
    hash = "sha256-0wk9OLPhlQbtFKPIWU3Pp/ursAyxvI7r5AzABG57LQs=";
  };

  nativeBuildInputs = [ python3Packages.fonttools ];

  # no-bash-allow: Nix stdenv runs this build or wrapper phase through its shell interface.
  installPhase = ''
    runHook preInstall
    python tools/build_font.py fonts/variable/ZhudouSansVF.ttf ZhongdouSansVF.ttf
    install -Dm444 ZhongdouSansVF.ttf "$out/share/fonts/truetype/ZhongdouSansVF.ttf"
    install -Dm444 LICENSE "$out/share/licenses/${finalAttrs.pname}/LICENSE"
    runHook postInstall
  '';

  meta = {
    description = "CJK punctuation font with centered Simplified Chinese punctuation";
    homepage = "https://github.com/otakutyrant/Zhongdou-Sans";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
})
