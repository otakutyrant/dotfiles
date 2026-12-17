# NixOS 26.11 temporary-solution inventory — 2026-12-02, supplemented 2026-12-11

This report covers workarounds in the flake, `home/`, `nixos/`, and `lib/`
declarations. The elimination queue tracks local removals, upstream submissions,
packaging, and release blockers.

The 2026-12-10 supplement scans every tracked source comment (`#`, `--`, `//`)
and classifies the comments that justify local code by an upstream limitation,
bug, missing option, or release lag. Other upstream status was not re-verified
online during that scan.

## A. Upstream application and project fixes

| Local location                                                                  | Comment or limitation                                                                           | Local workaround                                                                       | Upstream action and removal condition                                                                                                                                                   |
| ------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `nixos/files/greetd/regreet-layout.patch`, `nixos/modules/desktop.nix:25`       | ReGreet styles widgets but cannot move them.                                                    | Patch the GTK layout into one left column; authentication is untouched.                | ReGreet layout option. Remove when upstream provides an option that reproduces the arrangement.                                                                                         |
| `home/pkgs/nwg-notifications.nix:25`, `home/pkgs/nwg-notifications-popup.patch` | Upstream limits titles to one line, and GTK themes wash out action labels.                      | Render three summary lines; adjust button frame and contrast CSS.                      | Split into a configurable summary-line count and a theme fix. Remove at an equivalent release or configuration.                                                                         |
| `home/pkgs/wdotool.nix:10`                                                      | The upstream flake at this revision has a workspace-version parsing bug.                        | Package the same locked source directly with `buildRustPackage`.                       | Fix workspace-version parsing upstream. Remove the local recipe after nixpkgs packaging lands.                                                                                          |
| `home/files/libexec/screenshot_delay.nu:5`                                      | WaySip picks the first matching rectangle, and floating windows can overlap tiled ones.         | Enumerate floating windows before tiled windows.                                       | WaySip should prefer the focused or floating window, or accept an explicit region list. Remove the ordering workaround.                                                                 |
| `home/pkgs/omasend.nix:57`, `home/pkgs/omasend-disable-updater.patch`           | There is no way to disable release polling or in-app replacement for an immutable installation. | Patch out the update UI and service startup.                                           | Add a build-time flag or environment variable that disables updates. Remove the patch.                                                                                                  |
| `home/pkgs/omasend.nix:90`                                                      | NSH expects a checkout-shaped tree and writes into the vendor copy.                             | Symlink crates and Cargo files, copy the CLI, and merge vendor crates.                 | Upstream NSH and Omasend should support out-of-tree immutable builds. Remove the preBuild scaffolding.                                                                                  |
| `home/files/herdr/config.toml:4`                                                | Herdr uses the server's inherited `SHELL`, which can be Bash.                                   | Set `default_shell` to Nushell.                                                        | Herdr should resolve the account's login shell. Remove the setting.                                                                                                                     |
| `home/files/herdr/usagebar-config.toml:5`                                       | Agent Usage reads the legacy `~/.codex` account without an explicit profile.                    | Declare an explicit profile using `CODEX_HOME`.                                        | Honor `CODEX_HOME` or the XDG location by default. Remove the profile.                                                                                                                  |
| `home/options/programs/kimi.nix:33`                                             | Herdr's `kimi --version` probe can open an authentication prompt.                               | Resolve the probe to the packaged binary during activation.                            | Herdr should make version probing non-interactive and non-authenticating. Remove the activation step.                                                                                   |
| `home/files/libexec/nvidia-settings.nu:3`                                       | NVIDIA Settings hardcodes `~/.nvidia-settings-rc`.                                              | Wrapper passes an explicit `--config` path under XDG config.                           | Add XDG support upstream. Remove the wrapper when the packaged binary behaves correctly.                                                                                                |
| `home/files/config/nvim/lua/plugins/lspconfig.lua:108`                          | `cssls` cannot handle Tailwind's `@theme` well.                                                 | Leave the CSS server disabled and use the Tailwind server.                             | Report to `vscode-css-languageservice` with a minimal reproducer. Re-enable CSS when fixed.                                                                                             |
| `home/options/programs/kitty.nix:22`                                            | The `alt+bar` mapping does not work in kitty.                                                   | Keep the literal bar-character mapping.                                                | Fix kitty's keybinding parser. Restore `alt+bar` when fixed.                                                                                                                            |
| `home/modules/gui-clients.nix:46`, `home/options/env.nix:68`                    | WeChat's FHS sandbox cannot discover the Nix-store cursor theme.                                | Set `XCURSOR_PATH`, `XCURSOR_THEME`, and `XCURSOR_SIZE` in the wrapper.                | Set cursor environment generically in the nixpkgs FHS wrapper, or fix the application packaging. Remove the extra wrapper arguments.                                                    |
| `home/options/xdg.nix:15`                                                       | rqbit 9 removed the CLI option for submitting a download to a running server.                   | Bridge magnet links to rqbit's HTTP API.                                               | Restore a submit CLI or document a supported API upstream. Remove the bridge.                                                                                                           |
| `flake.nix`, `home/pkgs/localsend-tray-contrast.patch`                          | LocalSend’s white tray glyph disappears on light panels.                                        | Backport the bundled colored tray icon for the desktop package and background service. | [LocalSend PR #3879](https://github.com/localsend/localsend/pull/3879) is open. Recheck after upstream review and remove the backport once the pinned nixpkgs package includes the fix. |

## B. Package, version, and packaging workarounds

| Local location                                                                                                                                                    | Comment or limitation                                                                     | Local workaround                                                             | Upstream action and removal condition                                                                                              |
| ----------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| `home/modules/gui-clients.nix:10`                                                                                                                                 | The pinned nixpkgs `wayshot` lacks the released BGR888 stride fix and Nushell completion. | Pin 1.7.1 and install the Nushell completion in `postInstall`.               | When https://github.com/NixOS/nixpkgs/pull/600200 is merged and nixpkg-unstable or 26.11 distribute it, remove the override.       |
| `home/options/programs/mpv.nix:15`                                                                                                                                | mpv's libass is not built with libunibreak, so long Chinese subtitle lines wrap poorly.   | Override libass for this mpv package with `--enable-libunibreak`.            | Enable libunibreak in nixpkgs libass or expose the build option. Remove the override.                                              |
| `home/pkgs/blobmoji.nix:11`, `home/pkgs/waysip.nix:10`, `home/pkgs/wkeys.nix:11`, `home/pkgs/nmrs.nix:17`, `home/pkgs/oximedia.nix:7`, `home/pkgs/wdotool.nix:10` | The pinned nixpkgs release does not package these applications.                           | Maintain local recipes pinned to upstream revisions.                         | Submit nixpkgs packages or RFPs. `wdotool`, `waysip`, and `wkeys` are the most generally useful. Remove each recipe when packaged. |
| `flake.nix:12`, `flake.nix:67`                                                                                                                                    | Zhongdou Sans is not packaged in nixpkgs.                                                 | Build the external user-owned flake input; the local recipe remains dormant. | Package the font in nixpkgs only after confirming redistribution terms and a stable release.                                       |
| `home/pkgs/omasend-nsh.nix:29`                                                                                                                                    | The upstream workspace's release LTO is expensive for this bundling-only CLI.             | Build the CLI in debug mode.                                                 | Make release LTO optional or fix the build upstream. Remove the debug build.                                                       |

## C. Home Manager and NixOS module gaps

| Local location                                 | Comment or limitation                                                                                       | Local workaround                                                                  | Upstream action and removal condition                                                                             |
| ---------------------------------------------- | ----------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| `home/modules/home-manager.nix:10`             | The reason `programs.home-manager.enable = true` does not work well is unknown.                             | Install `pkgs.home-manager` explicitly.                                           | Diagnose first; this is an unexplained permanent workaround. Then fix or document it in Home Manager.             |
| `home/options/programs/neovim.nix:16`          | Fixed Nix store mtimes can make stale Lua bytecode appear current.                                          | Clear compiled Lua entries during activation while keeping the cache directory.   | Invalidate bytecode properly in Home Manager or Neovim. Remove the activation cleanup.                            |
| `home/options/services/localsend.nix:10`       | LocalSend's mutable JSON state cannot be merged through Home Manager.                                       | Run a Nushell merge for the one policy-controlled preference.                     | Add environment or CLI configuration to LocalSend, or a merge mechanism to Home Manager. Remove the merge script. |
| `home/options/xdg.nix:125`                     | GTK keeps an older `mimeinfo.cache` after `xdg.dataFile` links are created.                                 | Run `update-desktop-database` after `linkGeneration`.                             | Have Home Manager refresh the per-user desktop database after linking. Remove the activation step.                |
| `home/options/xdg.nix:134`                     | Rime stores static configuration beside generated databases.                                                | Force only the static custom files so user dictionaries survive.                  | Add a supported split configuration to Rime or Home Manager. Remove the selective `force`.                        |
| `home/configuration.nix:21`                    | `home.preferXdgDirectories` only affects modules that explicitly read it and exports no XDG variables.      | Set `home.preferXdgDirectories` and export XDG variables separately in `env.nix`. | Improve Home Manager documentation or add a global XDG mode. This remains part of the XDG campaign.               |
| `nixos/options/env.nix:4`                      | `environment.variables` does not reach launcher services; the PAM environment must supply the values early. | Use `environment.sessionVariables` with the shared session environment.           | Improve NixOS documentation or provide a session-wide option. Likely not a quick fix.                             |
| `nixos/modules/desktop.nix:214`                | NixOS defaults the Sway portal configuration to GTK only.                                                   | Force `wlr` before `gtk` for Sway.                                                | Default to the wlroots portal for wlroots compositors. Remove the override.                                       |
| `nixos/modules/development.nix:27`             | NixOS's `ensureDBOwnership` only handles the role's same-name database.                                     | Repair ownership of the two custom project databases in `postStart`.              | Extend the NixOS PostgreSQL module to own multiple databases. Remove the `postStart` commands.                    |
| `home/options/programs/nushell/extra-env.nu:6` | Prisma's downloaded schema engine is unreliable on NixOS.                                                   | Point `PRISMA_SCHEMA_ENGINE_BINARY` at the packaged engine.                       | Fix Prisma engine discovery on NixOS or document the packaged binary. Remove the override.                        |
| `home/options/env.nix:73`                      | Cargo, Rustup, Go, and other tools still default to top-level dotdirs.                                      | Export `CARGO_HOME`, `GOPATH`, `GOMODCACHE`, and related variables.               | Long-standing upstream XDG requests for each tool. Remove variables as tools adopt XDG defaults.                  |

## D. Local choices, backports, and resolved items

### Local integration choices

- `home/files/config/sway/config:186` — returning to ReGreet while preserving
  the session would need custom session switching or a different display
  manager. `swaylock` is the deliberate trade-off; no upstream request.
- [OBS Studio](../home/options/programs/default.nix#L5) uses
  `QT_QPA_PLATFORM=xcb` to run through XWayland. OBS 32.1.2 crashes in its
  Wayland keyboard modifier handler under Sway, including in Safe Mode. Remove
  the override after OBS passes keyboard input testing on Sway with its native
  Wayland backend.
- [WPS Office](../home/modules/gui-clients.nix#L32) 12.1.2.29183 ships without a
  native Wayland backend. On Sway it runs through XWayland and needs an explicit
  Qt input module to reach Fcitx5. In independent mode (`prome_independ`), both
  `QT_IM_MODULE=fcitx` and `QT_IM_MODULE=ibus` with `IBUS_USE_PORTAL=1` let Rime
  commit Chinese text. The local Writer menu entries use the IBus route.
  Integrated mode can stop accepting input method events after focus changes.
  When WPS ships native Wayland text input, retest with `QT_IM_MODULE` unset.
  Retest focus changes in integrated mode before restoring that mode.
  [Fcitx 5 setup for Sway](https://fcitx-im.org/wiki/Using_Fcitx_5_on_Wayland#Sway)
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
- Kimi Code, Codex, and OpenCode intentionally use the pinned unstable package
  set or its recipe to stay current. These selections are visible at their
  owning modules and in `flake.nix`; there is no separate unstable-only module
  tree to remove. Kimi's local recipe remains necessary because it builds its
  native CLI from upstream source.

### Ironbar resume investigation

- Ironbar 0.19.1 has a local output-pairing patch. During a traced S3 resume,
  Sway restored DP-1, DP-2, and DP-3. Ironbar kept its PID, but all three old
  panel surfaces closed and no new output-bound panel surfaces were requested.
  GDK announced the replacement monitors before the client handled the old
  outputs' Wayland removal events. The patch preserves a pending GDK monitor
  through that removal while still sending the disconnect event. Three patched
  S3 suspend and unlock cycles passed with the hook disabled. All three panels
  returned and responded, with the same Ironbar PID and start time and zero
  restarts. The restart hook was removed. Keep the patch until the selected
  upstream release handles the same ordering. The private captures are in
  `/tmp/dotfiles-ironbar-resume-trace.5TLvj4` and
  `/tmp/dotfiles-ironbar-resume-patched.Auhjfo`.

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

## Elimination queue

The order is a rough estimate from the reported symptoms and proposed fixes. Run
at most two sandboxed workers concurrently, using different agents on different
tasks. Mark a task abandoned and skip it on subsequent passes when upstream
policy or a maintainer decision rules out the proposed change. Record the
evidence and retain the entry for reference. Review pending pull requests first.
After merge, check the applicable package channel or flake input, update the
dotfiles pin if needed, verify the behavior, and remove the workaround and its
entries. Keep independently verifiable workarounds separate even when they
concern the same package.

On 2026-12-17, public GitHub status checks confirmed that the Wayshot, libass,
wdotool fix and packaging, nmrs-gui, NVIDIA Settings, nwg-notifications
dependency, and LocalSend tray PRs linked below remain open and unmerged.

1. **Wayshot update and Nushell completion** — awaiting nixpkgs merge.
   [PR #600200](https://github.com/NixOS/nixpkgs/pull/600200) is open as of
   2026-12-15. Head `a884ab301` guards completion installation with
   `completionsSupport`, and the reviewer approved after that change. The
   DeepSeek session was closed after confirming the approval.
2. **libass Unicode line breaking** — awaiting nixpkgs merge.
   [PR #600841](https://github.com/NixOS/nixpkgs/pull/600841) targets `staging`.
   The author replied to the review, and the current head contains the requested
   `lib.enableFeature` change. There was no new review as of 2026-12-15. The
   duplicate DeepSeek session was closed.
3. **RTL8821CE Bluetooth backport** — awaiting a stable kernel with the fix. On
   2026-12-15, DeepSeek found that the pinned 26.11 kernel (6.18.65) and the
   channel kernel (6.18.67) both lack the device ID. The fix is in
   [Linux mainline](https://github.com/torvalds/linux/commit/ac043b566ac3e7e27a58a6c9a3411e59466a0658).
   Keep the backport until a suitable stable kernel ships the fix and firmware
   loading is verified on the adapter.
4. **wdotool workspace version parsing** — upstream
   [PR #72](https://github.com/cushycush/wdotool/pull/72) is open with no review
   comments as of 2026-12-15.
5. **Blobmoji** — awaiting human review of the nixpkgs draft. DeepSeek found the
   existing `noto-fonts-emoji-blob-bin` package and prepared commit `38d09e166`
   in `/tmp/nixpkgs-deepseek-20261215-blobmoji` to update it to 17r1. The build
   and reproducibility check passed, and the installed font matches the local
   dotfiles font byte for byte. This changes the font family exposed by the
   existing nixpkgs package from Blobmoji to Noto Color Emoji. See
   [nixpkgs issue #579923](https://github.com/NixOS/nixpkgs/issues/579923) and
   the
   [nixpkgs contribution policy](https://github.com/NixOS/nixpkgs/blob/master/CONTRIBUTING.md#automationai-policy).
6. **wkeys** — awaiting human review of local nixpkgs draft `da9ff69ba` in
   `/tmp/nixpkgs-deepseek-20261215-wkeys`. DeepSeek resumed through Herdr and
   finished the sandboxed build, CLI checks, and `nixpkgs-vet`. A live Wayland
   compositor check remains outstanding.
7. **Herdr Kimi version probe** — abandoned under Herdr's implementation PR
   policy.
8. **Herdr default login shell** — abandoned under the same policy.
9. **Agent Usage Codex account path** — abandoned. Luna confirmed that the
   implicit profile deliberately ignores process-local `CODEX_HOME` because
   Herdr's plugin action may see a different environment and attribute the wrong
   account. Keep the explicit profile, which is the upstream-supported
   configuration for a non-default account path.
   [Upstream regression test](https://github.com/senna-lang/herdr-agent-usage/blob/9eddd08e28fd3f9d63f28adbe3e9a2717fa61c68/internal/providers/codex/profile_test.go#L26-L39).
10. **NVIDIA Settings XDG path** — awaiting upstream merge. Luna found
    [PR #107](https://github.com/NVIDIA/nvidia-settings/pull/107) for the
    default XDG path. It was open on 2026-12-16. Keep the `--config` wrapper
    until a packaged release supports the path and legacy discovery is verified.
11. **nwg-notifications summary line count** — waiting for the upstream
    [dependency PR #98](https://github.com/jasonherald/nwg-notifications/pull/98)
    to merge. DeepSeek verified that the dependency-only update passes
    `make lint`. The feature and documentation commits `36c3d63` and `d180df6`
    remain in `/tmp/nwg-notifications-deepseek-20261216-summary-lines`. They
    passed 121 unit tests and Clippy. After the dependency PR merges, rebase the
    feature, rerun `make lint`, and submit it upstream.
12. **WaySip** — awaiting human review of local nixpkgs draft `38ee9ad2b` in
    `/tmp/nixpkgs-kimi-20261216-waysip`. The earlier
    [PR #512624](https://github.com/NixOS/nixpkgs/pull/512624) closed without
    merge. Kimi built version 0.7.0, passed package and CLI tests, and verified
    connection to headless Sway. Interactive selection and the maintainer entry
    remain review items.
13. **wdotool packaging** — nixpkgs
    [PR #559597](https://github.com/NixOS/nixpkgs/pull/559597) is open for
    version 0.5.3 and builds the Rust workspace directly. It is an existing
    contribution by another author.
14. **nmrs** — nixpkgs packaging. Check whether the open
    [nmrs-gui PR #601343](https://github.com/NixOS/nixpkgs/pull/601343) can
    replace the local recipe.
15. **OxiMedia** — nixpkgs packaging.
16. **Home Manager executable selection** — diagnosed by DeepSeek in
    `/tmp/dotfiles-deepseek-20261216-home-manager-cli`. The pinned module adds
    its CLI only outside integrated submodule mode, so the toggle alone would
    remove the installed CLI from the NixOS configuration. Both current modes
    use the older nixpkgs CLI. Explicitly selecting
    `config.programs.home-manager.package` would align the CLI with the flake
    source while preserving an installed CLI in both modes. Verify its
    standalone command behavior and both real outputs before adopting it.
    [Pinned module](https://github.com/nix-community/home-manager/blob/475da2fb56cd614867ca5609822d0423463df245/modules/programs/home-manager.nix#L29-L41)
    ·
    [upstream issue #3211](https://github.com/nix-community/home-manager/issues/3211).
17. **Sway portal preference** — local removal prepared in `0160e17` on
    `fix/sway-portal-default`. Pinned NixOS evaluation retains the wlroots
    ScreenCast and Screenshot routes and the Rofi picker. `nur check` and Home
    Manager activation passed. Integration and live screen sharing verification
    are pending.
18. **Home Manager desktop MIME cache** — activation ordering and cache
    ownership.
19. **WaySip overlapping window selection** — upstream region selection.
20. **nwg-notifications action label contrast** — GTK theme behavior.
21. **Omasend immutable installation updater control** — abandoned.
22. **NSH release LTO setting for the Omasend build** — abandoned.
23. **rqbit CLI submission** — upstream support for a running server.
24. **Tailwind `@theme` in cssls** — language service compatibility.
25. **NixOS PostgreSQL custom database ownership** — module option and
    migration.
26. **ReGreet layout** — upstream layout configuration.
27. **Prisma packaged engine discovery** — upstream or nixpkgs integration.
28. **Home Manager/Neovim bytecode invalidation** — store timestamps and cache
    behavior.
29. **Ironbar output-pairing patch** — local workaround, awaiting maintainer
    approval to submit a PR in
    [Ironbar #1741](https://github.com/JakeStanger/ironbar/issues/1741). The
    issue was open with no maintainer reply on 2026-12-17. Dots traced the
    output lifecycle and DeepSeek tested headless recovery in
    `/tmp/dotfiles-deepseek-20261216-ironbar-headless`. Codex reproduced the
    failure with protocol logging and implemented and validated the local patch
    in `/tmp/dotfiles-codex-20261216-ironbar-resume`. The restart hook was
    removed after three successful physical S3 cycles. After maintainer
    approval, prepare the upstream PR. Keep the local patch through upstream
    merge and packaging. Remove it when the selected package includes the fix
    and physical resume passes without the local patch.
30. **OBS Wayland keyboard crash** — isolate the reproducer before submission.
31. **LocalSend policy-controlled setting** — upstream configuration interface.
32. **Rime static configuration and mutable dictionaries** — upstream or module
    support for keeping the two separate.
33. **WeChat FHS cursor theme** — nixpkgs wrapper and app verification.
34. **Omasend and NSH out-of-tree builds** — abandoned.
35. **Home Manager XDG session variables** — cross-module behavior.
36. **NixOS launcher session variables** — session and PAM behavior.
37. **Cargo, Rustup, Go, and other tool dotdirs** — check each tool's upstream
    support and remove its environment override individually when verified.
38. **Zhongdou Sans** — optional packaging pending redistribution terms and a
    stable release.
39. **LocalSend tray icon contrast** — local backport. Wait for
    [PR #3879](https://github.com/localsend/localsend/pull/3879) to ship in the
    pinned package, then verify the tray icon on the light panel.

### Herdr implementation PRs

On 2026-12-15, Herdr's contribution rules limited implementation PRs to verified
maintainers and approved contributors and specified automatic closure for other
implementation PRs. The submitting account, `otakutyrant`, was absent from both
published lists. This ends the plan to submit implementation PRs for the Kimi
probe and login-shell tasks.
[Contribution rules](https://github.com/herdrdev/herdr/blob/fc0f99a5c54e40e60270c4f91c20ebaef03bb924/CONTRIBUTING.md)
·
[Approved contributors](https://github.com/herdrdev/herdr/blob/fc0f99a5c54e40e60270c4f91c20ebaef03bb924/.github/APPROVED_CONTRIBUTORS)
·
[Maintainers](https://github.com/herdrdev/herdr/blob/fc0f99a5c54e40e60270c4f91c20ebaef03bb924/.github/MAINTAINERS)

### Omasend abandonment

On 2026-12-15, the owner of these dotfiles decided to drop Omasend and abandon
its upstream workaround tasks. The Omasend maintainer closed the tray-mode PR
and limited external contributions to bug, security, and performance fixes. The
local removal was tested on `chore/retire-workarounds` in `4d929dd`. That
removal is still separate from the changes on `master`.
[Omasend PR #59 maintainer response](https://github.com/huacnlee/omasend/pull/59#issuecomment-7720826925)
