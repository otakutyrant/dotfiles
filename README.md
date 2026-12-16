# Dotfiles

My personal NixOS and Home Manager configuration: a Wayland desktop built around
Sway, GNOME applications, Rust-powered tools, and workflows that humans and
coding agents can share.

The configuration targets one `x86_64-linux` machine, host `nixos`, and user
`otakutyrant`. Nix flakes pin the system, user environment, local packages, and
development tools together. Stable Nixpkgs supplies the foundation, with
selected packages taken from unstable when the desktop or tooling needs newer
releases.

## Design priorities

- **Wayland throughout.** Sway manages windows, Ironbar provides the panel, and
  native Wayland tools handle screenshots, clipboard access, wallpapers, and
  input. XWayland remains available for applications that need it.
- **Rust-powered tools.** Prefer capable Rust applications across the shell,
  desktop, and media workflows, including Nushell, Starship, Nur, Clipcat,
  Waytrogen, rqbit, Imageflow, and OxiMedia.
- **GNOME applications.** Nautilus, File Roller, Baobab, System Monitor, Text
  Editor, and Papers provide everyday graphical tools within the Sway session.
  GTK styling, desktop portals, and file services integrate them with the
  desktop.
- **Vim-style controls across applications.** Carry familiar navigation,
  editing, and yank operations from Neovim into paging, file management, media
  playback, and batch renaming, with related focus bindings in Sway and Herdr.
- **Clear ownership.** Separate system configuration, user configuration, shared
  helpers, local packages, and raw files. Focused modules and deterministic
  discovery keep the structure navigable as it grows.
- **Declarative application configuration.** Keep complete application-native
  configuration files in the repository and install them through their owning
  Nix modules with `source`. Application settings and their deployment stay
  versioned together.
- **Strict XDG discipline.** Keep configuration, data, cache, and state in their
  XDG locations, using supported overrides where applications need help. WeChat,
  Nutstore, and Steam are the known holdouts.
- **Agent-friendly development.** Declare skills, command rules, and shared
  instructions alongside the configuration. Give agents the same task catalog
  and validation tools used interactively.
- **Continuous validation and ongoing security review.** Panoptor watches source
  changes and reruns validation roles. A separate audit inventory and ledger
  track explicitly requested security reviews against exact source identities.

## Desktop

The session starts through greetd and uses Sway's keyboard-driven workspaces,
tiling layouts, and scratchpad. The current configuration includes a
three-monitor layout and NVIDIA-specific settings; inspect
[the Sway configuration](home/files/config/sway/config) and
[NVIDIA options](nixos/options/nvidia.nix) when adapting it to other hardware.

ReGreet provides a graphical login on the center display, with Sarasa text and a
transparent panel on the left over the selected 白色魔装鬼 wallpaper. A local UI
patch places the large clock, form, and power controls in one column, following
the Astronaut Purple Leaves layout and Hyprland Kath alignment. The portrait
displays stay asleep until login. Its isolated
[greeter configuration](nixos/files/greetd/sway-config) starts no desktop
applications; the normal Sway session starts after authentication. The
[greeter stylesheet](nixos/files/greetd/regreet.css) owns its appearance.

The desktop brings together:

- Ironbar for workspaces, tray icons, system information, and a `W` control for
  toggling the dynamic wallpaper, including a Nushell helper for NVIDIA GPU
  statistics. Ironbar starts with the graphical session, so its wallpaper
  control appears automatically.
- Rofi for application launching and selection menus.
- Wayshot and Waysip for screenshots, with captures saved under
  `~/Pictures/Screenshots` and copied to the clipboard.
- Clipcat for clipboard history, wl-clipboard-rs for clipboard access, and
  wdotool for pasting a selected history item.
- Waytrogen with awww for wallpapers, nwg-notifications for notifications, and
  Swayidle with Swaylock for idle handling and locking.
- Run `dynamic-wallpaper` to start mpvpaper with a random video from
  `~/Videos/Dynamic Wallpapers` on `DP-3`; run it again to stop the wallpaper.
- PipeWire with graphical and terminal mixers, plus fcitx5/Rime for Chinese
  input through the native Wayland frontend.

Omasend is installed as a trial LocalSend-compatible client. LocalSend remains
the background receiver. Both use port 53317, so stop the `localsend` user unit
before opening Omasend, and start it again after the trial. Omasend has no
hidden/tray start option in this pinned revision, so it does not replace the
background service yet. The Nix package disables Omasend's release checks and
in-app installer; update it by changing the pinned package revision and
switching Home Manager.

Sarasa Fixed SC, extracted from nixpkgs' Sarasa Gothic build, supplies the text
face; Zhongdou Sans contributes CJK punctuation, and Blobmoji supplies color
emoji.

GNOME Text Editor serves prose editing, while Neovim handles code. Neovim
delegates formatting to external tools that use project-local configuration
where available.

### Themes

GTK 2/3 applications use the light adw-gtk3 theme, while GTK 4 follows the light
color preference. Papirus-Light supplies desktop icons, and Bibata-Modern-Ice is
the 24 px cursor in Sway and GTK. Neovim's
[theme configuration](home/files/config/nvim/lua/plugins/themes.lua) uses
Alabaster.

### Vim-style controls

Prefer tools and bindings that reuse familiar Vim habits across everyday tasks:

| Tool           | Vim-style workflow                                                                                                       |
| -------------- | ------------------------------------------------------------------------------------------------------------------------ |
| Neovim         | Modal editing, motions, searches, and text operations                                                                    |
| page           | Neovim-backed paging for command output and Kitty scrollback                                                             |
| Yazi           | `h/j/k/l` navigation, `gg`/`G` for first/last entry, `Ctrl+u`/`Ctrl+d` for half-page movement, and yank/paste operations |
| mpv            | `y` yanks the current subtitle to the clipboard                                                                          |
| vimv           | Batch renaming through a Neovim-based editing workflow                                                                   |
| Sway and Herdr | Vim-style `h/j/k/l` for directional focus                                                                                |

[Yazi's keymap](home/options/programs/yazi.nix) also provides `dd` to cut files,
`y` to copy, and `p` to paste. The [mpv bindings](home/options/programs/mpv.nix)
extend subtitle-oriented playback with subtitle seeking, looping, and copying.
Each application keeps controls suited to its task while sharing familiar
navigation and editing habits.

### Keyboard hierarchy

Sway manages GUI clients, Herdr manages terminal panes and tabs, and Neovim
manages editor windows and tabpages.

| Layer  | Modifier       | Numbered destination              | Close                   |
| ------ | -------------- | --------------------------------- | ----------------------- |
| Sway   | `Super`        | `Super+1` … `Super+0`: workspaces | `Super+q`               |
| Herdr  | `Alt`          | `Alt+1` … `Alt+9`: tabs           | `Alt+q` closes the pane |
| Neovim | `Space` leader | `Space`, then `1` … `0`: tabpages | `Space`, then `q`       |

In Sway, `Super+h/j/k/l` moves focus, and `Super+s` and `Super+v` select split
orientation. `Super+-` and `Super+|` arrange containers vertically and
horizontally, and `Super+t` selects a tabbed layout.

In Herdr, `Alt+s` splits the pane horizontally, `Alt+v` splits it vertically,
and `Alt+n` opens a tab. `Alt+h` opens the focused pane's scrollback in `page`
with terminal colors. Use `Alt+j/k/l` for down, up, and right. Press `Alt+Space`
and then `h` to move left, or `Alt+Space` and then `?` to see all active
bindings.

In Neovim Normal mode, hold `Space` for at least 150 ms, then press `h/j/k/l` to
move focus, `n` to open a tabpage, `s/v` to split, or `q` to close. Tapping
`Space` still starts the sequential leader shortcuts.

`Super+Shift+l` locks the screen while keeping the Sway session and running
applications open.

The authoritative bindings live in the
[Sway configuration](home/files/config/sway/config),
[Herdr configuration](home/files/herdr/config.toml),
[NixOS Space chords](nixos/files/keyd/space-chords.conf), and
[Neovim configuration](home/files/config/nvim).

## Repository structure

| Path                             | Responsibility                                                                        |
| -------------------------------- | ------------------------------------------------------------------------------------- |
| `flake.nix`, `flake.lock`        | Pinned inputs, overlays, local packages, configuration outputs, and development shell |
| `nixos/configuration.nix`        | System configuration entrypoint                                                       |
| `nixos/modules`, `nixos/options` | System features and focused settings                                                  |
| `nixos/files`                    | Raw files installed by system modules                                                 |
| `home/configuration.nix`         | User configuration entrypoint                                                         |
| `home/modules`                   | Groups of user packages                                                               |
| `home/options`                   | Program, service, GTK, XDG, and environment settings                                  |
| `home/pkgs`                      | Local derivations exposed through `pkgs.local`                                        |
| `home/files`                     | Application configuration, scripts, desktop entries, and agent instructions           |
| `lib`                            | Shared Nix helpers                                                                    |
| `nurfile`                        | Discoverable repository commands and Panoptor controls                                |
| `process-compose.yaml`           | Panoptor validation roles and file watches                                            |
| `audits`                         | Security inventory, ledger, and retained evidence                                     |
| `docs`                           | Development and tool-selection conventions                                            |

[Module discovery](lib/import-modules.nix) recursively imports Nix files from
the configured `modules` and `options` trees in deterministic order. New modules
do not need a central import-list edit. System and user modules may use `lib`,
but must not import each other's trees; `nur architecture` checks these direct
dependency boundaries.

Raw scripts and application configuration stay in source files with an owning
Nix module that installs them. For example, the
[Neovim module](home/options/programs/neovim.nix) sources the complete Lua
configuration tree, and the [XDG module](home/options/xdg.nix) sources Sway and
Clipcat configuration. Keeping application-native files under `home/files` makes
them directly readable, editable, and lintable in their own formats. Structured
Home Manager options declare supported settings; raw files use `source`, with
templates rendered when evaluated package paths or XDG locations are needed.
Small generated values stay in Nix.

### Network-isolated commands

[The `no-network` helper](lib/no-network.nix) uses the external Bubblewrap
tool's `--unshare-net` option to enforce least privilege for commands whose
intended use is entirely local: they should not have network access. The
declaration rule lives in [AGENTS.md](AGENTS.md). Home Manager modules can use
the same helper in package lists or package-valued options:

```nix
let
  noNetwork = pkgs.callPackage ../../lib/no-network.nix { };
in
{
  home.packages = [ (noNetwork pkgs.local.tree) ];
  programs.fd.package = noNetwork pkgs.fd;
}
```

The wrapper keeps local filesystem access and rewrites desktop entries that name
the original executable by its store path. It blocks direct network sockets for
those commands, but a reachable host Unix socket can still provide access to a
network-capable service. Only explicitly selected packages use the helper;
commands they launch through other packages are not automatically wrapped. Tools
that fetch dependencies, schemas, or other remote content retain network access.

The NixOS earlyoom service uses systemd `PrivateNetwork` in
[its system option](nixos/options/system.nix), preserving the root service's
process access without using a package wrapper. NixOS session roots,
authentication and network services, and data-only packages are not selected for
the helper. Do not wrap programs whose core operation needs a privileged helper:
Bubblewrap's user namespace, `no_new_privs`, and `nosuid` bind mounts stop
setuid and file-capability helpers from gaining their host privileges. That
includes Linux-PAM clients such as `swaylock`, whose `pam_unix` stack calls the
setuid `/run/wrappers/bin/unix_chkpwd` helper to read `/etc/shadow`, and tools
that escalate through `pkexec`, `run0`, `fusermount`, or `newuidmap`.

### XDG discipline

Keep the home directory tidy by following the XDG Base Directory specification
wherever applications permit it. Home Manager installs configuration, data, and
state through `xdg.configFile`, `xdg.dataFile`, and `xdg.stateFile`. Environment
variables and narrow compatibility wrappers redirect tools that need explicit
path overrides.

Examples include Cargo and Rustup under XDG data, npm and GPU compilation caches
under XDG cache, Go configuration and build caches in their respective XDG
locations, and Bash history and Xauthority under XDG state.
`home.preferXdgDirectories` selects XDG paths in Home Manager modules that
support the preference; application-specific overrides cover other tools.

CodeQL and NVIDIA Settings use small launcher templates supplied with Home
Manager's XDG paths. CodeQL calls its declared package directly; NVIDIA Settings
uses the system executable to match the active driver. Both honor XDG variables
provided at runtime and fall back to the configured Home Manager locations.

ChatGPT's desktop launcher explicitly supplies the CLI's `CODEX_HOME` and keeps
its Electron profile at `$XDG_CONFIG_HOME/Codex`, including when launched from
the application menu before the shell environment is loaded. The explicit
profile path also preserves `CODEX_HOME` during ChatGPT's shell-environment
reload. Existing `~/.codex` data is left intact: quit ChatGPT before merging any
needed configuration, credentials, or sessions into `$XDG_CONFIG_HOME/codex`; do
not overwrite files already used by the CLI. Restart ChatGPT after activation to
use the new launcher.

The known XDG “traitors” are **WeChat, Nutstore, and Steam**: they remain
exceptions to the goal of keeping application configuration and runtime state
out of the home directory's top level. Protocol-defined paths such as `~/.ssh`
and executable locations such as `~/.local/bin` are intentional exceptions.

Personal commands live in `home/files/bin`; private helpers and templates live
in `home/files/libexec`. Session sockets and locks belong under
`XDG_RUNTIME_DIR`, while ordinary scratch files use `TMPDIR`.

User session variables belong in [home/options/env.nix](home/options/env.nix).
Static desktop defaults are shared through
[lib/session-environment.nix](lib/session-environment.nix):
[nixos/options/env.nix](nixos/options/env.nix) supplies them through PAM to both
greetd and the user manager. Home Manager publishes an explicit public subset of
personal variables through `~/.profile` and `environment.d`, so desktop
launchers and user services do not depend on opening Nushell first. The fixed
`.profile` entry only sources the XDG-managed session environment; it does not
load interactive shell configuration or credentials. Sway publishes the live
display environment before starting graphical services through one ordered
session helper. App-specific input modules remain in their wrappers. Default
applications and desktop entries are managed through
[the XDG module](home/options/xdg.nix).

## Agents and security reviews

All installed general-purpose agent skills, including the pinned `tyrant-skills`
collection, live in `$XDG_DATA_HOME/agents/skills`. Every declared agent must
load shared skills from that directory through native settings or discovery
links that point into the XDG data tree. The
[agents module](home/modules/agents.nix) owns installation and the discovery
links for Codex, Kimi Code, OpenCode, and Pi Coding Agent.

Dotfiles manages agent releases through Nix. The installed agent commands
suppress prompts to update themselves at startup.

The `agy` launcher redirects Antigravity's fixed `~/.gemini` paths into the XDG
config, cache, and state directories. Its settings select the Gemini API
provider, and its skill discovery links point into the shared XDG data tree.
Home Manager seeds the provider setting in writable CLI state. Antigravity keeps
workspace trust in the same file. Home Manager copies the shared Gemini
configuration once and preserves the original directory and legacy
conversations.

Store the Antigravity API key in GNOME Keyring with
`secret-tool store --label="Gemini for Antigravity" service gemini role antigravity`.
The launcher supplies the key as `GEMINI_API_KEY` when it starts Antigravity.

Global instructions and workspace routing are maintained under `home/files`.
Codex, Kimi Code, OpenCode, and Pi Coding Agent install the shared `AGENTS.md`
at their XDG configuration paths.

| Command                | Agent and startup model                              |
| ---------------------- | ---------------------------------------------------- |
| `luna`, `terra`, `sol` | Codex with GPT-6 Luna, GPT-6.1 Terra, or GPT-6.2 Sol |
| `kimi`                 | Kimi Code with K2.8 Preview (high reasoning)         |
| `deepseek`             | OpenCode with DeepSeek V4.1 Flash Free               |
| `grok`                 | Grok Build with Grok 4.7                             |
| `gemini`               | Antigravity with Gemini 3.8 Flash                    |

Run `kimi`, `deepseek`, `grok`, and `gemini` at the root of a standalone Git
clone. The launchers require `gh` to confirm that `origin` is public on
github.com before starting Bubblewrap. The check leaves local changes within the
sandbox's trust boundary. For smoke tests, launch from `/var/empty`, which the
sandbox mounts read-only without checking for a Git remote. All seven commands
accept `exec "<prompt>"`. `gemini` uses the same provider settings and Keyring
entry as `agy`, with separate sandbox state. The three Codex launchers pass
arguments directly to Codex, which applies its native sandbox settings. Bare
`codex` exits with model-selection guidance.

`agent-usages` lists each executable agent command with its configured model,
reasoning level, remaining quota, and provider details. It checks OpenCode's
DeepSeek and Gemini daily-limit errors and shows the reset time when available.
Provider quota requests run concurrently. When the collector flags Kimi's
credential, the command uses Kimi's non-interactive OAuth renewal and retries
the quota check once. It reports a renewal failure separately from a login
requirement.

The host `gh` wrapper reads the GitHub `private-repos` token from GNOME Keyring
on each invocation and exports it only to GitHub CLI. Host Git uses that wrapper
for GitHub and Gist HTTPS authentication. The sandbox launchers require a
separate `public-pr` entry and pass that token to the sandboxed process and its
children. Store both with
`secret-tool store --label="GitHub private repositories" service github role private-repos`
and
`secret-tool store --label="GitHub public contributions" service github role public-pr`.
Enter each token when prompted. Use the fine-grained PAT for the private entry
and the classic PAT with `public_repo` for the public entry. Sandbox commits use
`otakutyrant@gmail.com`.

Configure Kimi Code and Grok Build through their normal sign-in flows in a
public clone.

Herdr is declared in [its Home Manager module](home/options/programs/herdr.nix).
The same module installs `herdr-core` (`hc`) for Herdr's iOS companion app.
Herdr TUI and Core keep separate sessions: to reach an existing TUI pane from
the phone, connect the app to this host over SSH, open a Core terminal, and run
`herdr` there. The [NixOS SSH module](nixos/options/ssh.nix) accepts the owner's
public key on the Wi-Fi LAN and keeps password and root logins disabled. The
Herdr module also installs the user-owned
[`herdr-continuations`](https://github.com/otakutyrant/herdr-continuations)
plugin at a pinned commit. A Herdr status event arms one continuation when a
Codex, Kimi Code, or OpenCode pane shows a usage-limit message. The timer
delivers it after the stated reset time, or once after five hours when no reset
time is available. It does not retry a delivered continuation. A wall that
becomes due while another session is selected in that pane waits until its own
session is selected again, and is discarded after two days.

The module also installs Agent Usage from upstream at a pinned release commit.
Its install hook builds the Go binary from the checked-out source rather than
using the release archive. The Kimi module installs Herdr's Kimi integration so
the plugin can match usage to the exact session. Agent Usage declares Codex's
XDG configuration home explicitly so its sidebar reads the active account's
session quota instead of the legacy default account.

Codex sessions opened from dotfiles can edit the trusted plugin checkout through
the wrapper's explicit writable-root setting.

Security review is part of repository maintenance. The ordered
[audit inventory](audits/inventory.json) tracks declared packages, inputs,
modules, versions, revisions, local content digests, and upstream maintenance
assessments. [Inventory guidance](audits/inventory.md) explains the scope; run
`nur inventory` to open its local web view. The [ledger](audits/ledger.md)
records review scope, scanner evidence, limitations, and outcomes. Changes
invalidate coverage of the previous identity while preserving audit history.

Audits start only on an explicit request and run through trusted sandbox
launchers. A completed review requires the recorded manual review and an
appropriate external dependency scan. Inventory entries alone do not establish
audit coverage; consult the ledger for current status. Panoptor's continuous
quality checks are separate from this security review workflow.

## Development and validation

The flake development shell owns the repository's quality tools. Use
`nix develop` to enter it, or `direnv allow` to approve the included nix-direnv
environment. From the repository root, discover tasks with:

```nu
nur --list
```

| Task                                  | Purpose                                                                   |
| ------------------------------------- | ------------------------------------------------------------------------- |
| `nur format`                          | Format Nix, Lua, Nushell, and Markdown                                    |
| `nur lint`                            | Run formatting checks and static linters                                  |
| `nur typecheck`                       | Evaluate NixOS and Home Manager; run LuaLS and Nushell diagnostics        |
| `nur verify`                          | Check architecture, validate raw data, and run deterministic tests        |
| `nur check`                           | Run the complete deterministic quality workflow                           |
| `nur build-nixos`, `nur build-home`   | Build without activating                                                  |
| `nur switch-nixos`, `nur switch-home` | Build and activate the selected configuration                             |
| `nur assess-repo TARGET...`           | Compare package upstreams or GitHub repositories by issue and PR activity |

Focused tasks such as `nur lint-markdown` and `nur typecheck-nix` are available
for iteration. The checks include Nixfmt, Statix, and Deadnix for Nix; StyLua,
Selene, and LuaLS for Lua; nufmt and nu-lint for Nushell; and Prettier for
Markdown. Raw-data validation covers YAML, TOML, JSON, and desktop entries.
Deterministic tests exercise architecture boundaries and sandbox shell
compatibility.

`nur assess-repo ironbar gcr awww` compares one or more declared Nix packages'
upstream repositories without using an AI model. Pass a GitHub `owner/repo`,
such as `nur assess-repo senna-lang/herdr-agent-usage`, or its full URL to
assess a repository absent from the package source map. Package names resolve
through the checked-in [package source map](data/package-repositories.json),
generated from pinned Nix package metadata, local package declarations, and
packages selected by enabled NixOS or Home Manager options. Use
`nur assess-repo pkgs.ripgrep` to assess a package directly from the pinned
nixpkgs input. Dotted package paths such as `pkgs.python3Packages.requests` also
work. The task looks for a supported forge URL in the package's source metadata,
then its homepage or changelog. A package without a supported issue and PR forge
returns a row with unavailable scores. The Status column marks packages whose
Nix license metadata says `free = false` or whose local declaration explicitly
marks them unfree. This describes the package license; it does not establish
whether an upstream repository is private. Direct repository rows have an empty
Package field and a direct repository Status. The task returns one Nushell
record per target. Monthly PR and issue counts are followed by the monthly
Health Score and its tier. Yearly PR and issue counts and the Yearly Health
Score follow. Counts show Closed + Merged / Opened for PRs and Closed / Opened
for issues.

"Opened" counts work created in the rolling 30-day window that is still open at
assessment time. Closed and merged work is excluded from that count. "Closed"
counts work resolved in the window regardless of its creation date; for PRs it
includes closed without merging and merged. The same count rules apply to the
rolling 365-day window. The yearly window includes the month.

The quadrant-gated activity score gives PRs and issues separate internal metric
scores for each window. When `closed > 0`, a metric scores
`closed / (closed + open + C) + w * ln(closed + 1)`; otherwise it scores
`-open / (open + C)`. The confidence constant `C` damps sparse samples: it is 5
monthly and 10 yearly. The logarithmic volume weight `w = 0.05` rewards
sustained closure volume with diminishing returns, so
`(100, 100) > (10, 10) > (0, 0)`. Zero closed and zero open scores zero; an
open-only backlog scores below zero.

PR and issue metric scores are combined with PR weight `0.6`, issue weight
`0.4`, baseline `B = 0.5`, and single-metric discount `epsilon = 0.2`:

| Health Score | Tier                 | Meaning                                                                   |
| ------------ | -------------------- | ------------------------------------------------------------------------- |
| `> 0.5`      | Dual-active          | Both PRs and issues close work; `B + 0.6 * P + 0.4 * I` clears the gate.  |
| `(0, 0.5)`   | Single-metric active | Only one closes work; `min(0.45, 0.2 * max(P, I))` stays positive.        |
| `0`          | Idle                 | Neither dimension has closed or open work.                                |
| `< 0`        | Pure backlog         | No closures and at least one open item; this is not proof of abandonment. |

Scores are ranking values, not probabilities; dual-active scores can exceed one.
Health Score uses the monthly window, while Yearly Health Score uses the rolling
365-day window. The saved report sorts by monthly score, then yearly score. Both
remain unrounded numeric values for Nushell sorting. `--left` renders a text
table; `--color` colors the monthly tier green, yellow, or red. Run a pipeline
inside Nur to sort by both scores:

```nu
nur --quiet --commands 'nur assess-repo ironbar gcr awww | sort-by --reverse "Health Score" "Yearly Health Score"'
```

The standalone `nur` process writes text to its caller, so a pipeline in the
calling shell receives a byte stream. `nur --commands` keeps the pipeline within
Nushell. The repository's `.envrc` sets `NUR_QUIET=1` to suppress Nur's banner
when direnv has loaded it; `--quiet` does the same for standalone invocations.

For GitHub packages, the command uses Search totals for issues and PRs
separately instead of sampling a fixed page of 100 recent records. Authenticated
assessments batch all ten counts into one GraphQL request per repository, spaced
at least three seconds apart. Without authentication, ten REST searches per
repository are spaced seven seconds apart. Results GitHub marks incomplete are
rejected on the REST path. No `+` marker is needed for a 100-record cutoff
because the counts are not capped by the response page size. Search indexing can
lag behind live activity. For GitHub API access, the command uses `GH_TOKEN` or
`GITHUB_TOKEN` when set, then the active `gh` login, and falls back to anonymous
requests. It never prints the credential. Use `--at` with an ISO 8601 timestamp
to compare repositories over identical windows across separate invocations. Open
status is evaluated when each request runs, even with `--at`. Run this networked
assessment explicitly, outside `nur check`.

GNOME GitLab packages use date-filtered GraphQL connection counts. Codeberg
Forgejo packages use paginated issue and pull-request lists, stopping when the
yearly date boundary is reached and rejecting scans over 100 pages. Forgejo
requests pause two seconds per page; GitLab requests pause three seconds per
package. The map lists every currently declared package, including packages for
which no compatible public forge URL was resolved, so assessment coverage is
visible.

### Panoptor

Panoptor is a persistent, headless Process Compose session with a private
control socket per worktree. Its roles watch Nix, Lua, Nushell, and repository
data, rerunning the relevant checks after changes.

```nu
nur panoptor check
nur panoptor start
nur panoptor list
nur panoptor output nix_lint --tail 40
nur panoptor role rerun nix_lint
nur panoptor attach
nur panoptor stop
```

Attaching or closing the TUI leaves the session running. Inspect an existing
session and rerun affected roles rather than launching duplicate watchers. The
current graph has no dedicated Markdown role, so use `nur lint-markdown` for
README edits. Run `nur check` for the complete deterministic validation before
handoff.

## Using this configuration

This checkout includes personal hardware settings, paths, network choices, and
desktop preferences. Review them before deployment. In particular, the Zhongdou
Sans flake input expects a Git checkout at
`/home/otakutyrant/Projects/Zhongdou-Sans`; a fresh machine needs that source
available before evaluating the flake.

Clone into the trusted project workspace:

```nu
git clone https://github.com/otakutyrant/dotfiles.git ~/Projects/dotfiles
cd ~/Projects/dotfiles
```

The flake exports `nixosConfigurations.nixos`, including Home Manager for
`otakutyrant`, and `homeConfigurations.otakutyrant` for standalone Home Manager.
After preparing the local input and entering the development environment, use
`nur build-nixos` or `nur build-home` to build the intended output. Deploy
intentionally with `nur switch-nixos` or `nur switch-home`.

The system configuration provides the user account, NVIDIA graphics,
NetworkManager, Docker, PipeWire, fcitx5, greetd, and Sway. Standalone Home
Manager manages the user environment; system services and hardware integration
remain the responsibility of the host configuration.
