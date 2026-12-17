{
  lib,
  fetchFromGitHub,
  fetchurl,
  rustPlatform,
  # no-bash-allow: Nix's runCommand interface supplies the pinned module archive unpack phase.
  runCommand,
  pkg-config,
  clang,
  gtk4,
  gst_all_1,
  openssl,
  libxcb,
  xdg-desktop-portal,
  wrapGAppsHook4,
  nshCli,
}:

let
  # NSH reads TSX exports from these locked crate archives during bundling.
  # no-bash-allow: Nix's runCommand builder unpacks fixed-output crate archives.
  nshModules = runCommand "omasend-nsh-modules" { } ''
    mkdir -p $out/nshms/nsh-icon/0.2.2
    tar -xzf ${
      fetchurl {
        url = "https://static.crates.io/crates/nsh-icon/nsh-icon-0.2.2.crate";
        sha256 = "638773b01e553407287797cc85f42a697ae9f86e5189746a784d18c5eaab37ac";
      }
    } -C $out/nshms/nsh-icon/0.2.2 --strip-components=1
    mkdir -p $out/nshms/nsh-icon-lucide/0.2.1
    tar -xzf ${
      fetchurl {
        url = "https://static.crates.io/crates/nsh-icon-lucide/nsh-icon-lucide-0.2.1.crate";
        sha256 = "aa2647c3cd43f805a5290ea165148044690fa0450bd956af96da9f26faecd8f5";
      }
    } -C $out/nshms/nsh-icon-lucide/0.2.1 --strip-components=1
    mkdir -p $out/nshms/nsh-omarchy/0.2.0
    tar -xzf ${
      fetchurl {
        url = "https://static.crates.io/crates/nsh-omarchy/nsh-omarchy-0.2.0.crate";
        sha256 = "37d1743c20d5a3bed636655848610482be9928d47838de4ea511dfd938e3c799";
      }
    } -C $out/nshms/nsh-omarchy/0.2.0 --strip-components=1
  '';
in
rustPlatform.buildRustPackage {
  pname = "omasend";
  version = "0.5.0-unstable-2026-12-07";

  src = fetchFromGitHub {
    owner = "huacnlee";
    repo = "omasend";
    rev = "8a40955fc3dec47d0ec215c4ecd7e2344b1b0fcc";
    hash = "sha256-VY8pP51sF2cZ6LnPGNZGHvAx2WwMVdeRQ+2Upg214Fc=";
  };

  # #WORKAROUND: Disable Omasend's updater for immutable Nix store installs.
  # Date: 2026-12-18
  # Status: Permanent. Upstream work was abandoned. Local retirement was tested in 4d929dd.
  # Home Manager owns upgrades; suppress upstream's release polling and
  # in-app binary replacement for this immutable Nix store installation.
  patches = [ ./omasend-disable-updater.patch ];

  cargoRoot = "ext/omasend";
  cargoHash = "sha256-pZWHSM+ASNE+XPE/Q7O3kzmzzB3U/fOw/wVzq+qCCnQ=";
  cargoBuildFlags = [
    "--manifest-path"
    "ext/omasend/Cargo.toml"
    "--bin"
    "omasend"
  ];

  nativeBuildInputs = [
    pkg-config
    clang
    wrapGAppsHook4
    nshCli
  ];
  buildInputs = [
    gtk4
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    openssl
    libxcb
    xdg-desktop-portal
  ];

  # #WORKAROUND: Stage a checkout-shaped NSH toolchain and both vendor graphs for Omasend.
  # Date: 2026-12-18
  # Status: Permanent. Upstream work was abandoned. Keep until the local Omasend retirement is integrated.
  # NSH resolves its source relative to the executable and modifies the build's vendor copy.
  # no-bash-allow: Nix stdenv uses its shell interface to prepare the pinned TSX bundle.
  preBuild = ''
    export NSH_HOME="$TMPDIR/nsh"
    mkdir -p "$NSH_HOME"
    cp -r ${nshModules}/nshms "$NSH_HOME/nshms"
    # NSH finds its source relative to its real executable path. Give the
    # pinned CLI a checkout-shaped build directory so generated Cargo crates
    # use its local sources instead of looking for nsh-core on crates.io.
    mkdir -p "$TMPDIR/nsh-toolchain/target/debug"
    ln -s ${nshCli.src}/crates "$TMPDIR/nsh-toolchain/crates"
    ln -s ${nshCli.src}/Cargo.toml "$TMPDIR/nsh-toolchain/Cargo.toml"
    ln -s ${nshCli.src}/Cargo.lock "$TMPDIR/nsh-toolchain/Cargo.lock"
    cp ${nshCli}/bin/nsh "$TMPDIR/nsh-toolchain/target/debug/nsh"
    # The generated workspace needs crates from both locked Cargo graphs.
    # Nix copied the app vendor tree into the build directory, where build
    # scripts can modify it; add the CLI's missing crates to that copy.
    vendorDir="$(realpath "../$(stripHash "$cargoDeps")/source-registry-0")"
    for crate in ${nshCli.cargoDeps}/source-registry-0/*; do
      name="''${crate##*/}"
      if test ! -e "$vendorDir/$name"; then
        cp -Lr "$crate" "$vendorDir/$name"
        chmod -R u+w "$vendorDir/$name"
      fi
    done
    "$TMPDIR/nsh-toolchain/target/debug/nsh" build --release -o "$TMPDIR/omasend-interface"
    test -s "$TMPDIR/omasend-interface/bundle.js"
    export OMASEND_BUNDLE="$TMPDIR/omasend-interface"
    export CARGO_TARGET_DIR="$PWD/target"
  '';

  doCheck = false;
  # no-bash-allow: Nix stdenv uses its shell interface for the package install phase.
  postInstall = ''
    install -Dm644 assets/omasend.desktop $out/share/applications/omasend.desktop
    install -Dm644 assets/omasend.png $out/share/icons/hicolor/1024x1024/apps/omasend.png
  '';

  meta = {
    description = "Native client for the LocalSend protocol";
    homepage = "https://github.com/huacnlee/omasend";
    license = lib.licenses.mit;
    mainProgram = "omasend";
    platforms = lib.platforms.linux;
  };
}
