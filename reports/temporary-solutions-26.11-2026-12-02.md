# NixOS 26.11 temporary-solution inventory — 2026-12-02, supplemented 2026-12-10

This is a source inventory, not an upstream submission or a claim that a patch
will be accepted. It covers the current flake, `home/`, `nixos/`, and `lib/`
declarations. No upstream issue, pull request, or package was modified.

The 2026-12-10 supplement scans every tracked source comment (`#`, `--`, `//`)
and classifies the comments that justify local code by an upstream limitation,
bug, missing option, or release lag. Upstream status was not re-verified online
during that scan; check each destination before filing.

## A. Upstream application and project fixes

| Local location                                                                  | Comment or limitation                                                                           | Local workaround                                                                   | Upstream action and removal condition                                                                                                |
| ------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| `lib/wrap-with-fcitx-qt.nix:16`                                                 | Sway does not implement the Wayland text-input protocol used by Qt.                             | Wrap selected Qt applications with Fcitx's Qt module; rewrite WPS desktop entries. | Verify current Sway/Qt support. If still missing, upstream Sway or Qt. Remove the wrapper when native text input works.              |
| `nixos/files/greetd/regreet-layout.patch`, `nixos/modules/desktop.nix:25`       | ReGreet styles widgets but cannot move them.                                                    | Patch the GTK layout into one left column; authentication is untouched.            | ReGreet layout option. Remove when upstream provides an option that reproduces the arrangement.                                      |
| `home/pkgs/nwg-notifications.nix:25`, `home/pkgs/nwg-notifications-popup.patch` | Upstream limits titles to one line, and GTK themes wash out action labels.                      | Render three summary lines; adjust button frame and contrast CSS.                  | Split into a configurable summary-line count and a theme fix. Remove at an equivalent release or configuration.                      |
| `home/pkgs/wdotool.nix:10`                                                      | The upstream flake at this revision has a workspace-version parsing bug.                        | Package the same locked source directly with `buildRustPackage`.                   | Fix workspace-version parsing upstream. Remove the local recipe after nixpkgs packaging lands.                                       |
| `home/files/bin/page:3`                                                         | The pager starts before piped stdin is fully collected.                                         | Collect stdin once, then forward it to the real `page`.                            | Upstream `page` should read stdin before entering its UI. Remove the wrapper.                                                        |
| `home/files/libexec/screenshot_delay.nu:5`                                      | WaySip picks the first matching rectangle, and floating windows can overlap tiled ones.         | Enumerate floating windows before tiled windows.                                   | WaySip should prefer the focused or floating window, or accept an explicit region list. Remove the ordering workaround.              |
| `home/pkgs/omasend.nix:57`, `home/pkgs/omasend-disable-updater.patch`           | There is no way to disable release polling or in-app replacement for an immutable installation. | Patch out the update UI and service startup.                                       | Add a build-time flag or environment variable that disables updates. Remove the patch.                                               |
| `home/pkgs/omasend.nix:90`                                                      | NSH expects a checkout-shaped tree and writes into the vendor copy.                             | Symlink crates and Cargo files, copy the CLI, and merge vendor crates.             | Upstream NSH and Omasend should support out-of-tree immutable builds. Remove the preBuild scaffolding.                               |
| `home/options/programs/herdr.nix:11`, `home/options/programs/herdr.nix:73`      | Kimi support exists only in a fork; the upstream v0.5.28 release lacks it.                      | Pin the user-owned fork and build `usagebar` from that checkout.                   | Merge the pending `senna-lang/herdr-agent-usage` PR, then cut a release. Remove the fork pin.                                        |
| `home/files/herdr/config.toml:4`                                                | Herdr uses the server's inherited `SHELL`, which can be Bash.                                   | Set `default_shell` to Nushell.                                                    | Herdr should resolve the account's login shell. Remove the setting.                                                                  |
| `home/files/herdr/usagebar-config.toml:5`                                       | Agent Usage reads the legacy `~/.codex` account without an explicit profile.                    | Declare an explicit profile using `CODEX_HOME`.                                    | Honor `CODEX_HOME` or the XDG location by default. Remove the profile.                                                               |
| `home/options/programs/kimi.nix:33`                                             | Herdr's `kimi --version` probe can open an authentication prompt.                               | Resolve the probe to the packaged binary during activation.                        | Herdr should make version probing non-interactive and non-authenticating. Remove the activation step.                                |
| `home/files/libexec/nvidia-settings.nu:3`                                       | NVIDIA Settings hardcodes `~/.nvidia-settings-rc`.                                              | Wrapper passes an explicit `--config` path under XDG config.                       | Add XDG support upstream. Remove the wrapper when the packaged binary behaves correctly.                                             |
| `home/files/config/nvim/lua/plugins/lspconfig.lua:108`                          | `cssls` cannot handle Tailwind's `@theme` well.                                                 | Leave the CSS server disabled and use the Tailwind server.                         | Report to `vscode-css-languageservice` with a minimal reproducer. Re-enable CSS when fixed.                                          |
| `home/options/services/swayidle.nix:7`                                          | Ironbar can keep invalid Wayland surfaces after resume.                                         | Restart Ironbar two seconds after resume.                                          | Fix the Ironbar surfaces upstream, then remove the restart.                                                                          |
| `home/options/programs/kitty.nix:22`                                            | The `alt+bar` mapping does not work in kitty.                                                   | Keep the literal bar-character mapping.                                            | Fix kitty's keybinding parser. Restore `alt+bar` when fixed.                                                                         |
| `home/options/programs/grok.nix:21`                                             | Grok Build defaults to `~/.grok`.                                                               | Set `GROK_HOME` to an XDG configuration path.                                      | Add XDG configuration support upstream. Remove the variable.                                                                         |
| `home/modules/gui-clients.nix:46`, `home/options/env.nix:68`                    | WeChat's FHS sandbox cannot discover the Nix-store cursor theme.                                | Set `XCURSOR_PATH`, `XCURSOR_THEME`, and `XCURSOR_SIZE` in the wrapper.            | Set cursor environment generically in the nixpkgs FHS wrapper, or fix the application packaging. Remove the extra wrapper arguments. |
| `home/options/xdg.nix:15`                                                       | rqbit 9 removed the CLI option for submitting a download to a running server.                   | Bridge magnet links to rqbit's HTTP API.                                           | Restore a submit CLI or document a supported API upstream. Remove the bridge.                                                        |

## B. Package, version, and packaging workarounds

| Local location                                                                                                                                                    | Comment or limitation                                                                        | Local workaround                                                             | Upstream action and removal condition                                                                                              |
| ----------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| `home/modules/gui-clients.nix:10`                                                                                                                                 | The pinned nixpkgs `wayshot` lacks the released BGR888 stride fix and Nushell completion.    | Pin 1.7.1 and install the Nushell completion in `postInstall`.               | Update nixpkgs to 1.7.1 or newer and package the completion. Remove the override.                                                  |
| `home/options/programs/codex.nix:9`                                                                                                                               | Upstream 0.173.0 is newer than the pinned unstable recipe's 0.172.0.                         | Local source and Cargo hash override while retaining nixpkgs build patches.  | Update nixpkgs `codex`. Remove the override when the pinned package supplies 0.173.0 or newer.                                     |
| `home/options/programs/nushell/default.nix:76`                                                                                                                    | This nixpkgs revision marks the `dbus`, `net`, and `units` Nushell plugins as broken.        | Omit those plugins from the profile.                                         | Unbreak the plugin packages in nixpkgs, then restore them.                                                                         |
| `home/options/programs/mpv.nix:15`                                                                                                                                | mpv's libass is not built with libunibreak, so long Chinese subtitle lines wrap poorly.      | Override libass for this mpv package with `--enable-libunibreak`.            | Enable libunibreak in nixpkgs libass or expose the build option. Remove the override.                                              |
| `home/pkgs/kimi-code.nix:17`, `home/modules/development.nix:57`                                                                                                   | Kimi targets pnpm 10 and Node.js 24.15, while the package set defaults to pnpm 12.           | Pin pnpm 10, Node 24, and override pnpm's slim runtime argument.             | Add pnpm 12 compatibility upstream and clear the nixpkgs pnpm warning. Remove the pins when supported.                             |
| `home/modules/development.nix:26`                                                                                                                                 | The ChatGPT GUI can lack the shell's `CODEX_HOME`.                                           | Inject `CODEX_HOME` and `CODEX_ELECTRON_USER_DATA_PATH` in `postFixup`.      | Make the nixpkgs ChatGPT wrapper honor `CODEX_HOME` or XDG. Remove the wrapper injection.                                          |
| `home/pkgs/blobmoji.nix:11`, `home/pkgs/waysip.nix:10`, `home/pkgs/wkeys.nix:11`, `home/pkgs/nmrs.nix:17`, `home/pkgs/oximedia.nix:7`, `home/pkgs/wdotool.nix:10` | The pinned nixpkgs release does not package these applications.                              | Maintain local recipes pinned to upstream revisions.                         | Submit nixpkgs packages or RFPs. `wdotool`, `waysip`, and `wkeys` are the most generally useful. Remove each recipe when packaged. |
| `flake.nix:12`, `flake.nix:67`                                                                                                                                    | Zhongdou Sans is not packaged in nixpkgs.                                                    | Build the external user-owned flake input; the local recipe remains dormant. | Package the font in nixpkgs only after confirming redistribution terms and a stable release.                                       |
| `home/pkgs/omasend-nsh.nix:29`                                                                                                                                    | The upstream workspace's release LTO is expensive for this bundling-only CLI.                | Build the CLI in debug mode.                                                 | Make release LTO optional or fix the build upstream. Remove the debug build.                                                       |
| `home/pkgs/sarasa-fixed-sc.nix:7`                                                                                                                                 | nixpkgs `sarasa-gothic` ships TTC collections containing every family, language, and weight. | Extract the Simplified-Chinese Fixed regular face locally.                   | Expose individual faces or split outputs in nixpkgs. Remove the extraction helper.                                                 |

## C. Home Manager and NixOS module gaps

| Local location                                                                                | Comment or limitation                                                                                                                                                | Local workaround                                                                  | Upstream action and removal condition                                                                             |
| --------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| `home/modules/home-manager.nix:10`                                                            | The reason `programs.home-manager.enable = true` does not work well is unknown.                                                                                      | Install `pkgs.home-manager` explicitly.                                           | Diagnose first; this is an unexplained permanent workaround. Then fix or document it in Home Manager.             |
| `home/options/programs/nushell/default.nix:9`, `home/options/programs/nushell/default.nix:28` | Home Manager injects POSIX shell fragments such as `${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}` into a Nushell environment, which Nushell stores literally and breaks Neovim. | Remove `XDG_DATA_DIRS` from the generated environment and supply it separately.   | Make the Home Manager Nushell module emit a Nushell-native value. Remove the filtering.                           |
| `home/options/programs/nushell/extra-env.nu:18`                                               | Home Manager's ssh-agent service sets `SSH_AUTH_SOCK` only for POSIX shells.                                                                                         | Point Nushell at `$XDG_RUNTIME_DIR/ssh-agent` itself.                             | Set the variable for every supported shell in Home Manager. Remove the fallback.                                  |
| `home/options/programs/npm.nix:16`                                                            | Home Manager's XDG npm path keeps the leading slash after removing `$HOME`, producing a double slash.                                                                | Force `NPM_CONFIG_USERCONFIG` to a normalized path.                               | Normalize the path in the Home Manager npm module. Remove the override.                                           |
| `home/options/programs/default.nix:68`                                                        | Anki's module owns `prefs21.db` through `home.file`, so the module cannot set `force` on that target.                                                                | Set `force` through the same `home.file` option.                                  | Expose ownership or `force` in the Home Manager Anki module. Remove the workaround.                               |
| `home/options/programs/neovim.nix:16`                                                         | Fixed Nix store mtimes can make stale Lua bytecode appear current.                                                                                                   | Clear compiled Lua entries during activation while keeping the cache directory.   | Invalidate bytecode properly in Home Manager or Neovim. Remove the activation cleanup.                            |
| `home/options/services/localsend.nix:10`                                                      | LocalSend's mutable JSON state cannot be merged through Home Manager.                                                                                                | Run a Nushell merge for the one policy-controlled preference.                     | Add environment or CLI configuration to LocalSend, or a merge mechanism to Home Manager. Remove the merge script. |
| `home/options/xdg.nix:125`                                                                    | GTK keeps an older `mimeinfo.cache` after `xdg.dataFile` links are created.                                                                                          | Run `update-desktop-database` after `linkGeneration`.                             | Have Home Manager refresh the per-user desktop database after linking. Remove the activation step.                |
| `home/options/xdg.nix:134`                                                                    | Rime stores static configuration beside generated databases.                                                                                                         | Force only the static custom files so user dictionaries survive.                  | Add a supported split configuration to Rime or Home Manager. Remove the selective `force`.                        |
| `home/configuration.nix:21`                                                                   | `home.preferXdgDirectories` only affects modules that explicitly read it and exports no XDG variables.                                                               | Set `home.preferXdgDirectories` and export XDG variables separately in `env.nix`. | Improve Home Manager documentation or add a global XDG mode. This remains part of the XDG campaign.               |
| `nixos/options/env.nix:4`                                                                     | `environment.variables` does not reach launcher services; the PAM environment must supply the values early.                                                          | Use `environment.sessionVariables` with the shared session environment.           | Improve NixOS documentation or provide a session-wide option. Likely not a quick fix.                             |
| `nixos/modules/desktop.nix:214`                                                               | NixOS defaults the Sway portal configuration to GTK only.                                                                                                            | Force `wlr` before `gtk` for Sway.                                                | Default to the wlroots portal for wlroots compositors. Remove the override.                                       |
| `nixos/modules/development.nix:27`                                                            | NixOS's `ensureDBOwnership` only handles the role's same-name database.                                                                                              | Repair ownership of the two custom project databases in `postStart`.              | Extend the NixOS PostgreSQL module to own multiple databases. Remove the `postStart` commands.                    |
| `home/options/programs/nushell/extra-env.nu:6`                                                | Prisma's downloaded schema engine is unreliable on NixOS.                                                                                                            | Point `PRISMA_SCHEMA_ENGINE_BINARY` at the packaged engine.                       | Fix Prisma engine discovery on NixOS or document the packaged binary. Remove the override.                        |
| `home/options/env.nix:73`                                                                     | Cargo, Rustup, Go, and other tools still default to top-level dotdirs.                                                                                               | Export `CARGO_HOME`, `GOPATH`, `GOMODCACHE`, and related variables.               | Long-standing upstream XDG requests for each tool. Remove variables as tools adopt XDG defaults.                  |

## D. Local choices, backports, and resolved items

### Local integration choices

- `home/files/config/sway/config:186` — returning to ReGreet while preserving
  the session would need custom session switching or a different display
  manager. `swaylock` is the deliberate trade-off; no upstream request.
- `home/options/programs/default.nix:53` — OBS is forced through XWayland
  because OBS 32.1.2 crashes in its Wayland keyboard modifier handler under
  Sway, including in Safe Mode. A generic upstream report needs an isolated
  reproducer first.
- `home/options/programs/default.nix:6` — Anki and other Qt applications are
  wrapped for Fcitx on this Sway session. This is local integration; the
  `wrap-with-fcitx-qt` limitation is tracked in section A.
- `home/options/services/rqbit.nix:21` — Clash's fake-IP DNS maps the default
  DHT bootstrap hostnames into `198.18.0.0/16`. Using real IPv4 addresses and
  binding to the physical Wi-Fi interface is a local network policy.
- `home/files/libexec/image_resize_daemon.nu:4` — watching only the top level of
  the home directory and skipping subdirectories is intentional.
- `home/options/programs/kitty.nix:8` — sending `Ctrl+V` to terminal
  applications instead of pasting into neo-tree is a personal editor choice.
- `nixos/options/nvidia.nix` — contains only NixOS driver options and follows
  the release's stable driver branch; it is not a pinned-driver package shim.
  `nixos/files/nvidia/50-limit-free-buffer-pool-in-wayland-compositors.json` is
  a hardware behavior configuration, not a package patch.
- The Zhongdou Sans flake remains an external, user-owned font source. Its local
  `home/pkgs/zhongdou-sans.nix` recipe is dormant. Packaging the font in nixpkgs
  is optional; first confirm redistribution terms and a stable release.
- Kimi Code, Codex, Grok Build, and OpenCode intentionally use the pinned
  unstable package set or its recipe to stay current. These selections are
  visible at their owning modules and in `flake.nix`; there is no separate
  unstable-only module tree to remove. Kimi's local recipe remains necessary
  because it builds its native CLI from upstream source.

### Backports and already-resolved items

- `nixos/options/bluetooth.nix` backports an **already upstream** Linux `btusb`
  device entry for RTL8821CE `13d3:3558`. There is no new upstream code to
  submit. Remove the patch after the selected stable kernel contains that commit
  and Bluetooth firmware loading is verified.
- The local Clipcat patch/package shim, local nufmt, Photocraft, Wayshot, and
  wl-clipboard-rs package recipes, the old Sway unstable alias, and the Hadolint
  pin are absent from the current declarations. Keep their audit history in the
  inventory; no upstream submission is needed for a workaround that is no longer
  selected.
- `home/options/programs/grok.nix` no longer overrides `grok-build`. It selects
  the locked `nixpkgs-unstable` package, currently 1.0.92. The 1.0.98 binary pin
  is retired; its audit history stays in the inventory.

## Suggested first batch

1. **Home Manager fixes** — Nushell `XDG_DATA_DIRS`, Nushell `SSH_AUTH_SOCK`,
   npm double slash, and Anki `force`. One upstream repository, high confidence,
   and it removes several comments.
2. **`nwg-notifications`** — configurable summary lines and a theming fix;
   removes the local patch.
3. **`page` stdin race** — small upstream fix; removes the wrapper entirely.
4. **`wdotool` workspace-version bug** — small upstream fix; unlocks nixpkgs
   packaging.
5. **nixpkgs version bumps** — wayshot, codex, Nushell plugins, and `libass`
   libunibreak. Grok Build now follows the locked `nixpkgs-unstable` package.
6. **Herdr and Kimi** — finish the pending PR, make `--version` non-interactive,
   honor the account shell, and honor `CODEX_HOME`.
7. **Sway text-input-v3** — investigate first. If Sway still lacks it, this is
   the largest structural win because it removes `wrap-with-fcitx-qt.nix` and
   the WPS desktop rewrites.
