# ChatGPT installed package 26.917.71314 continuation

- Entity: `package/chatgpt`, installed Home Manager override selected from
  `home/modules/development.nix` and `home/pkgs/chatgpt.nix`.
- Identity: `nixos-26.05`; stable `nixpkgs`
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`; local recipe SHA-256
  `c5d21bc5d71664f834a9f2755f4c7749920508f289be6b5fd9994405057cc0b8`; pinned
  Moraxyc revision `294e967ba4b504cec68ab969c8850f01dd8433c2`; Debian input hash
  `sha256-hR7Ci2W94v8dqfN9zfW24gqRXHVo+LLOmTwAQo8BiuU=`; installed output
  `/nix/store/4acxaa18pfv6d15mnzc1baxswrz57fyr-chatgpt-26.917.71314`, NAR
  `sha256-WwC/aPBOdyuIlHavaeDjVdHKEzTDdRKrQnhMcDmJgUY=`.
- Date: 2026-11-29 CST. Status: **partial**. No high or critical issue was
  confirmed in this bounded continuation.

The previous [package review](chatgpt-package-2026-11-27-continued.md) reused a
successful OSV scan of 46 identified npm components in the exact installed ASAR.
This continuation closed part of the native dependency gap: Vulnix 1.12.4
successfully scanned the installed output's Nix runtime closure, finding 20
version-matched package rows. The
[scanner evidence](chatgpt-package-2026-11-29-continued-scanner.txt) records the
exact trusted-sandbox command, cache time and exit;
[raw JSON](chatgpt-package-2026-11-29-continued-vulnix.json) is retained.

A bounded `codex-sandbox --no-nix-daemon exec` worker in dedicated
`~/tmp/dotfiles-audit-chatgpt-package-20261126` checked the six CVSS 9+ leads
against shipped libraries and ELF links. Its
[separate report](chatgpt-package-2026-11-29-continued-worker.md) identifies
three product/version/architecture mismatches (Apache ORC versus GStreamer Orc,
Ruby zlib versus C zlib, and Perl affected-version conditions). It confirmed
that Qt6Network links the matched Brotli decoder, but could not establish
whether this app loads that library and sends untrusted compressed data to it. A
follow-up `nix why-depends` through the trusted sandbox showed a direct package
reference to Qtbase; static search found that reference only in the ChatGPT
wrapper and `libqt6_shim.so`. The shim links Qt6Core, Qt6Gui and Qt6Widgets,
with no Qt6Network dependency in that direct chain. This narrows, but does not
eliminate, dynamic plugin loading. The glibc `%mc` width precondition was also
not traced through opaque binaries; a `strings` search of the 304 MB ChatGPT ELF
found no literal `%[width>1024]mc` pattern. Neither lead is a confirmed
application vulnerability. Lower-severity observations were skipped in
aggregate.

The package remains partial because Brotli and glibc reachability, other
high-scoring closure leads, opaque Electron/native components, source-to-output
equivalence and runtime permission behavior are unresolved. The matched Nix
closure gives component-level advisory coverage, but does not prove loaded code
or exploitability. No app, upstream script or untrusted code was run on the
host. Retain the dedicated workspace for further bounded review.
