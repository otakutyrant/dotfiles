# Audit worker report: package/clash-verge-rev 2.4.7

Date: 2026-11-17 UTC. Status: **critical-found; dependency coverage partial**.
Scope is exactly the named Nix output and its enabled NixOS declaration and
service integration. The trusted, user-owned dotfiles checkout was at
`a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`, with a clean working tree before
these two audit artifacts. The output identity is
`/nix/store/lzc6sna0pgc7zwm95kgj0imnx96pj3i0-clash-verge-rev-2.4.7`,
`sha256-vHYHpXOYGqAZTyz+sXX2qUIbqXI8BWg6x1OEX2PJ0u8=`; the parent session
independently computed this hash with `nix hash path`. The checkout `AGENTS.md`
and `flake.nix`/`flake.lock` were inspected as data first; no malicious control
content was found. Upstream code remains untrusted.

## Critical finding CVR-001: group-accessible root IPC starts caller-selected executable

**Severity: Critical. Confidence: High for the static code path and NixOS
configuration; no runtime exploit attempted.**

The local declaration at `nixos/modules/desktop.nix:184-189` enables
`serviceMode`, `tunMode`, and `autoStart`. The generated
`/nix/store/6xi5g0kw2ihzqy5khb0pcx7agl0fqjcj-unit-clash-verge.service/clash-verge.service`
runs `clash-verge-service` without `User=`, so systemd's default is root, and
sets `Group=users`. It retains `CAP_SYS_ADMIN`, `CAP_DAC_OVERRIDE`,
`CAP_SETUID`, `CAP_SETGID`, `CAP_NET_ADMIN`, and other capabilities. Nixpkgs'
[pinned module](https://github.com/NixOS/nixpkgs/blob/cd4ea8d57de16f4810bc5f14207bac45fbf19f67/nixos/modules/programs/clash-verge.nix)
confirms the default IPC group is `users` and this service configuration.

The installed service binary contains the patched IPC path
`/run/clash-verge-rev/service.sock`. Nixpkgs'
[service package](https://github.com/NixOS/nixpkgs/blob/cd4ea8d57de16f4810bc5f14207bac45fbf19f67/pkgs/by-name/cl/clash-verge-rev/service.nix)
builds upstream service commit `a486e7df6ac3d641014085f43bd08e99ff09b5a2`; its
[patch](https://github.com/NixOS/nixpkgs/blob/cd4ea8d57de16f4810bc5f14207bac45fbf19f67/pkgs/by-name/cl/clash-verge-rev/patch-service-directory.patch)
changes only the IPC directory mode and path. The
[service source](https://github.com/clash-verge-rev/clash-verge-service-ipc/blob/a486e7df6ac3d641014085f43bd08e99ff09b5a2/src/core/server.rs)
sets the IPC directory to mode `0770` after patching and the socket to mode
`0660`, allowing members of the configured `users` group to connect. Its
`StartClash` route accepts a caller supplied `ClashConfig`.
[Authentication](https://github.com/clash-verge-rev/clash-verge-service-ipc/blob/a486e7df6ac3d641014085f43bd08e99ff09b5a2/src/core/auth.rs)
checks only `X-IPC-Magic` against a constant embedded in both client and
service; it does not bind a request to the desktop user or a trusted executable.
The
[manager](https://github.com/clash-verge-rev/clash-verge-service-ipc/blob/a486e7df6ac3d641014085f43bd08e99ff09b5a2/src/core/manager.rs)
passes caller supplied `core_path` to
`tokio::process::Command::new(...).spawn()` without restricting it to the
packaged Mihomo binary. The constant itself is omitted from this report because
the evidence does not require publishing a working request secret.

**Prerequisites:** a local account in `users`, or code executing with that
group, while this service is running. Such a principal can read the bundled
client to recover the static header value, connect to the group socket, and ask
the root service to launch an executable it controls. The service's
`ProtectSystem`, syscall filter, and `NoNewPrivileges` constrain some operations
but do not change the root process identity or prevent `exec` of the
caller-selected path. This is a privilege boundary crossing with potential full
host compromise; it is not evidence of malicious upstream intent.

**Action:** disable `serviceMode` until the IPC boundary is fixed; use a narrow
dedicated service account and group, restrict the core path to the immutable Nix
store Mihomo executable, remove unnecessary capabilities, and use OS peer
credentials plus per-user authorization rather than a compiled constant.
Acceptance should verify that an ordinary `users` member cannot submit an
alternate executable, including with the known header, and that TUN works with
only required privileges. Do not test this on the live host by launching the
helper.

## Other inspection and limits

- Provenance: the
  [pinned package](https://github.com/NixOS/nixpkgs/blob/cd4ea8d57de16f4810bc5f14207bac45fbf19f67/pkgs/by-name/cl/clash-verge-rev/package.nix)
  fetches upstream tag `v2.4.7` with fixed source hash, builds the Tauri GUI
  from source, separately builds service IPC 2.1.3, links Mihomo 1.19.24 and geo
  data, and wraps the executables. The
  [unwrapped derivation](https://github.com/NixOS/nixpkgs/blob/cd4ea8d57de16f4810bc5f14207bac45fbf19f67/pkgs/by-name/cl/clash-verge-rev/unwrapped.nix)
  patches the GUI socket and runtime paths, removes a Mihomo Alpha UI option and
  bundled external binaries, and disables creation of updater artifacts. These
  source-to-installed changes were reviewed as data; a full byte-for-byte
  source/binary reproducibility comparison was unavailable.
- The installed output has a Tauri GUI binary, service IPC binary, Mihomo
  symlink, geo data links, desktop file, and wrappers. The NixOS module also
  creates a privileged GUI security wrapper with `CAP_NET_BIND_SERVICE`,
  `CAP_NET_RAW`, and `CAP_NET_ADMIN`; this broadens the impact of GUI
  compromise. The generated autostart desktop entry was outside this audit, as
  directed.
- The package has profile/subscription import, proxy, DNS, TUN, local
  controller, network download, deep-link, WebKit webview, and updater-related
  attack surfaces. Static artifact strings showed proxy-provider updates,
  subscription URL import, local HTTP, and updater code. This bounded review did
  not establish exploitability of those paths, network endpoint authentication,
  webview navigation/CSP safety, credential storage, or effective runtime DNS
  routing. No app, helper, service, installer, update hook, or upstream tooling
  was launched.
- Trivy 0.72.0 scanned the actual output. See
  [scanner evidence](clash-verge-rev-2026-11-17-scanner.txt) for exact command,
  time, DB date, result, and coverage. It detected zero language dependency
  files, so bundled Rust, JavaScript, Go, and WebKit dependency vulnerabilities
  remain **unscanned**. No clean dependency conclusion is claimed. Noncritical
  findings were skipped in aggregate; the scanner returned zero findings because
  it detected no supported dependency inventory.

The critical IPC path was reported to the user immediately. The user previously
authorized continuing the ordered queue after recording high-risk findings. No
source was edited, and no deployment or activation occurred.
