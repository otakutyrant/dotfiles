# Linux-PAM 1.7.2 audit continuation

- Date: 2026-11-27 UTC; continuation completed at about 05:52 UTC.
- Host release line and package set: `nixos-26.05`, stable `nixpkgs` at
  `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`.
- Status: **partial**. No confirmed high or critical issue in the inspected
  scope. CPE vulnerability matching and effective PAM stack review remain
  uncovered.
- Entity: `package/linux-pam` 1.7.2, Nix output
  `/nix/store/9qqk0zxph7qihzs9hjy1hfgacb6ndmj1-linux-pam-1.7.2`.
- Dotfiles revision: `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`; pinned nixpkgs
  revision: `cd4ea8d57de16f4810bc5f14207bac45fbf19f67`.
- Installed-output content NAR hash:
  `sha256-C/aIItzBqFNRPIkKhiJ8Rt5Rl9YTeVDKK47qoWDNhFg=`, independently
  reproduced during this continuation by
  `nu -c 'print (^nix hash path /nix/store/9qqk0zxph7qihzs9hjy1hfgacb6ndmj1-linux-pam-1.7.2)'`.
  The output path was readable and contained `bin`, `etc`, `include`, `lib`,
  `sbin`, and `share`. `nix path-info` and `nix-store --query --hash` both
  returned `path ... is not valid` because this isolated environment has no
  `/nix/var/nix` registration database; registration as a live host store output
  was therefore not independently confirmed here.

## Scope and trust boundary

This continued [the 2026-11-17 partial report](linux-pam-2026-11-17.md). The
dedicated checkout predates the current dotfiles HEAD; its pinned nixpkgs
revision and the two relevant option files match the current checkout. The
dotfiles checkout is explicitly user-owned/trusted by the supplied instructions;
upstream `linux-pam` is untrusted and was inspected only as data. I read the
checkout `AGENTS.md`, saved report, package recipe, upstream `meson.build` and
`meson_options.txt`, module Meson manifest, patch, and the upstream CI and
auxiliary scripts. No upstream `AGENTS.md` was present in the extracted tree.
The control files showed ordinary Meson targets and CI install/build commands,
with no malicious control-file instructions observed. The CI and helper scripts
were not run.

The package recipe selects GitHub tag `v1.7.2` with fixed source hash
`sha256-V3XQqolinh+MqUefMDYJF9zP4fBJTHc7YKN+NEGjx1g=` and applies a fixed-hash
`pam_namespace` error-handling patch from
`dd62bac17221911106de165607c6925ea54b18d1`. I read the patch as data. The
Cppcheck input was the extracted upstream tag source, not the patched build
tree. I did not reproduce the source fetch hash, build the package, execute
upstream tests, or invoke authentication.

## External scans

[Scanner evidence](linux-pam-2026-11-27-continued-scanner.txt) records exact
commands, versions, UTC times, exits, scope, and limits.
[Cppcheck XML](linux-pam-2026-11-27-continued-cppcheck.xml) is retained as raw
evidence. Cppcheck 2.18.3 analyzed 183 C files and exited 2 by its configured
findings code. It produced 184 XML diagnostics. Tool error levels were triaged
as scanner diagnostics rather than assigned security severity; generated Meson
configuration was absent and several source configurations were not fully
analyzed. No high or critical defect was confirmed from those leads.
Non-critical leads were skipped in aggregate.

I prepared [a one-component CPE SBOM](linux-pam-2026-11-27-continued-sbom.json)
for the exact declared `linux-pam` 1.7.2 identity and attempted Grype 0.112.0.
Its database was absent. `grype db update` made no progress for more than 100
seconds and was interrupted; an offline scan then exited 1 with
`failed to load vulnerability db: database does not exist`. The empty report
file was inspected and removed. **Grype provided no vulnerability matching
coverage.** The earlier Trivy result likewise had zero supported files. No
vulnerability database date can be reported for Grype. A separate Trivy SBOM
attempt with `--skip-db-update` exited 1 because that sandbox had no cached
database; this also provided no vulnerability coverage.

## PAM integration context

The declared configuration has `security.pam.services.swaylock = { }` in
`nixos/options/security.nix` and enables greetd with a Sway/ReGreet greeter in
`nixos/modules/desktop.nix`. The worker workspace has no `/etc/pam.d`,
`/etc/pam.d/swaylock`, `/etc/pam.d/greetd`, or `/run/wrappers/bin/unix_chkpwd`.
Nix's registration database was unavailable, so the evaluated/generated service
stacks and wrapper ownership/mode could not be inspected without a different
system view. I did not activate NixOS or Home Manager. The declarations
establish intended services, not the effective authentication rules.

## Conclusion and next required step

No confirmed malicious behavior, high or critical vulnerability, or critical
least-privilege violation was found in this bounded continuation. This is a
**partial audit**, not assurance that Linux-PAM or this host's login paths are
safe. Complete CPE vulnerability matching with a working, dated database and
inspect the generated swaylock/greetd PAM files and wrapper permissions in a
read-only view of the target NixOS generation. Preserve this workspace and
reports until that coverage is completed. Repository source, inventory, and
ledger were not edited.
