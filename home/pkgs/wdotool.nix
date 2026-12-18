{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  libxkbcommon,
  wayland,
}:

# #WORKAROUND: Build the locked wdotool workspace directly because its flake cannot parse the workspace version.
# Date: 2026-12-18
# Status: https://github.com/cushycush/wdotool/pull/72 Open at 4cee204. Released 0.5.3 and current main flake still fail evaluation with attribute package missing; the PR flake returns wdotool 0.5.3 on the stable pin. Nixpkgs PR https://github.com/NixOS/nixpkgs/pull/559597 is open at 3f7b954 and passed 97 tests (8 ignored) plus private Sway key delivery. Both pins lack wdotool; retest when either packaging path ships.
# Packaging is tracked separately by https://github.com/NixOS/nixpkgs/pull/559597.
# wdotool is not in the pinned nixpkgs release. Its upstream flake at this
# revision has a workspace-version parsing bug, so package the same locked
# source directly with buildRustPackage.
rustPlatform.buildRustPackage {
  pname = "wdotool";
  version = "0.5.3";

  src = fetchFromGitHub {
    owner = "cushycush";
    repo = "wdotool";
    rev = "662d7079b669de164797f46fd437c0cf7854bf82";
    hash = "sha256-V0DOznaptdFrNxtTpJZtJIVikZTXa9zacNFWceGAu+o=";
  };

  cargoHash = "sha256-0sifatYl+aGX+on2mXlMJg7/zKjpORNV3pEv9ZcdZZI=";
  cargoBuildFlags = [
    "-p"
    "wdotool"
  ];
  doCheck = false;

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    libxkbcommon
    wayland
  ];

  meta = {
    description = "xdotool-compatible input automation for Wayland";
    homepage = "https://github.com/cushycush/wdotool";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "wdotool";
    platforms = lib.platforms.linux;
  };
}
