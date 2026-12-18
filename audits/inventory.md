# Security audit inventory

Initially reconciled: 2026-11-12; scope updated 2026-11-26 and identities
reconciled 2026-12-03. Inventory preparation alone does not authorize an audit.
The user requested sequential audits of the full queue on 2026-11-12 and
explicitly directed continuation after critical findings; see
[ledger.md](ledger.md). Within each tier, IDs sort alphabetically for a
deterministic queue.

- P0: execution/trust boundaries, credentials, agents, and privileged controls.
- P1: network services/clients, development execution, and desktop data access.
- P2: general utilities and configuration with less direct exposure.
- P3: passive assets, fonts, themes, and generated documentation.

These are provisional impact priorities, not vulnerability severities. Use
actual privileges and exposure to refine ordering before an authorized audit.

The list covers evaluated Home Manager packages, NixOS system/font packages,
explicit package references (including plugins and development tools), all local
Nix modules/helpers and derivations, and locked flake inputs. Automatically
selected profile packages are included conservatively. Package variants are
grouped by name; all selected versions and wrappers belong to that entity.
Definition rows also retain dormant local derivations, including the replaced
Zhongdou recipe. Each module audit includes its selected service implementation,
scripts, patches, and application configuration; runtime-managed editor plugins
and transitive dependencies are reviewed within that scope, not asserted
individually audited.

The wlroots screencast portal selects a network-isolated Rofi picker through its
NixOS user service's executable search path. Home Manager also selects Rofi for
application launching and clipboard menus.

Both Home Manager modes select the CLI from the pinned Home Manager input.
Standalone mode uses the native enable option, and integrated mode adds that
module's CLI package explicitly.

## Current standalone audit queue

The standing audit request, narrowed on 2026-11-26, covers currently declared
packages and repository-owned options. The JSON remains the complete inventory
and preserves all earlier audit statuses. A current entity is eligible for the
Kimi queue when it lacks a completed Kimi report for its exact current identity
and meets one of these scope rules, regardless of historical Codex status:

- A current `definition/home/pkgs/` package definition. The dormant
  `definition/home/pkgs/zhongdou-sans.nix` recipe is context only.
- A `module/home/options/` or `module/nixos/options/` file. Its scripts,
  patches, application configuration, and packages selected automatically by its
  options are reviewed in that option's scope.
- A `package/` row with a nonempty local declaration or selecting location.
  Package rows inferred only from a generated system or Home Manager closure
  remain context, not separate audits.

Retired rows never enter the queue. Flake inputs, configuration entrypoints,
other helpers, and inferred closure outputs remain in the inventory for
provenance but are outside the standalone queue. Existing completed, partial,
blocked, and critical results remain exactly as recorded. At this scope reset,
223 current entities are eligible (14 definitions, 44 options, 165 declared
packages), 133 current entities are context only, and 21 are retired. The rule
and snapshot counts are also recorded in [inventory.json](inventory.json); the
scope change is recorded in
[ledger.md](ledger.md#2026-11-26--standing-audit-scope-narrowed).

The 2026-12-03 P3 reconciliation retired the former ReGreet selection of
`gnome-themes-extra`. ReGreet now uses the toolkit’s built-in Adwaita theme and
has no separate GTK theme package. The current counts are 222 eligible, 133
context-only and 22 retired.

The 2026-12-06 updates add the shared agent-skills option and the Herdr option
and package. The current counts are 227 eligible, 133 context-only, and 22
retired after adding the shared network wrapper helper. The Herdr option's scope
includes the GitHub-installed, commit-pinned continuation plugin and timer for
Kimi and OpenCode quota walls, plus the temporary pinned Agent Usage fork and
its Go build tool. The Kimi option now installs Herdr's session-identity hook.

The Kimi option no longer exports a forced request effort. Kimi's mutable user
`config.toml` owns the displayed default thinking level, so that local setting
is not a repository-managed artifact in the option's audit identity.

The NixOS security option now owns a system Git configuration and root-owned
pre-push hook that rejects deletion and non-fast-forward updates of `main` and
`master`. Standalone Home Manager does not install this system guard; NixOS
activation is required for the hook and its system Git setting to take effect.

Codex's package wrapper grants workspace-write access to `~/Projects`. The
wrapper's changed sandbox scope is pending review under its new identity.

The Home Manager Tree selection now uses the reusable `lib/no-network.nix`
Bubblewrap wrapper with a private network namespace. The underlying `local.tree`
derivation remains available for other references; only the selected profile
command is covered by this wrapper.

Additional Home Manager file utilities and static analysis tools now select
network-isolated packages. Several program options do the same, and Yazi uses
wrapped Ouch for archive previews. Other package selections retain their prior
network behavior pending individual review of runtime use and launch paths. YAML
Language Server and the VS Code JSON language server retain network access
because their default schema features can download catalogs or schemas. Prisma
Language Server also remains unwrapped because it can delegate work to a project
Prisma CLI.

The expanded local-tool selection also covers supported Wayland clients and
their service or autostart launch paths. The wrapper rewrites desktop entries
that embed an original store-absolute executable path. The flake development
shell continues to select its own tools for development workflows.

The Home Manager development profile now selects `antigravity-cli` from the
pinned unstable package set instead of the FHS-wrapped Antigravity IDE. The IDE
inventory entry is retained as retired history; the CLI is a new pending
identity.

The 2026-12-07 NixOS review added the previously missing earlyoom package row.
Its root service now uses systemd `PrivateNetwork`, preserving its ability to
inspect and kill host processes. Current counts are 228 eligible, 133 context
only, and 22 retired. System session roots, authentication and network services,
and data-only packages do not use the executable Bubblewrap helper.

The former Nur audit queue and its Home Manager timer were retired on
2026-12-07. Its one option and its Diffutils and util-linux selections remain in
the JSON as retired history. Codex now monitors one sandboxed Kimi session and
one sandboxed OpenCode session concurrently in Herdr, each auditing a different
entity. The queue first visits entities with no audit by any agent from P3 to
P0, then current identities without completed primary coverage. Each entity gets
its own workspace and session.

On 2026-12-08, Cindy was removed from the Home Manager package list and local
overlay. Its recipe, legacy skill discovery link, and Cindy-specific GNOME
Keyring setup were removed. The Cindy package and definition, keyring option,
and selected GCR and GNOME Keyring package rows remain retired in JSON with
their audit history. The queue then had 225 eligible entities and 31 retired
rows.

On 2026-12-08, the OpenCode option was added to install the shared global
`AGENTS.md` at its XDG configuration path. The queue now has 226 eligible
entities and 31 retired rows.

On 2026-12-08, the desktop module re-declared GNOME Keyring for the Sway
session. `services.gnome.gnome-keyring` now supplies the Secret Service, and
greetd's `login`-based PAM rules unlock the account keyring at login. The GCR
and GNOME Keyring package rows left retirement and are pending re-audit under
nixos-26.11; the former keyring option row and its file remain retired. The
queue now has 228 eligible entities and 29 retired rows.

The shared global `AGENTS.md` now detects Herdr-managed panes through Herdr's
native `HERDR_ENV=1` marker and directs first-time agent interaction to
`herdr --skill`. The Codex, Kimi Code, and OpenCode option rows remain pending
re-audit for the changed shared instructions.

On 2026-12-10, the Herdr Home Manager module added stable nixpkgs `herdr-core`
for the iOS companion app. Its SSH-backed terminal runtime is separate from the
existing Herdr TUI server. The package row is pending audit; this declaration
change did not authorize an audit. The current queue has 229 eligible entities,
131 context-only entities, and 29 retired rows.

The NixOS SSH option now enables key-only OpenSSH for the owner. Its port is
exposed only on the Wi-Fi interface for the Herdr iOS connection. The new SSH
option and the changed networking and OpenSSH package identities are pending
audit; their prior partial reports remain in the inventory. The queue now has
230 eligible entities, 131 context-only entities, and 29 retired rows.

The OpenCode sandbox now exposes the installed global `AGENTS.md` read-only
inside its private XDG configuration root, alongside the existing skills bind.
The `module/home/options/scripts.nix` row is pending re-audit for the changed
launcher artifact.

The first Herdr Kimi review completed for the recorded Papirus 20250501
artifact. Reconciliation against the locked stable nixpkgs revision found that
the current declaration selects 20260801. The 20250501 report remains linked as
historical evidence; 20260801 is pending its own audit.

The Omasend GUI trial and its dedicated Native Shell build tool were retired on
2026-12-18. The 2026-12-03 Codex report for Omasend source `6063a12` remains
linked in the inventory.

The audio option no longer enables PipeWire's deprecated global JACK library
path. No repository-managed JACK client currently requires the `pw-jack`
wrapper; the audio option's content identity is updated without changing queue
counts.

The Codex command-rules option and its two managed rule files were retired on
2026-12-08. Codex now uses automatic approval review by default. The former
installed rule files are archived during Home Manager activation, and the option
remains in the inventory as retired audit history. Current counts are 230
eligible, 131 context only, and 26 retired.

The NixOS boot option now installs a `win11` launcher that arms systemd-boot's
one-shot entry for the auto-detected Windows Boot Manager. The launcher writes
neither the firmware boot order nor `BootNext`, and the option's changed module
identity is pending re-audit. No entity is added, so the queue counts are
unchanged.

The local Sarasa Fixed SC derivation packages upstream's dedicated
`SarasaFixedSC-TTF` v1.0.44 archive directly. The definition and package rows
are pending re-audit under the new identities; earlier reports remain
historical. No entity is added or retired, so the queue counts are unchanged.

On 2026-12-10, Pi Coding Agent 1.6.1 was declared from the pinned unstable
package set. Its module keeps the mutable agent directory in XDG configuration,
deploys the shared `AGENTS.md`, and extends the shared skill discovery links to
Pi's agent directory. The module and package rows are pending audit; this
declaration change did not authorize an audit. The queue now has 232 eligible
entities, 131 context-only entities, and 29 retired rows.

On 2026-12-11, Pi Coding Agent gained a trusted `pi-sandbox` launcher and a
polkit-confirmed `pi` wrapper, matching the other installed coding agents. The
new launcher shares the common Bubblewrap policy and mounts Pi's agent directory
as its writable state. The module row remains pending under its new digest. No
entity is added or retired, so the queue counts are unchanged.

On 2026-12-12, Grok Build was removed from the declared configuration, including
its package, Home Manager option, launchers, sandbox, polkit action, XDG state,
and skill discovery link. The module and package inventory rows are retired;
their audit history and reports remain preserved. The current queue has 225
eligible entities, 131 context-only entities, and 38 retired rows.

On 2026-12-11, the Home Manager Nushell profile was reduced to the
`desktop_notifications` plugin after shell-history review. The unused `formats`,
`hcl`, `polars`, `query`, and `skim` package rows were retired. Reconciliation
also marked `semver` retired from its earlier 2026-12-02 removal. The current
queue has 226 eligible entities and 35 retired rows.

On 2026-12-11, Crush 0.104.0 was selected from the pinned unstable package set.
Home Manager installs shared global instructions and skill discovery, a
polkit-confirmed direct launcher, and the trusted `crush-sandbox` launcher with
a private XDG root. The module and package rows are pending audit; this
declaration change did not authorize an audit. The current queue has 228
eligible entities, 131 context-only entities, and 35 retired rows.

On 2026-12-11, NixOS privilege elevation moved to systemd `run0`, with
`security.sudo.enable = false`; the editor's privileged-save mapping now pipes
through `run0`. The `sudo` package row is retired with its prior partial audit
history preserved. The systemd package row now includes run0's selected
privilege-elevation path and is pending re-audit for that changed context.
Current counts are 227 eligible, 131 context-only, and 36 retired.

On 2026-12-11, the Fcitx Qt wrapper helper and all callers were removed after
Anki, Calibre, and WeChat passed native input checks; WPS also did not trigger
Fcitx with the override enabled. Its inventory row is retained as retired audit
history. The queue now has 227 eligible entities, 130 context-only entities, and
37 retired rows.

On 2026-12-13, qBittorrent was removed from the declared configuration, along
with its Home Manager selection, rendered desktop entry and autostart, package
repository mapping, and package-maintenance report rows. Its inventory row was
deleted rather than retained as retired because it had no recorded audit result,
report, or ledger entry, so no audit history was lost. The current queue has 224
eligible entities, 131 context-only entities, and 38 retired rows.

Home Manager installs network-isolated libsecret for GNOME Keyring. The host
GitHub CLI wrapper and shared sandbox launcher look up separate credentials. The
host wrapper, sandbox credential handoff, and isolated Git settings are part of
the launcher option's audit scope. The current queue has 226 eligible entities,
131 context-only entities, and 38 retired rows. The mpvpaper GUI package is
declared through the Home Manager desktop clients and uses the private-network
wrapper because the dynamic wallpaper command selects only local video files.

## Release and package-set identity

The current flake targets host release `nixos-26.11`. Its locked stable
`nixpkgs` revision is `8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`; the separate
`nixos-unstable` package set is locked at
`e713fda5ec9fad59317d86214b1ee646a11896ea`. These revisions identify the
snapshot and are recorded as provenance for each future audit. The audit key
starts with the host release, then the entity version and its relevant source,
recipe, patch, dependency, and configuration identity. A lock update alone does
not require repeating an audit when those entity inputs remain identical. The
move to `nixos-26.11` invalidates current coverage keyed to `nixos-26.05`; the
inventory's dated 26.05 results are historical evidence and affected entities
are pending re-audit for this release. Release changes or changes to relevant
entity inputs require re-audit. Time elapsed by itself does not; this avoids a
calendar-driven repeat within a release. Historical reports retain their
original, narrower identity claims.

The 14 currently selected local recipes called with `final.callPackage` use the
stable package set. Cindy and Kimi Code use `unstablePackages.callPackage`. The
local Kimi Code recipe pins upstream CLI 2.9.0 at
`914549ff404ade6c8ff5d55ad23c8d9c4fbf3e58`; earlier 2.8.1 reviews remain
historical and do not cover this source and dependency identity.
`local.zhongdou-sans` selects an external flake package whose `nixpkgs` input
follows stable. The dormant `home/pkgs/zhongdou-sans.nix` release recipe builds
the same font bytes from v3.001 and installs the upstream OFL 1.1 notice.
Options can also use unstable packages, so each option audit must record its own
supplying package sets and package versions. An option without a package version
uses its content and owned-artifact digests. A local recipe's version string
containing `unstable` does not by itself mean the recipe uses the
`nixos-unstable` package set.

[inventory.json](inventory.json) records full module/definition SHA-256 digests,
package store paths, declaration locations, variants, the lock digest, and owned
artifact digests and upstream maintenance assessments. The rendered view uses
digest prefixes for readability. This snapshot reflects the working tree,
including pre-existing local edits, rather than proving which generation is
active. Refresh the JSON and affected explanatory text when declarations or
owned artifacts change; preserve retired rows and audit history on later
updates. For an entity that has never been audited, replace its old version and
identity with the latest values without recording interim changes. Keep audited
identities and results in the ledger and reports.

File digests include comments. A comment-only edit changes the recorded file
identity even when the evaluated settings stay the same. Prior reports remain
attached to the bytes reviewed at the time.

Each JSON entity records audit date, audited identity, and coverage status. A
dash means no audit is recorded. See [ledger.md](ledger.md) for the evidence and
completion requirements.

Audit report attribution belongs in each entity's optional `reports` list in
`inventory.json`. Each entry names the agent and model, report link, audited
identity, date, and result. Record Kimi Code CLI and OpenCode as distinct
primary agents. Keep separate entries for any independent Codex review of an
entity; one worker's report never becomes evidence for another's review.
Existing audit links without a `reports` list are historical Codex reviews, as
confirmed by the user. Preserve their original ledger and report links when
adding a primary-agent entry to an existing entity. The rendered recorded status
describes the linked audit; a completed Codex status does not remove that entity
from the primary queue.

## View the inventory

Run `nur inventory` to generate and open an offline web page from
[inventory.json](inventory.json). Its searchable table combines audit status,
attributed report links, and maintenance information for each entity. Select a
column heading to sort it, or an entity ID to expand its full details inside the
table. Maintenance sorts by monthly health score. Use `nur inventory --no-open`
to generate it without opening a browser, or `nur inventory --output <path>` to
choose a new HTML file. The JSON file is the sole row-level source; this
document records scope and interpretation.

On 2026-12-14, the coding-agent configuration moved to
[`home/modules/agents.nix`](../home/modules/agents.nix). The former options
remain in the inventory as retired history. Grok Build returned from the pinned
unstable package set. The renamed sandbox launchers verify a public GitHub
origin, and the system polkit actions for launching agents were removed.

Agent Usage now installs from upstream `senna-lang/herdr-agent-usage` at the
pinned v0.5.31 commit instead of the temporary user-owned fork. That release
contains the Kimi quota collector merged in
[#174](https://github.com/senna-lang/herdr-agent-usage/pull/174), which derives
the managed credential from the configured base URL and OAuth host. The
temporary fork row in the 2026-12-02 report is resolved.

`agent-usages` checks Kimi's managed credential through the native SDK when the
collector reports a login problem. The local Kimi patch exposes the SDK's
non-interactive OAuth renewal to the reporter. Renewal uses Kimi's credential
lock and runs alongside the other provider checks. After retrying the quota
lookup, the reporter distinguishes SDK-confirmed login requirements from renewal
and collection failures.

On 2026-12-15, Home Manager replaced Photocraft with Pinta 3.1.2 as the image
editor. The Photocraft package row remains retired history, and the new Pinta
declaration is pending audit; the declared-package queue count is unchanged.

The Kimi launcher selects K2.8 Preview with high reasoning. The Grok launcher
selects Grok 4.7. These are launcher settings for the existing pinned packages.

Antigravity CLI retains its pinned package and uses a launcher that projects its
XDG directories onto the native Gemini paths. The launcher reads its Gemini API
key from GNOME Keyring. Home Manager seeds the provider default in writable CLI
state when settings are absent. Antigravity saves workspace trust in that file.

The `gemini` launcher now selects Gemini 3.8 Flash through Antigravity CLI. It
shares the managed provider settings and Keyring entry with `agy` and uses its
own sandbox state. Luna, Terra, and Sol forward to the native Codex CLI. Crush
remains available through its own command.

The sandbox accepts `/var/empty` as a read-only workspace for smoke tests.
Public GitHub origin verification applies to repository workspaces.

Agent launchers suppress release checks through their supported controls. The
Crush package uses a local patch to skip its background CLI release check.

Both the Ironbar user service and the Home Manager profile select the patched
Ironbar 0.19.1 package. The patch preserves a replacement GDK monitor that
arrives before Ironbar processes removal of the previous Wayland output.

The shared agent instructions use a local, network-disabled command to format
the per-prompt skills footer. The caller reports which skills it applied.

The NixOS keyd service and its Space tap/hold layer were retired after the remap
interfered with ordinary Space input. The Home Manager XDG option owns Sway's
first-window Herdr launcher, which uses `flock` and Sway IPC to serialize
terminal launches.
