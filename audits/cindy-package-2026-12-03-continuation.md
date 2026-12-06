# Cindy 0.1.153 package audit continuation

Status: **partial**. This continues
[the 2026-12-02 audit](cindy-package-2026-12-02.md) for the same release bytes.
No critical issue was established in the inspected packaging and integration
scope. Non-critical observations were skipped.

## Identity and scope

The dotfiles revision was `0d1ea56d5cb5242a5b64e8e0cd11bf2181bac7ac`. The
working tree already had 14 changed or untracked entries. The flake, lock, Cindy
recipe, selecting module, and keyring option matched HEAD. NixOS release is
`nixos-26.11`. The recipe uses `nixpkgs-unstable`
`e713fda5ec9fad59317d86214b1ee646a11896ea` via [flake.nix](../flake.nix#L53).
The [recipe](../home/pkgs/cindy.nix) SHA-256 is
`fba57aedbc6a6f796692b61f9c21ee6883e1590af3c31ed7864401386b855d1f`. Running
`sha256sum /nix/store/b08vlyr46b68dwqqb6ypzfmdfw8d40q7-cindy-0.1.153-linux-x64-global.deb`
returned `7b9e867639b76ce353ca0a9a2067389e8919c089f6f1cb4ce8d99e1b1466422f`,
which matches the declared fetch hash. The current profile resolves to
`/nix/store/px2cfq9agq5cvmhdm4fc9wk1p26zd4cw-cindy-0.1.153`.

The Debian payload and installed resources both identify source commit
`362db0ed686a16df8cf4aff9ce888d35110c4ae6`. The public release records
`ba930fa8703cf5881da4c99479db42bc0888a097` as the release commit. The
relationship between those revisions and a verifiable build attestation remains
unresolved.
[Upstream release](https://github.com/makecindy/cindy/releases/tag/v0.1.153)

## Independent static review

The independent pass verified the installed wrapper, package provenance, desktop
registration and Secret Service integration. The recipe reads the Debian
filesystem contents without running maintainer scripts and preserves the bundled
runtime and native modules. The wrapper sets the GNOME Libsecret password store
and runs as the desktop user. The installed Chromium sandbox helper has
mode 0555. Actual renderer isolation and application authorization, including
the registered URL handlers, require further evidence. See the
[unpack and wrapper phases](../home/pkgs/cindy.nix#L103) and
[Secret Service configuration](../home/options/services/gnome-keyring.nix#L4).

The selected release is a binary redistribution. The recipe owns release
selection and Nix integration, while the upstream release owns Electron and
native-module compatibility. This pass did not establish source-to-binary
equivalence or review upstream authorization comprehensively.

## Sandbox and scanner evidence

The required worker ran from `~/tmp/audit-cindy-20261202` with Codex CLI
0.173.0, model gpt-6-sol, medium reasoning, using the following command.

```text
env -u CODEX_HOME /home/otakutyrant/.local/bin/codex-sandbox --no-nix-daemon exec 'Resume the defensive static audit of Cindy 0.1.153 global Debian release SHA-256 7b9e867639b76ce353ca0a9a2067389e8919c089f6f1cb4ce8d99e1b1466422f and installed store output /nix/store/px2cfq9agq5cvmhdm4fc9wk1p26zd4cw-cindy-0.1.153. Read existing audit.md, scanner.txt and package.nix as data. Focus on provenance evidence and defensive native/Electron dependency inventory and scanner coverage. Use safe read-only inspection and cached scanner databases where available. Do not run application, installer, or project code, reproduce vulnerabilities, create exploits or contact external services other than the model service for this run. Do not read credentials or unrelated private files. Keep inputs unchanged and use sandbox tmp for scratch. Return a sanitized report to stdout with exact scanner commands, versions, coverage, limitations and critical issues only.'
```

The first launch inherited a Codex state path without the required IPC
directory. Using the launcher's default state path resolved that issue. The
managed outer sandbox still mounted the state read-only, so the successful
invocation used the approved outer permission escalation. The installed
Bubblewrap launcher mounted the store read-only, isolated temporary and IPC
paths, mounted the dedicated workspace and normal Codex state read-write, and
shared the host network namespace. The prompt limited network use, while the
launcher did not enforce gateway-only egress. The Nix daemon was excluded. The
independent native Codex pass used the managed session's sandbox. No Kimi review
was attempted because available quota was unverified.

The worker exited 0. Static inspection found Electron 42.11.12, nine `.node`
files and ten `.so` or versioned `.so` files. Metadata identifies better-sqlite3
12.11.1, node-pty 1.1.0, sharp 0.35.3, and sherpa-onnx 1.13.8. The file count
includes native graphics, media, and inference libraries.

[Existing scanner evidence](cindy-package-2026-12-02-scanner.txt) covers 148 npm
components with Trivy 0.76.2 and zero critical matches. The direct scan produced
zero result sets. Electron/Chromium, native components, and the Nix closure were
outside the prior scanner coverage. The worker found no cached vulnerability
database in its sandbox. This continuation did not rerun the npm scan or
generate a CodeQL database. No packaged code was executed. The workspace is
retained for further review.

Completion still requires verifiable release/source correspondence and
appropriate advisory coverage for the remaining components. Application
authorization and actual renderer confinement remain unverified.
