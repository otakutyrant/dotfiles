# NixOS 26.11 temporary-solution inventory — 2026-12-02

This is a source inventory, not an upstream submission or a claim that a patch
will be accepted. It covers the current flake, `home/`, `nixos/`, and `lib/`
declarations. No upstream issue, pull request, or package was modified.

## Candidates for upstream fixes or package updates

| Local location                                                            | Why it remains                                                                                                                                                                            | Possible upstream destination                                                                                                           | Removal condition                                                                                                                                           |
| ------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `home/pkgs/cindy.nix`                                                     | `patchelf` breaks bundled Sharp/libvips initialization when it rewrites that library; the recipe excludes it from automatic patching and supplies runtime libraries through the launcher. | `patchelf` issue `NixOS/patchelf#639`, with a minimal reproducer; a nixpkgs Cindy recipe could use the resolved behavior.               | A fixed `patchelf` and successful Cindy startup with ordinary `autoPatchelfHook`.                                                                           |
| `nixos/files/greetd/regreet-layout.patch` and `nixos/modules/desktop.nix` | ReGreet exposes styling but not the desired widget placement. The patch moves the clock, login form, and actions into one left column. It does not alter authentication.                  | ReGreet configurable layout feature, if upstream wants it; the exact left-column arrangement is a personal choice.                      | Upstream provides a layout option that reproduces this arrangement.                                                                                         |
| `home/pkgs/nwg-notifications-popup.patch`                                 | Makes titles three lines and action-button labels readable under the selected GTK theme.                                                                                                  | `jasonherald/nwg-notifications`; split the multi-line title and button contrast changes into small, independently reviewable proposals. | An upstream release provides equivalent behavior or configuration.                                                                                          |
| `home/modules/gui-clients.nix` (`wayshot`)                                | Pins released 1.7.1 for the BGR888 stride fix and installs Nushell completion beyond the stable package recipe.                                                                           | nixpkgs `wayshot` update and completion packaging.                                                                                      | Stable nixpkgs contains 1.7.1 or newer with the same completion.                                                                                            |
| `home/modules/gui-clients.nix` (`qq`)                                     | QQ uses stable 26.11. Its installer had returned HTTP 404 in earlier testing.                                                                                                             | nixpkgs 26.11 package-source correction or backport.                                                                                    | Stable QQ builds from a reachable, fixed-hash source.                                                                                                       |
| `home/options/programs/codex.nix`                                         | Upstream has released 0.173.0 while the pinned unstable recipe is 0.172.0. A local override updates the source and Cargo hash while retaining nixpkgs build patches.                      | nixpkgs `codex` version/hash update.                                                                                                    | The pinned unstable package supplies 0.173.0 or newer with the required build fixes.                                                                        |
| `home/options/programs/grok.nix`                                          | The pinned unstable recipe is 1.0.92 while xAI's stable endpoint supplies 1.0.98. A local fixed-hash override uses the newer binary.                                                      | nixpkgs `grok-build` version/source update.                                                                                             | The pinned unstable package catches up and its exact artifact is reviewed. The 1.0.98 audit is partial because release/source correspondence is unverified. |
| `home/options/programs/mpv.nix`                                           | Enables libass's libunibreak support for Chinese subtitle wrapping through an mpv-specific dependency override.                                                                           | nixpkgs libass feature option or build configuration, if broadly useful.                                                                | The desired wrapping works from a stock nixpkgs package or an exposed option.                                                                               |

## Backports and local configuration

- `nixos/options/bluetooth.nix` backports an **already upstream** Linux `btusb`
  device entry for RTL8821CE `13d3:3558`. There is no new upstream code to
  submit. Remove the patch after the selected stable kernel contains that commit
  and Bluetooth firmware loading is verified.
- `home/options/programs/default.nix` wraps Anki and other Qt applications for
  Fcitx on this Sway session; OBS is forced through XWayland because of a
  Wayland modifier crash. These are local integration choices. A generic
  upstream report needs an isolated reproducer before proposing package changes.
- `nixos/options/nvidia.nix` now contains only NixOS driver options. It follows
  the release's stable driver branch and is not a pinned-driver package shim.
  `nixos/files/nvidia/50-limit-free-buffer-pool-in-wayland-compositors.json` is
  a hardware behavior configuration, not a package patch.
- The Zhongdou Sans flake remains an external, user-owned font source. Its local
  `home/pkgs/zhongdou-sans.nix` recipe is dormant. Packaging the font in nixpkgs
  is optional; first confirm redistribution terms and a stable release.
- Cindy, Kimi Code, Codex, Grok Build, and OpenCode intentionally use the pinned
  unstable package set or its recipe to stay current. These selections are
  visible at their owning modules and in `flake.nix`; there is no separate
  unstable-only module tree to remove. Kimi's local recipe remains necessary
  because it builds its native CLI from upstream source, and Cindy's local
  recipe wraps the international Debian release.

## Already removed during the 26.11 migration

The local Clipcat patch/package shim, local nufmt, Photocraft, Wayshot, and
wl-clipboard-rs package recipes, the old Sway unstable alias, and the Hadolint
pin are absent from the current declarations. Keep their audit history in the
inventory; no upstream submission is needed for a workaround that is no longer
selected.
