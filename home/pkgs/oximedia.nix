{
  lib,
  rustPlatform,
  fetchCrate,
}:

# #WORKAROUND: Package OxiMedia's CLI locally while the pinned nixpkgs lacks it.
# Date: 2026-12-18
# Status: https://github.com/NixOS/nixpkgs/blob/master/CONTRIBUTING.md#automationai-policy Await accountable human review of 91f15f452, a consenting maintainer and human-written submission prose. Patch applies to master 2aba0900f; 129 tests from nine released CLI integration files passed against the built 0.2.1 binary in an isolated Nix build. Review the remaining full crate test coverage before publication.
# KNOWLEDGE: The oximedia-cli crate builds the oximedia binary without
# unrelated workspace tools.
rustPlatform.buildRustPackage {
  pname = "oximedia";
  version = "0.2.1";

  src = fetchCrate {
    pname = "oximedia-cli";
    version = "0.2.1";
    hash = "sha256-D+GGhPKwu3ih6EsWiCEPzO03Dxabo0LTD6SbLn6sPVk=";
  };

  cargoHash = "sha256-75J2ochVJdirDUcpmNUxV0oX9vaJUhyXCCP8Lm/gqZ4=";

  cargoBuildFlags = [
    "--bin"
    "oximedia"
  ];
  # #EXCUSE: The local recipe skips upstream tests.
  # Date: 2026-12-18
  # Status: Check the released CLI crate's test dependencies and enable its runnable suite.
  doCheck = false;

  meta = {
    description = "Pure Rust multimedia processing command-line tool";
    homepage = "https://github.com/cool-japan/oximedia";
    license = lib.licenses.asl20;
    mainProgram = "oximedia";
    platforms = lib.platforms.linux;
  };
}
