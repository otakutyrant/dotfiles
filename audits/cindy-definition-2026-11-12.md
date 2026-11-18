# Cindy package audit — 2026-11-12

## Scope and result

Reviewed only `cindy.nix` and the pinned v0.1.121 international Linux x64 Debian
release as untrusted data. This workspace is not a Git checkout. No local
`AGENTS.md` exists; the Debian control archive and bundled package manifests
contained no malicious instructions. No upstream application, installer, build,
or maintainer script was run. No confirmed malicious behavior or critical issue
was found in this limited static review. The scanner reported **47 noncritical
vulnerability matches in aggregate**; see `scanner-evidence.txt` for coverage
and limits.

## Provenance and packaging

- `cindy.nix` fetches `cindy-0.1.121-linux-x64-global.deb` from the
  `makecindy/cindy` v0.1.121 GitHub release. Its fixed hash is
  `sha256-t1ZmPD8w1s+KddTY6jgzaEJomlBLaC1ixt09a6AeBmM=`. The downloaded
  199,686,896-byte asset hashes to
  `b756663c3f30d6cf8a75d4d8ea38336842689a504b682d62c6dd3d6ba01e0663`, matching
  both that Nix hash and the GitHub release API asset digest. The release
  identifies commit `727afb1ad6902176e2ec55254154b900c489a998`; this verifies
  asset identity against the pin, not source-to-binary reproducibility or
  publisher trust.
- The Debian control archive contains only `control`: there are no Debian
  maintainer scripts. The data archive has no absolute or parent-traversal paths
  and one internal symlink (`usr/bin/cindy`). It ships a setuid `chrome-sandbox`
  file. The Nix unpack phase uses `--no-same-owner --no-same-permissions`; the
  extracted helper had mode 0755 in this review. The Nix store cannot provide
  this release's setuid helper as a privileged executable. Chromium sandbox
  availability therefore depends on the host's unprivileged user-namespace
  policy; runtime sandbox operation was not tested.
- The derivation copies the application and desktop assets, rewrites the desktop
  launcher, wraps `Cindy` with GNOME libsecret password-store selection and Nix
  library paths, then runs `autoPatchelf` while excluding bundled libvips. It
  does not invoke Debian control scripts or the bundled Linux installers. Build
  success and runtime library resolution were not tested because that would
  execute tooling on untrusted binaries outside the requested static scope.

## Authority and data paths

The desktop entry registers `cindy:` and `xdt-maker:` URL schemes. The package
gives the desktop agent normal user-level access to files, processes,
networking, and its user profile; it requests no system service, root install
step, or Nix-time secret. The wrapper selects libsecret; bundled main-process
code uses Electron `safeStorage` and checks trusted renderer events for the
inspected credential IPC handlers. Reviewed BrowserWindow configurations set
`sandbox: true`, `contextIsolation: true`, and `nodeIntegration: false`; the
separate browser-control runtime contains a conditional `--no-sandbox` option.
These static observations do not prove every window or spawned browser is
isolated.

Bundled resources contain user-install/update scripts and remote-file,
browser-control, plugin, SSH, and agent functionality. The installer scripts
describe user-owned versioned installs and CDN downloads, but the Nix derivation
does not run them. Application runtime may use network services and persist
credentials, databases, update state, and desktop integration under the user's
profile. The package definition neither confines those operations nor proves
that they occur without user action. No embedded private key or credential was
confirmed by the direct secret scan; that scan is pattern-based and cannot prove
absence.

## Limits

The main app is bundled/minified, and this was a targeted package and release
audit, not a full source-to-sink review. No build, application launch, sandbox
probe, network trace, updater transaction, or exploit validation was performed.
Trivy's direct filesystem scan identified zero language packages because
dependencies were packed in ASAR; a data-only SBOM built from bundled manifests
provided dependency matching. Scanner matches were not individually validated
for reachability. The scan's noncritical findings are reported only as an
aggregate per the requested reporting scope.
