# Nerd Fonts Symbols Only 3.5.0 security audit

**Partial. No critical issue identified in the selected release archive, package
install phase or deployed fonts.**

NixOS 26.11, stable nixpkgs 8ffbc60b79e394393670d18a3c9a6b3d72aac6eb. Current
fonts.packages selects 3.5.0, superseding the inventory's 3.4.0. Exact
derivation: 4pbz8hp3fn3vmdz9wzccjr7dvn9fwkn7-nerd-fonts-symbols-only-3.5.0.drv.
The upstream
[Symbols Only release archive](https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.0/NerdFontsSymbolsOnly.tar.xz)
matched SHA-256
b7ef2283462b435f1fe91d729dc412d5dbe34269dd2c7f4e1d803e4105c8d883.

The Nix recipe runs the installFonts helper and installs two prebuilt TTFs. The
release's README, license and Fontconfig snippet are outside the installed
output. The two installed files match the archive byte for byte. The
[asset check](reports/p3-static-assets-2026-12-03.py) ran through the trusted
generic sandbox using FontTools 4.63.0 with table checksum verification enabled.
It decompiled 14 tables and 10,522 glyphs in each file. SHA-256 hashes are
0546de2600fecaedb017a02acf4d4ee5b941eaf7afb589db9b4989ef19a4879b (Regular) and
2dc316f2505a0cbfbcf6060a1b4ba85b0a2974189e30c0037cdedc436a25a4ff (Mono).

The local desktop configuration sets Symbols Nerd Font Mono as a fallback for
terminal glyphs, including Neovim file icons. No package runtime executable or
library is installed.

Offline Trivy 0.76.2 secret scan at 2026-12-03 15:26:45 UTC exited 0 with no
result sets. Exact command from the dedicated workspace:

    /home/otakutyrant/.local/bin/sandbox --no-nix-daemon /nix/store/8j3xrr3fmdlsngmpq54gnvcw91p21pla-trivy-0.76.2/bin/trivy fs --scanners secret --offline-scan --skip-version-check --disable-telemetry --quiet --format json exact-source

The source-to-prebuilt relationship for the release fonts and behavior in
downstream renderers were not established. Local-input model-worker coverage is
limited by the approval decision recorded in the adw-gtk3 report. Kimi quota was
unverified. Workspace retained at
/home/otakutyrant/tmp/p3-nerd-fonts-symbols-only-20261203.
