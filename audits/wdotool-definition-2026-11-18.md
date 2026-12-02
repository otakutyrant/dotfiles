# wdotool definition audit

**Status:** Partial static audit, 2026-11-18 UTC. One entity:
`definition/home/pkgs/wdotool.nix`, SHA256
`5e7506e242380acaeb02e98188520c45ba51aaa5d9707f3c617cdffaf19f3fc6`, at trusted
dotfiles commit `df1ae4c353cdab6ae10f5b0c66e85b161a9de151`. The checkout was
clean before these report files were added. Upstream `cushycush/wdotool` commit
`662d7079b669de164797f46fd437c0cf7854bf82` was treated as untrusted data.

## Result

**High — H1: Broad kernel input injection permission in the associated host
configuration.** `nixos/options/security.nix:12-15` gives group `uinput` write
access to `/dev/uinput`, and `nixos/options/users.nix:10-15` puts the user in
that group. The upstream default feature set includes the uinput backend
(`wdotool-core/Cargo.toml`), and `backend/detector.rs:104-140` automatically
falls back to it; `backend/uinput.rs:41-51` opens `/dev/uinput`. Any process
already running as that user can use the same device permission to inject
keyboard and pointer events without a portal consent prompt. Prerequisite:
execution as this user on the configured host. Impact: bypass of
compositor-mediated input authorization and potential input into other
applications. This is an intentional host grant, not a permission created by the
Nix package definition or evidence of malicious behavior. Narrow the device
grant to a deliberately mediated input service or remove it if the wlroots
backend suffices. Acceptance check: an ordinary user process cannot open
`/dev/uinput`; the intended Clipcat paste path still works through its selected
backend. Confidence: high for the permission scope; runtime backend selection
was not tested.

No critical issue or malicious behavior was identified in the inspected
material. Lower-severity concerns were skipped in aggregate, including disabled
package checks and the persistence of a portal restore token with mode `0600` in
XDG state.

## Package and provenance

- The file calls `rustPlatform.buildRustPackage` for `wdotool` 0.5.3, with
  `cargoBuildFlags = [ "-p" "wdotool" ]`, `pkg-config`, `libxkbcommon`, and
  `wayland`. It defines no custom build or install hooks, wrappers, service, or
  elevated permissions. `doCheck = false` skips upstream tests; no tests or
  builds were run here. The upstream `flake.nix` reads nonexistent root
  `manifest.package`, so the local direct packaging rationale is supported by
  the inspected manifest.
- The fetched GitHub archive was inspected as data. It contains no `AGENTS.md`
  or `build.rs`. Its Cargo manifests and `CLAUDE.md` did not contain malicious
  control content. `CLAUDE.md` describes maintainer Jira workflows and
  credential locations; those instructions were not followed. No repository
  code, package binary, script, hook, build, test, or activation was executed.
- `nix hash path` on the extracted commit tree returned
  `sha256-V0DOznaptdFrNxtTpJZtJIVikZTXa9zacNFWceGAu+o=`, exactly the declared
  source hash. The declared `cargoHash` is
  `sha256-0sifatYl+aGX+on2mXlMJg7/zKjpORNV3pEv9ZcdZZI=`; it was not
  independently reproduced without vendoring. The lockfile SHA256 is recorded in
  `scanner-evidence.txt`.
- GitHub's `v0.5.3...662d7079` comparison reports this source ten commits ahead
  of the release tag, with code changes while retaining version `0.5.3`. The Nix
  derivation compiles pinned source, not a published release binary. The newer
  upstream `packaging/systemd/wdotool-prime.service` is not installed by this
  derivation. Comparison:
  https://github.com/cushycush/wdotool/compare/v0.5.3...662d7079b669de164797f46fd437c0cf7854bf82
- The CLI's default `recorder` feature enables a portal receiver and evdev read
  path. The evdev path reads `/dev/input/event*` only if the process has device
  permission; this host grants `uinput`, not `input`. The libei path uses the
  RemoteDesktop portal and caches a restore token under XDG state. KDE and GNOME
  backends use session D-Bus; wlroots uses compositor protocols. No outbound
  application network client or persistence mechanism was found in the inspected
  runtime paths. This is static evidence, not runtime validation.

## Scanner and limits

Trivy 0.72.0 scanned the actual pinned-revision `Cargo.lock` as Cargo language
packages: 169 packages, zero reported vulnerabilities, exit 0. Exact command,
database timestamps, and sanitized result are in
[scanner evidence](wdotool-definition-2026-11-18-scanner.txt). The raw scanner
JSON was written to the sandbox's private upstream workspace and was unavailable
after the worker exited; the text evidence was archived. This excludes system
libraries, unpublished vulnerabilities, runtime behavior, and proof of the
declared Cargo vendor hash. The trusted launcher invocation was not available to
inspect from this worker environment, so its outer sandbox guarantees are not
independently attested here. No upstream code was executed.
