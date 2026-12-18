{
  lib,
  rustPlatform,
  fetchCrate,
}:

# #WORKAROUND: Package OxiMedia's CLI locally while the pinned nixpkgs lacks it.
# Date: 2026-12-18
# Status: https://github.com/cool-japan/oximedia/releases/tag/v0.2.1 Both pins lack the package. Open and closed Nixpkgs searches found no candidate. Review recipe 91f15f452 on 417f3dae7 uses the optimized package. The CLI reports 0.2.1 and probes a generated WAV successfully. Review the package recipe and maintainer responsibility under https://github.com/NixOS/nixpkgs/blob/master/CONTRIBUTING.md#automationai-policy before submission.
# OxiMedia publishes a dedicated CLI crate whose executable is named
# `oximedia`; packaging that crate avoids building unrelated workspace tools.
rustPlatform.buildRustPackage {
  pname = "oximedia";
  version = "0.2.1";

  src = fetchCrate {
    pname = "oximedia-cli";
    version = "0.2.1";
    hash = "sha256-D+GGhPKwu3ih6EsWiCEPzO03Dxabo0LTD6SbLn6sPVk=";
  };

  cargoHash = "sha256-75J2ochVJdirDUcpmNUxV0oX9vaJUhyXCCP8Lm/gqZ4=";

  # Only compile the CLI binary. Upstream tests are not needed to install it.
  cargoBuildFlags = [
    "--bin"
    "oximedia"
  ];
  doCheck = false;

  meta = {
    description = "Pure Rust multimedia processing command-line tool";
    homepage = "https://github.com/cool-japan/oximedia";
    license = lib.licenses.asl20;
    mainProgram = "oximedia";
    platforms = lib.platforms.linux;
  };
}
