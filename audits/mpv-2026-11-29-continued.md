# `mpv-with-scripts` 0.41.0 audit continuation

- Date: 2026-11-29 CST. Status: **critical-found; queue paused**. The exact
  selected identity remains `nixos-26.05`, stable `nixpkgs`
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`, output
  `/nix/store/i69679vy2a8qkdfab1rknj3a1l10iw0n-mpv-with-scripts-0.41.0` (NAR
  `sha256-yDw94VrobsO0Ux0tAzjdT7uf90/Tl2Ze63xNxzrHWOE=`), unwrapped player
  `/nix/store/w1750dghwihm6cjdqci4rb9wqj821z7s-mpv-0.41.0` (NAR
  `sha256-L2iw0UUT6tRsAfEWTSdW2su2pamSeneLy4KtyIRNr/8=`).
- Local identity: `home/options/programs/mpv.nix` SHA-256
  `2b8a06f6953484a81fb9d74ac20991ea206ec1f241065f2453fe483a2220ef5a`,
  `home/files/config/mpv/scripts/subtitle_cmds.lua` SHA-256
  `79a9b419439509e5668f3e9cb46c5df5c0ee5fb37abeacd888209393cde59425`.

## MPV-2026-002 — critical: reachable Brotli decoder memory corruption

[Brotli 1.2.1's security release](https://github.com/google/brotli/releases/tag/v1.2.1)
identifies CVE-2026-111497 as an out-of-bounds write that permits remote code
execution. The selected mpv wrapper places `yt-dlp-2026.08.19` on `PATH`; mpv's
`ytdl_hook` can invoke it for media URLs. The installed `yt-dlp` Python
environment includes `python3.13-brotli-1.2.0`;
`_brotli.cpython-313-x86_64-linux-gnu.so` has a direct ELF dependency on
`libbrotlidec.so.1`. Its installed `yt_dlp/networking/_urllib.py` invokes
`brotli.decompress(data)` on HTTP responses with `Content-Encoding: br`. This is
a concrete path from attacker-controlled media-page HTTP response bytes to the
native decoder.

The Brotli 1.2.0 derivation lists one patch, upstream commit
[`e230f474`](https://github.com/google/brotli/commit/e230f474b87134e8c6c85b630084c612057f253e),
which changes `c/common/platform.h` compiler macro handling, not decoder bounds
checking. No decoder fix was identified in the selected 1.2.0 recipe. The
prerequisite is opening a media URL whose HTTP response an attacker controls and
that is handled through `yt-dlp`; impact is memory corruption in a process
running with this user's authority, with potential code execution. No exploit
payload was run and no compromise of this host is inferred. Severity follows the
upstream security release and this selected path, rather than a scanner score
alone. Avoid untrusted media URLs in this output. Update or backport the Brotli
decoder fix, rebuild the selected closure, and recheck that `yt-dlp` resolves to
the fixed decoder before resuming the queue.

## Other findings and coverage

The existing [high finding MPV-2026-001](mpv-2026-11-27-continued.md) for
CVE-2026-123095 in the built-in `ytdl_hook` remains open for this exact mpv
0.41.0 output. It requires an attacker-controlled playlist/media URL; the
documented fix is in mpv 0.42.0 or its backport.

[Vulnix evidence](mpv-2026-11-29-continued-scanner.txt) and
[raw JSON](mpv-2026-11-29-continued-vulnix.json) cover the actual 290-path Nix
closure: 17 matched package rows. The scanner's critical ORC match concerns
Apache ORC's LZO decoder, whereas this closure has `liborc-0.4.so` from
GStreamer Orc; its zlib match concerns Ruby's `Zlib::GzipReader`, whereas the
closure has C zlib. The glibc `%mc` format-width lead has no established call
path here. Other advisory matches, notably 145 FFmpeg matches, have not all been
triaged. Noncritical observations were skipped in aggregate.

The required bounded `codex-sandbox --no-nix-daemon exec` worker ran from the
dedicated `~/tmp/dotfiles-audit-mpv-20261127` workspace and verified the
installed wrapper, `yt-dlp` response path, native linkage, and package patch
identity. Earlier source and configuration review is in the
[prior report](mpv-2026-11-27-continued.md). Upstream control files were
inspected as data and no upstream code, media, or exploit was run on the host.
Optional Kimi review was skipped because no prior quota/status evidence was
available. The selected source-to-binary build was not reproduced. Retain this
workspace and scanner cache while the critical finding and remaining advisory
triage are unresolved. Do not advance the audit queue until user direction, per
the audit policy.
