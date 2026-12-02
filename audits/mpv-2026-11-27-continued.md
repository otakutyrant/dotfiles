# Continued audit: `package/mpv-with-scripts` 0.41.0

Date: 2026-11-27. Status: **partial with high finding**. Host release
`nixos-26.05`; supplier stable `nixpkgs` locked at
`cd4ea8d57de16f4810bc5f14207bac45fbf19f67`. Current Home Manager evaluation
selects `/nix/store/i69679vy2a8qkdfab1rknj3a1l10iw0n-mpv-with-scripts-0.41.0`;
its remeasured NAR is `sha256-yDw94VrobsO0Ux0tAzjdT7uf90/Tl2Ze63xNxzrHWOE=`,
matching the [prior partial report](mpv-2026-11-17.md). The selected unwrapped
mpv output is `/nix/store/w1750dghwihm6cjdqci4rb9wqj821z7s-mpv-0.41.0`, NAR
`sha256-L2iw0UUT6tRsAfEWTSdW2su2pamSeneLy4KtyIRNr/8=`. The local option and Lua
script identity are from checkout `37360702005f8fad244f642d02464af81a354e4f`.

## MPV-2026-001 — high: playlist entry injection in bundled ytdl_hook

[CVE-2026-123095](https://osv.dev/vulnerability/CVE-2026-123095) lists mpv
versions from 0.29.0 up to but excluding 0.42.0, with CVSS 7.7 High. A page or
feed controlled by an attacker can supply a playlist URL containing a newline.
`ytdl_hook` checked the first line, then appended the remaining line as a
separate playlist entry. The added entry could reach local `file://` or `av://`
inputs and potentially load a shared object through LADSPA, under the user's
account. The
[upstream fix](https://github.com/mpv-player/mpv/commit/c3096515dcd26c14004f985538b5aa41db613856)
rejects control characters in playlist entry URLs.

The pinned nixpkgs `pkgs/by-name/mp/mpv-unwrapped/package.nix` selects GitHub
tag `v0.41.0` with source hash
`sha256-gJWqfvPE6xOKlgj2MzZgXiyOKxksJlY/tL6T/BeG19c=`. The selected derivation
records no `patches`; its `postPatch` changes only the Meson configuration
string and script shebang handling. The built player contains `ytdl_hook.lua`,
`url_is_safe`, and the pre-fix `Playlist entry does not have unique URL` string,
while the fix's `Playlist entry URL contains control characters` string was
absent. This supports that the selected output carries the vulnerable hook. No
exploitation was attempted; the prerequisite is opening attacker-controlled
media pages or playlists through the hook. The outcome may include local-file
access or user-level code execution; it does not imply root execution. Until
fixed, avoid untrusted pages and playlists with this mpv output. Update to a
release containing the fix or backport the exact upstream check, then rebuild
and verify the selected output and hook.

## Review and limits

The dedicated trusted checkout is `~/tmp/dotfiles-audit-mpv-20261127`. Its
`AGENTS.md`, prior report, Nix selection, fixed-hash recipe, installed wrapper,
local `home/options/programs/mpv.nix`, and Lua file were read as data. A bounded
`codex-sandbox exec` worker reviewed source provenance, installed components,
D-Bus/network/file permissions and advisory applicability. The wrapper makes Lua
and `yt-dlp` available. The local Lua script only manages A–B loop state; the
user-triggered ffmpeg binding still passes media-derived values to ffmpeg, with
exploitability unconfirmed. The runtime closure contains 290 store paths,
including FFmpeg, libass, Lua and yt-dlp. The upstream source archive was
absent, so the exact source-to-binary comparison was not completed; no upstream
code, media or tests were executed. No malicious control file was identified.
Other lower-severity observations were skipped in aggregate.

Vulnix 1.12.4 was launched against the exact selected output and closure through
the trusted generic sandbox with daemon access, but timed out after 90 seconds
before emitting results. The earlier Trivy run recognized zero dependency
inputs. Thus this audit does not have supported dependency-vulnerability scanner
coverage and remains partial. See
[scanner evidence](mpv-2026-11-27-continued-scanner.txt), including exact
command and empty
[stdout](mpv-2026-11-27-continued-vulnix-stdout.txt)/[stderr](mpv-2026-11-27-continued-vulnix-stderr.txt)
artifacts. Optional Kimi review was skipped because no prior quota/status
evidence was available. Retain the incomplete dedicated workspace. Next: patch
or update mpv, verify the fixed hook in the selected output, and obtain a usable
dependency advisory scan.
