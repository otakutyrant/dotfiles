# Sarasa Fixed SC Nix definition audit

Status: **completed for the local recipe and installed font structure**. P3
entity `definition/home/pkgs/sarasa-fixed-sc.nix`, NixOS 26.11, stable nixpkgs
`8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`. Dotfiles HEAD
`0d1ea56d5cb5242a5b64e8e0cd11bf2181bac7ac`, with pre-existing working-tree
edits. Recipe SHA-256
`15f80513f064a192695af29377ff0dd74e4126b4b3156796934ef5f0e7b6817f`. The upstream
release archive is untrusted data. Its raw SHA-256 is
`960e59559189e437ef15a869aff6e4a0596b35c9bea1893523fa1370af7b4a46`, matching the
fixed hash in the recipe.

The reviewed recipe uses the standard builder with an explicit 7z unpack phase
and copies only the Regular face, mode 0444. The identified release archive
lists ten flat TTF members. Streaming the Regular member produced bytes
identical to the installed face. The output is selected by the system font set
and the desktop greeter. No runtime service, updater, executable or credentials
are declared by the recipe.

7-Zip 26.04 read the archive as data. FontTools 4.63.0 parsed and checked the
exact font's 20 tables and enumerated 54,137 glyphs. Its SHA-256 is
`00ce04a6b4128858a1408f0b26479abc489b18829bad05c0b55eca97bc4140c3`. Trivy 0.76.2
ran an offline secret-pattern scan of the exact recipe, exit 0 with zero result
sets. Both scanner runs exited 0. No vulnerability database applies to these
modes. Generic scanner sandbox excluded the Nix daemon. No project build,
install or rendering was performed. This scope does not attest how upstream
compiled the font or test downstream renderers.

Exact invocations from `~/tmp/p3-sarasa-definition-20261203`:

```text
env -u CODEX_HOME /home/otakutyrant/.local/bin/codex-sandbox --no-nix-daemon exec 'Read-only defensive P3 audit of the exact local Sarasa Fixed SC 1.0.37 Nix definition, selector and installed font. Read AGENTS.md and staged recipe. The verified package archive is /nix/store/4kx03799y8gwv350kkvw1nlc00agcdm0-SarasaFixedSC-TTF-1.0.37.7z and output /nix/store/21wjlr4dac7216zx62yk1f91cz9hap9r-sarasa-fixed-sc-1.0.37. Inspect archive member metadata and packaging authority as data. No upstream code execution, changes, network aside from inference, exploitation or reproduction. Concise critical-only result and limits. Coordinator runs scanners.'
/home/otakutyrant/.local/bin/sandbox --no-nix-daemon env PYTHONPATH=/nix/store/974m08p7bp3cn65kj7mi1zsp2a902cm8-python3.14-fonttools-4.63.0/lib/python3.14/site-packages python3 -c 'from pathlib import Path
from hashlib import sha256
import subprocess
from fontTools import version
from fontTools.ttLib import TTFont
archive=Path('\''/nix/store/4kx03799y8gwv350kkvw1nlc00agcdm0-SarasaFixedSC-TTF-1.0.37.7z'\'')
file=Path('\''/nix/store/21wjlr4dac7216zx62yk1f91cz9hap9r-sarasa-fixed-sc-1.0.37/share/fonts/truetype/SarasaFixedSC-Regular.ttf'\'')
z='\''/nix/store/02pl56sahb3bvds52phqw63cd0vizsqr-7zz-26.04/bin/7zz'\''
print('\''archive sha256'\'',sha256(archive.read_bytes()).hexdigest())
listing=subprocess.check_output([z,'\''l'\'','\''-slt'\'',str(archive)],text=True)
print('\''members'\'',[line[7:] for line in listing.split('\''----------'\'',1)[1].splitlines() if line.startswith('\''Path = '\'')])
a=subprocess.check_output([z,'\''x'\'','\''-so'\'',str(archive),file.name])
b=file.read_bytes()
assert a==b
f=TTFont(file,checkChecksums=2,lazy=False)
f.ensureDecompiled()
print('\''fonttools'\'',version,'\''font_sha256'\'',sha256(b).hexdigest(),'\''font_bytes'\'',len(b),'\''tables'\'',len(f.reader.tables),'\''glyphs'\'',len(f.getGlyphOrder()))'
/home/otakutyrant/.local/bin/sandbox --no-nix-daemon /nix/store/8j3xrr3fmdlsngmpq54gnvcw91p21pla-trivy-0.76.2/bin/trivy fs --scanners secret --offline-scan --skip-version-check --disable-telemetry --quiet --format json home/pkgs/sarasa-fixed-sc.nix
```

The isolated Codex reviewer exited 0 and agreed with the independent static
reviewer. No critical issue was established in scope. Non-critical observations
were skipped. Kimi quota was unverified. The launcher shares host networking; no
upstream code was run. The separately inventoried package remains pending.

The dedicated workspace was removed after saving this report on 2026-12-03 CST.
