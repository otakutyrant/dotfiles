# Bounded Codex worker conclusion

Run through installed `codex-sandbox --no-nix-daemon exec` from the retained
dedicated `~/tmp/dotfiles-audit-mpv-20261127` checkout on 2026-11-29 UTC. Scope:
selected mpv 0.41.0 wrapper and unwrapped output, installed yt-dlp path, four
scanner-critical closure matches, existing high playlist-hook finding, local
option and Lua script. The worker used static reads only; no media or exploit
payload was run.

The worker confirmed a remote response path: selected mpv wrapper adds yt-dlp to
`PATH`; yt-dlp's Python site environment includes Brotli 1.2.0; its `_brotli`
extension links `libbrotlidec.so.1`; `yt_dlp/networking/_urllib.py` calls
`brotli.decompress` for `Content-Encoding: br` responses. Brotli's listed
package patch, upstream `e230f474`, changes `c/common/platform.h` compiler macro
handling. The upstream 1.2.1 release fixes the decoder out-of-bounds write
CVE-2026-111497. A media URL controlled by an attacker can therefore reach the
vulnerable decoder with a crafted response. The worker classified this as a
critical exposure while distinguishing it from proven code execution or host
compromise.

The worker retained the pre-existing high mpv playlist-hook finding
CVE-2026-123095. The other scanner 9.8 matches did not establish critical mpv
exposure: glibc CVE-2026-5450 requires a specific `%mc` format call; Apache ORC
CVE-2025-47436 does not concern the selected GStreamer Orc library; Ruby zlib
CVE-2026-27820 does not concern native C zlib. The local A–B Lua script adds no
critical path in this review. Full FFmpeg advisory triage and build reproduction
were outside this bounded worker scope.
