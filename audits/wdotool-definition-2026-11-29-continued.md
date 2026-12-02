# `wdotool` local definition: continuation

**Result:** Completed the pinned definition's static source, packaging, local
integration, and Cargo dependency scope on 2026-11-29 CST. The
[prior high finding H1](wdotool-definition-2026-11-18.md) remains valid: the
configured user belongs to `uinput` and can write `/dev/uinput`, so any process
with that user's privileges can inject input. No new high or critical issue was
substantiated. Lower-severity observations were skipped in aggregate.

The host release line is `nixos-26.05`. Stable `nixpkgs` at
`cd4ea8d57de16f4810bc5f14207bac45fbf19f67` supplies this local
`final.callPackage` recipe. `home/pkgs/wdotool.nix` SHA-256
`5e7506e242380acaeb02e98188520c45ba51aaa5d9707f3c617cdffaf19f3fc6` selects
wdotool `0.5.3` from upstream commit `662d7079b669de164797f46fd437c0cf7854bf82`;
the remeasured source tree Nix hash matches
`sha256-V0DOznaptdFrNxtTpJZtJIVikZTXa9zacNFWceGAu+o=`. The selected output is
`/nix/store/4crwzy6zcan6c34nh7qybqamys507kyb-wdotool-0.5.3`, NAR
`sha256-IteKBHUsvbZYuCr6dmTKD63b6WvQSYowwsK0DcqZSU4=`. This output identity was
measured as data, not used as a runtime test.

The required trusted `codex-sandbox --no-nix-daemon exec` worker ran from the
retained dedicated `~/tmp/dotfiles-audit-wdotool-definition-20261118` checkout.
It inspected upstream archive entries and control files before extracting source
as data. It reviewed backend selection, `/dev/uinput` access, portal and
recorder paths, local Sway binding, and the absence of package wrappers or
installed upstream service units. It did not run upstream code, builds, tests,
or binaries. Its
[full continuation](wdotool-definition-2026-11-29-continued-worker.md) records
code paths and limits. The earlier optional Kimi review was skipped for lack of
quota evidence.

[Fresh Trivy evidence](wdotool-definition-2026-11-29-continued-scanner.txt)
records version `0.72.0`, the exact command, a database updated 2026-11-28 13:03
UTC, exit 0, 169 recognized packages from the pinned `Cargo.lock`, and zero
reported matches. The earlier scan of the same lockfile is
[retained](wdotool-definition-2026-11-18-scanner.txt). Raw JSON was written to
the worker's private temporary area and was unavailable for host archival;
sanitized counts and metadata are preserved. The Cargo vendor hash was not
independently reproduced, and the native dependency closure and live backend
were not tested. These limit this definition-scoped static conclusion;
`package/wdotool` remains a separate pending runtime entity.

The high finding is an intentional host permission grant rather than a new
permission created by this derivation. Its prerequisite is an already running
process as the configured user; its impact is compositor-independent keyboard
and pointer injection. The previous report gives remediation and an acceptance
check. No critical behavior was found in the reviewed scope. The completed
audit's dedicated checkout was removed on 2026-11-29 CST after evidence was
archived.
