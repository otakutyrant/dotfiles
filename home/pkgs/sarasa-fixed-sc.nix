{
  stdenvNoCC,
  python3,
  sarasa-gothic,
}:

# Nixpkgs' sarasa-gothic package ships TTC collections that bundle every
# family, language, and weight. Extract only the Simplified-Chinese Fixed
# regular face used by this profile so font pickers show one family and the
# installed closure stays small, while the font data still comes from nixpkgs.
let
  python = python3.withPackages (ps: [ ps.fonttools ]);
in
stdenvNoCC.mkDerivation {
  pname = "sarasa-fixed-sc";
  inherit (sarasa-gothic) version;

  nativeBuildInputs = [ python ];

  dontUnpack = true;

  # no-bash-allow: Nix stdenv runs this build or wrapper phase through its shell interface.
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/fonts/truetype"
    python ${./sarasa-fixed-sc-extract.py} \
      "${sarasa-gothic}/share/fonts/truetype/Sarasa-Regular.ttc" \
      "$out/share/fonts/truetype"
    runHook postInstall
  '';

  meta = sarasa-gothic.meta // {
    description = "Sarasa Fixed SC regular face extracted from nixpkgs sarasa-gothic";
  };
}
