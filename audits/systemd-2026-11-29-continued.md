# systemd 260.5 audit continuation

Date: 2026-11-29 CST (2026-11-28 UTC). Status: **partial**. Host release line
`nixos-26.05`; supplying package set: stable `nixpkgs` revision
`cd4ea8d57de16f4810bc5f14207bac45fbf19f67`. The selected installed output
`/nix/store/kmzlca218j6j1ar292fxj7707qzypij8-systemd-260.5` rehashed to
`sha256-yY+7W03NuapBUvmlJE8w3LeRiy8PwlOGAqCudQMUP6c=`, matching the
[prior partial report](systemd-2026-11-18.md). Upstream tag `v260.5` source NAR
`sha256-QLQad4pKkaf99k+ABOaooKi5TSX0iHH9XtMn/fy1rfE=` matches the pinned recipe.

The required trusted `codex-sandbox --no-nix-daemon exec` worker reviewed the
upstream archive and its controls as data, six NixOS patch hunks, current
system/user manager calls, and D-Bus authority paths. Its
[separate report](systemd-2026-11-29-continued-worker.md) records the inspected
paths. No upstream code was executed; Kimi was skipped for lack of existing
quota evidence. The dedicated workspace `~/tmp/dotfiles-audit-systemd-20261118`
was retained. Of seven locally declared integration files, six match the
retained checkout; `home/options/env.nix` changed to SHA-256
`435e3a2d0107eabbfa7c49fdb7b1afa418b3a730f6e74b9d0fa97e9ae289f0c8`, so its exact
current content was copied separately into that workspace and reviewed. It adds
`GROK_HOME` to the user-session environment and adjusts user-manager path
composition. No system-manager privilege transfer was confirmed from that
change.

[Cppcheck 2.18.3](systemd-2026-11-29-continued-scanner.txt) scanned nine
relevant upstream C files with missing build macros and one-configuration
limits. [Vulnix 1.12.4](systemd-2026-11-29-continued-vulnix.json) scanned the
**real installed runtime closure** with a same-day NVD cache, producing five
affected dependency records and 13 CVE matches. The severe Brotli lead enters
the closure through libcurl; no automatic Brotli-decoding option was found in
the reviewed systemd curl call sites, and the network helpers carrying libcurl
are not enabled by the local declarations. The two zlib CVEs identify other zlib
products, while the glibc `scanf` trigger was not found in systemd source and
GCC's AArch64 advisory does not match x86_64. No applicable high or critical
dependency issue was established in this recorded scope. Other observations were
skipped in aggregate.

The prior report's statement that the Wi-Fi interface rule **limits** LocalSend
exposure must be read narrowly: that file declares an interface rule, while the
[separate networking-option audit](nixos-networking-option-2026-11-26-continued.md)
found the effective NixOS firewall also opens port 53317 globally through the
LocalSend module. This is an existing configuration finding, not a new systemd
package defect. The current desktop entries also include system power actions
that cross the configured Polkit boundary; the source review found permission
checks but did not test effective runtime authorization.

No new high or critical issue was confirmed in the systemd package continuation.
`systemctl is-enabled` could not connect to the system scope bus from this
review environment (`Operation not permitted`), so effective active units and
their runtime permissions remain unverified. The sandbox did not rebuild the
package or attest source-to-binary equivalence. Keep status **partial** until
the target generation's unit/socket state and relevant permission boundaries can
be inspected. Retain the dedicated workspace and scanner cache.
