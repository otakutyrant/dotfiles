# Audit worker report: home/pkgs/wkeys.nix

Status: completed static audit on 2026-11-20; no critical finding identified
within this scope.

## Identity and scope

- Trusted dotfiles checkout (user declared trusted); definition SHA256
  e0e71480f1871f5b6a02e1362815517c8624b726b266dd2a38cd1a3cf19bd50e, verified
  locally.
- Version 0.1.2-unstable-2026-02-16; upstream ptazithos/wkeys revision
  13ceae730f2433f3ac398224dafa539ae55d3f54, verified in a dedicated checkout
  under ~/tmp.
- Upstream owner was not declared trusted. No upstream code was executed during
  this review. Before source analysis, the revision tree was inspected and its
  Cargo manifests, flake, and GitHub workflow were read as data. No AGENTS.md
  was present; no malicious control file was found.
- Reviewed the local derivation, upstream Rust application and applet code,
  Cargo.lock, build and install controls, runtime filesystem and IPC access,
  Wayland permissions, and update surfaces. The local derivation builds only
  Cargo package wkeys; doCheck is false. It pins the GitHub source and Cargo
  vendor hashes and has no explicit update hook or post-install command.

## High advisory matches

1. **RUSTSEC-2026-0194, quick-xml 0.37.5, CVSS 7.5 (High).** Duplicate-attribute
   checking can consume quadratic CPU on crafted XML. The lockfile path is wkeys
   -> wayland-client or wayland-protocols-misc -> wayland-scanner -> quick-xml.
   The reviewed wkeys runtime does not parse XML; the identified input is
   Wayland protocol XML during build. Exploitation here would require
   attacker-controlled protocol XML entering the pinned build inputs. Upgrade to
   quick-xml 0.41.0 or newer when the dependency graph permits.
2. **RUSTSEC-2026-0195, quick-xml 0.37.5, CVSS 7.5 (High).** NsReader can
   allocate excessive memory on crafted namespace declarations. The same
   build-time dependency path and input prerequisite apply. No runtime NsReader
   use was found in wkeys. Upgrade to quick-xml 0.41.0 or newer when the
   dependency graph permits.

These are inherited advisory severities. They are not evidence of a remotely
reachable wkeys runtime vulnerability.

## Runtime and packaging assessment

- wkeys connects to the current Wayland compositor and requests the
  virtual-keyboard protocol. If the compositor grants it, the process can inject
  keystrokes into that user session; this is the intended high-impact
  capability. No direct /dev/uinput or privileged service access was found.
- The app reads optional layout and CSS from XDG config or user-supplied paths.
  It creates a temporary keymap file in XDG_RUNTIME_DIR when set, falling back
  to the normal temporary directory. It writes a Unix socket at
  /tmp/net.pithos.wkeys; the listener accepts a close message and reads each
  connection to EOF without a size or time bound. This creates local
  denial-of-service and stale-socket exposure, but no critical exploit was
  established. Other lower-severity source and scanner observations were skipped
  in aggregate under the audit policy.
- The main app does not spawn commands or make direct network requests. The
  separate COSMIC applet spawns wkeys but is excluded by cargoBuildFlags.
  Upstream CI runs Cargo builds after system package installation; it is not
  part of the local derivation. No release binary was supplied for
  source-to-binary comparison.

## Scanner and limits

- OSV-Scanner 2.7.0 scanned the actual 715-package Cargo.lock online at
  2026-11-20 18:57 UTC. Exit 1 indicates advisory matches. See
  scanner-evidence.txt and scanner-raw.json for exact command, counts, and raw
  result.
- The lockfile covers both workspace members; scanner matches outside the built
  wkeys dependency closure should not be treated as installed runtime
  components. Static review did not build or execute the package, test
  compositor behavior, or independently compare a release artifact. Native GTK
  and Nixpkgs dependency CVEs were outside this Cargo.lock scan.

Next step: retain this report and evidence in the audit ledger, and address the
inherited high-score quick-xml advisories when updating the pinned source and
dependency lock. No source code was modified.

## Review process

The worker used the supplied sandbox; its outer launcher invocation, mounts, and
network policy were not visible from this checkout, so this report makes no
independent isolation claim. CodeQL was not run in this bounded
single-definition audit. No build, runtime test, or exploit attempt was
performed. At handoff, git status showed only audit-worker-report.md,
scanner-evidence.txt, and scanner-raw.json as untracked; source files remained
unchanged.
