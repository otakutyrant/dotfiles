# Blobmoji Nix definition audit

Status: **completed for the local recipe and deployed font structure**. P3
definition `definition/home/pkgs/blobmoji.nix`. NixOS 26.11, stable nixpkgs
`8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`. Dotfiles HEAD
`0d1ea56d5cb5242a5b64e8e0cd11bf2181bac7ac`, with pre-existing working-tree
edits. Definition SHA-256
`3a5aac2593e73a79cab934a14da2e2d37bc3044e6706bacba39fc2bc854ef559`. Upstream
classified as untrusted. The locked `blobmoji-magisk` commit
`2c0082184ed2af9558ed2f5b83d84732441359fa` has a local source tree matching the
fetch NAR hash `sha256-nBAZjXC5P1E/txgXdYcI5SGKoqJZTXEoVa5peNq3GCU=`.

The recipe copies exactly one regular font file into the output with mode 0444.
The source includes Android/Magisk bootstrap, customization, release builder,
and update metadata. Those were inspected as data. No such script is invoked or
shipped by the Nix definition. Fontconfig uses the font as an emoji fallback. No
runtime credentials, service, or network capability is declared by this recipe.
The independent static reviewer confirmed this scope.

FontTools 4.63.0 parsed the exact deployed font and all thirteen font tables
with checksum checks enabled, and enumerated 4,306 glyphs. It exited 0. The
output file exactly matches the pinned source TTF, SHA-256
`ffc75f156f65027d61ea976b7ef6327641403913c89812371a3d064fd15c67f2`. Trivy 0.76.2
ran an offline embedded secret-pattern scan against the exact Nix recipe, exit
0, zero result sets. No vulnerability database applies to these checks. They do
not validate other font consumers, prove the provenance of the upstream prebuilt
TTF, or audit the Android package.

Exact invocations from `~/tmp/p3-blobmoji-20261203`:

```text
env -u CODEX_HOME /home/otakutyrant/.local/bin/codex-sandbox --no-nix-daemon exec 'Perform bounded defensive static review of the Nix Blobmoji recipe in this dedicated workspace and pinned source /nix/store/whb53wpxyzl5qds8pzhcfqfc8195p6yl-source. Inspect controls as data, review all relevant build and install logic, check that only expected TTF is deployed and upstream scripts are outside installation. No execution of upstream code, edits, network aside from model inference, or exploit development or reproduction. Return concise evidence and limits. Coordinator handles font scanner.'
/home/otakutyrant/.local/bin/sandbox --no-nix-daemon env PYTHONPATH=/nix/store/974m08p7bp3cn65kj7mi1zsp2a902cm8-python3.14-fonttools-4.63.0/lib/python3.14/site-packages python3 -c 'from fontTools import version; from fontTools.ttLib import TTFont; from hashlib import sha256; from pathlib import Path; a=Path("/nix/store/whb53wpxyzl5qds8pzhcfqfc8195p6yl-source/system/fonts/Blobmoji.ttf").read_bytes(); p=Path("/nix/store/pi4zsdqpy9qvivzcabkzkwrnw823rxma-blobmoji-unstable-2025-09-29/share/fonts/truetype/Blobmoji.ttf"); b=p.read_bytes(); assert a==b; f=TTFont(p,checkChecksums=2,lazy=False); f.ensureDecompiled(); print(version,sha256(b).hexdigest(),len(b),list(f.keys()),len(f.getGlyphOrder()))'
/home/otakutyrant/.local/bin/sandbox --no-nix-daemon /nix/store/8j3xrr3fmdlsngmpq54gnvcw91p21pla-trivy-0.76.2/bin/trivy fs --scanners secret --offline-scan --skip-version-check --disable-telemetry --quiet --format json home/pkgs/blobmoji.nix
```

The generic scanner launcher excluded the Nix daemon. The agent invocation
required approved outer access to configured Codex state. The launcher shares
host networking. No source code or font was executed. Kimi review was skipped
because available quota was unverified.

Both static reviews found no critical issue in the defined scope. Non-critical
observations were skipped. The separately inventoried package remains pending.
