# systemd 260.5 same-output audit continuation

**Date:** 2026-11-28 UTC. **Status:** Partial bounded review. No confirmed high
or critical finding in the inspected scope. This continuation does not replace
[the prior report](systemd-report.md).

## Identity and provenance

- Installed output `/nix/store/kmzlca218j6j1ar292fxj7707qzypij8-systemd-260.5`
  still hashes with `nix hash path` to
  `sha256-yY+7W03NuapBUvmlJE8w3LeRiy8PwlOGAqCudQMUP6c=`.
- The checkout pins `NixOS/nixpkgs@cd4ea8d57de16f4810bc5f14207bac45fbf19f67`.
  Its [systemd recipe](nixpkgs-systemd-default.nix) selects `systemd/systemd`
  tag `v260.5` and source NAR
  `sha256-QLQad4pKkaf99k+ABOaooKi5TSX0iHH9XtMn/fy1rfE=`. The fetched
  [tag archive](systemd-v260.5.tar.gz), extracted only as data into
  `systemd-260.5/`, produced that exact NAR hash. The upstream `AGENTS.md` and
  root `meson.build` were inspected as data; no malicious control-file
  instruction was identified. Upstream code, build hooks, and tests were not
  executed.
- The six recipe patch files were fetched from that exact nixpkgs revision into
  [nixpkgs-patches](nixpkgs-patches/) and their hunks inspected. They preserve
  `/nix` mounts, relocate zoneinfo, add the Nix store to lookup paths, set the
  default executable path, suppress an unmerged-usr taint, and change timesyncd
  NSCD use when validation is disabled. The recipe also rewrites paths, moves
  example units, and wraps cryptsetup binaries. No high or critical defect was
  confirmed in these changes. This is source and recipe review, not an
  independently reproduced build or binary provenance check.
- The supplied current `home/options/env.nix` identity is
  [current-home-options-env.nix](current-home-options-env.nix), SHA-256
  `435e3a2d0107eabbfa7c49fdb7b1afa418b3a730f6e74b9d0fa97e9ae289f0c8`. The
  checkout copy hashes to
  `3f8c3bb3101879238564b4475ead468c693302fee5d64b034fb415c92ed313ab`. Other
  local declared files are treated as matching this checkout per the task's
  current-identity statement.

## Current manager boundary and correction

The current overlay adds `GROK_HOME` to both `home.sessionVariables` and
`desktopNames`, so it reaches `systemd.user.sessionVariables`, the sourced
desktop environment, and the graphical environment import. It names an XDG
configuration path, not a credential value. Any reading of the prior report as a
complete list of variables exported to the user manager would omit this current
variable. The current file also appends `home.sessionPath` after the NixOS
baseline in `environment.d/90-desktop-path.conf`; Elephant's forced null `PATH`
inherits that user-manager value. This is same-user command lookup, with no
demonstrated system-manager privilege transfer.

The reviewed Home Manager service definitions start ordinary user units. The
desktop-session entry uses `systemctl --user` after importing public graphical
variables. The magnet handler uses `systemd-run --user`, and the keyring
activation uses the user bus. Separately, current desktop entries call
`systemctl reboot`, `systemctl suspend`, and `poweroff` without `--user`; these
request system power actions through systemd/logind and the configured Polkit
boundary. The prior report's sentence about _reviewed Home Manager user-unit
calls_ remains correct only for those calls; it must not be generalized to every
systemd command in the current files. The NixOS configuration enables Polkit and
selects privileged system services, while a `systemd.network.links` naming rule
does not by itself enable networkd. Effective live units, generated permissions,
and runtime bus authorization were not measured here.

In upstream source, `src/core/dbus-manager.c` routes unit management and
daemon/environment mutations through `bus_verify_*` checks;
`src/login/logind-dbus.c` uses Polkit checks around power and session actions.
This is a bounded code-path observation, not proof that every method or local
policy is safe. No unexpected fetch, credential disclosure, or hidden
persistence was confirmed in the inspected source and local unit declarations.
Lower-severity observations were skipped in aggregate.

## Cppcheck evidence and limits

Cppcheck **2.18.3** was run as a static parser on nine nonempty upstream C
files, without compiling or running upstream code. Both commands used a
90-second limit; neither timed out. Raw combined output is preserved as
[manager scan](cppcheck-systemd-260.5.raw.txt) and
[patch-path scan](cppcheck-systemd-260.5-patches.raw.txt).

1. `timeout 90s /nix/store/f4ai5nyqwcc514zrmr27pf4x1y4n6k6c-cppcheck-2.18.3/bin/cppcheck --language=c --enable=warning,portability --max-configs=1 --suppress=missingInclude --suppress=missingIncludeSystem --template=gcc --error-exitcode=2 systemd-260.5/src/core/execute.c systemd-260.5/src/core/dbus-manager.c systemd-260.5/src/login/logind-dbus.c systemd-260.5/src/run/run.c systemd-260.5/src/timesync/timesyncd.c`
   — **exit 2**; five files processed.
2. `timeout 90s /nix/store/f4ai5nyqwcc514zrmr27pf4x1y4n6k6c-cppcheck-2.18.3/bin/cppcheck --language=c --enable=warning,portability --max-configs=1 --suppress=missingInclude --suppress=missingIncludeSystem --template=gcc --error-exitcode=2 systemd-260.5/src/shared/fstab-util.c systemd-260.5/src/shutdown/umount.c systemd-260.5/src/basic/time-util.c systemd-260.5/src/core/taint.c`
   — **exit 2**; four files processed.

The raw diagnostics are unknown build macros, one-configuration and
branch-analysis limits. No reported diagnostic establishes a high or critical
vulnerability. Missing generated headers/macros, restricted configuration
exploration, and Cppcheck's heuristic coverage limit the result. The prior
[Grype evidence](systemd-scanner.txt) covers a nonempty 260.5 CPE, while its
installed-output scan identified no components; that distinction still applies.
No Kimi probe or review was run.

**Disposition:** Partial. Preserve this workspace and evidence for follow-up if
fuller build-aware analysis or live unit verification is requested. Dotfiles
source, inventory, ledger, and other audit files were not modified.
