{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  openssl,
  zstd,
  oniguruma,
}:

# Omasend's TSX bundle requires this exact Native Shell CLI revision. The
# similarly named nixpkgs.nsh is a different project.
rustPlatform.buildRustPackage {
  pname = "omasend-nsh";
  version = "0.7.0-unstable-2026-11-27";

  src = fetchFromGitHub {
    owner = "longbridge";
    repo = "nsh";
    rev = "7d701ea67e3d523094f681d453b73b5f7d87a5c8";
    hash = "sha256-nlUEgu85QYBAFADgXht/Bc+PvQ8tGPeGAZbkcSZRQ0w=";
  };

  cargoHash = "sha256-Hqnv0lAMvRz5g3+VBSypXhNmqivEZQAlQ/3l+7Pswm8=";
  cargoBuildFlags = [
    "-p"
    "nsh-cli"
  ];
  # #WORKAROUND: Build the bundling-only NSH CLI in debug mode to avoid expensive upstream release LTO.
  # Date: 2026-12-18
  # Status: Permanent. Upstream work was abandoned. Remove with the Omasend trial.
  # This CLI runs only while the Omasend derivation bundles TSX, so a debug
  # build avoids the upstream workspace's expensive release LTO.
  cargoBuildType = "debug";
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    openssl
    zstd
    oniguruma
  ];
  doCheck = false;

  meta = {
    description = "Pinned Native Shell CLI for building Omasend";
    homepage = "https://github.com/longbridge/nsh";
    license = lib.licenses.asl20;
    mainProgram = "nsh";
    platforms = lib.platforms.linux;
  };
}
