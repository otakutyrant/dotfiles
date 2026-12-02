# wdotool definition audit continuation

**Status: completed for the pinned definition and static source/dependency
scope, 2026-11-28 UTC.** Entity `definition/home/pkgs/wdotool.nix`, SHA256
`5e7506e242380acaeb02e98188520c45ba51aaa5d9707f3c617cdffaf19f3fc6`; wdotool
0.5.3 at `cushycush/wdotool` commit `662d7079b669de164797f46fd437c0cf7854bf82`.
This continues [the prior report](wdotool-definition-2026-11-18.md) and
[scanner evidence](wdotool-definition-2026-11-18-scanner.txt). No dotfiles or
repository audit records were edited.

## Result

**High H1 remains established, with no severity change.** The host grants the
normal user write access to `/dev/uinput` via `nixos/options/security.nix:12-15`
and `nixos/options/users.nix:10-15`. The pinned default Cargo features include
`uinput`; `wdotool-core/src/backend/detector.rs:102-140,157-189` leaves it as
the last automatic fallback, while `wdotool/src/main.rs:62-71` accepts an
explicit backend override. `wdotool-core/src/backend/uinput.rs:39-55` opens the
kernel device directly. Sway normally prefers the compositor protocol backend,
but that preference does not narrow the host device grant. The attacker
prerequisite, impact, remediation, and acceptance check remain as recorded in
the prior report. No new high or critical finding was substantiated.
Lower-severity observations were skipped in aggregate.

The local use is `home/files/config/sway/config:187`
(`clipcat-menu insert && wdotool key --clearmodifiers ctrl+v`);
`home/modules/gui-clients.nix:75` installs the package. The definition has no
custom wrapper, install hook, service, setuid bit, or capability grant. The
upstream `packaging/systemd` unit and GNOME extension are archive contents, not
installed by this `buildRustPackage` definition. The compiled default features
additionally include portal/libei, wlr protocols, KDE, GNOME, and recorder.
Portal input goes through RemoteDesktop consent and an XDG state restore token;
recording's evdev route requires separate `/dev/input/event*` read permission,
which the inspected local uinput rule does not grant. The Sway path therefore
does not require the broad uinput group for normal compositor input if that
backend works on the host; this was not runtime tested.

## Exact data handling and scanner commands

All commands below ran through `nu -c`; only trusted host tools parsed upstream
data. The archive was downloaded with:

`curl --fail --location --silent --show-error --output /home/otakutyrant/tmp/wdotool-662d7079.tar.gz https://github.com/cushycush/wdotool/archive/662d7079b669de164797f46fd437c0cf7854bf82.tar.gz`

`tar -tzvf /home/otakutyrant/tmp/wdotool-662d7079.tar.gz` and
`tar -tvzf /home/otakutyrant/tmp/wdotool-662d7079.tar.gz` inspected 135 entries
before extraction; no traversal, absolute path, link, or `AGENTS.md` entry was
found. `tar -xOf` read the root and package Cargo manifests and `CLAUDE.md`
before
`tar -xzf /home/otakutyrant/tmp/wdotool-662d7079.tar.gz -C /home/otakutyrant/tmp`.
Control content did not require stopping; upstream instructions were treated as
data. No upstream command, build, test, binary, or script was executed.

`nix hash path /home/otakutyrant/tmp/wdotool-662d7079b669de164797f46fd437c0cf7854bf82`
returned `sha256-V0DOznaptdFrNxtTpJZtJIVikZTXa9zacNFWceGAu+o=`, matching
`src.hash`. The archive SHA256 was
`747592c2ae7220443f8082423809374c4f7eeb416796224c28808a063ff31d16`; `Cargo.lock`
SHA256 was `d20f46db857034f800ac26846a1a933ce697d96210fc33209135995320b9307b`.

Fresh Trivy 0.72.0 Cargo lock scan: **exit 0, 169 packages, zero reported
vulnerabilities**. The exact command, database timestamps, result, and limits
are in [scanner evidence](wdotool-definition-2026-11-29-continued-scanner.txt).
The earlier scan reached the same count on 2026-11-18. The declared `cargoHash`
was not independently reproduced; no Cargo vendoring or build ran. Native Nix
package closure and live backend selection were not realized or tested. These
limits prevent a claim about the built binary or complete runtime closure; they
do not block completion of the stated pinned-definition static audit. No
critical issue was identified within that recorded scope.
