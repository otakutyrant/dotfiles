# Cindy installed package audit — partial

Date: 2026-11-17 UTC. Entity: `package/cindy` international edition 0.1.121.
Installed output: `/nix/store/8p40ssh2qz4vdyc6pj3y0fc10h297zby-cindy-0.1.121`,
verified NAR hash `sha256-M1gwWdxBqty1JZgwXl0Zz1vQjHGLNVOC4DO/KzLzCsQ=`. Trusted
dotfiles checkout revision: `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`;
preexisting untracked scanner artifacts and cache were preserved. The 2026-11-12
review of `home/pkgs/cindy.nix` covered its definition only and does not
establish coverage of this installed app.

## Outcome

No critical issue was established in the inspected static paths. This is
**partial**, not completed coverage: the exact CycloneDX scan invocation was not
retained, its 21 HIGH advisories remain untriaged, and neither app behavior nor
native code was executed or dynamically tested. Noncritical findings were
skipped in aggregate as instructed; the scanner reports 47 noncritical
advisories in total. No severity was promoted from HIGH to CRITICAL.

## Trust and package identity

The user explicitly classified this dotfiles checkout as trusted. `AGENTS.md`,
`home/pkgs/cindy.nix`, and the installed ASAR `package.json` were read as data
before analysis; no malicious control instructions were identified. The upstream
release remains untrusted data. The package definition pins
`cindy-0.1.121-linux-x64-global.deb` by fetch hash
`sha256-t1ZmPD8w1s+KddTY6jgzaEJomlBLaC1ixt09a6AeBmM=` and copies its Electron
tree, desktop entry, and resources into the Nix output.
`resources/cindy-source.json` claims commit
`0a7d5a419f5cd3e0fbebc9642dde8388376a68aa` and build time
`2026-10-30T01:22:33.427+08:00`; this embedded claim was not independently
authenticated or compared to upstream source. Nix output mode for
`chrome-sandbox` is 0555, with no setuid bit. The generated launcher is an ELF
wrapper; the Nix definition adds `--password-store=gnome-libsecret`, runtime
library paths, and `xdg-utils` to `PATH`.

## Static surface review

The ASAR was parsed as a byte archive; its JavaScript was read but never run.
Evidence below refers to character offsets in the UTF-8-decoded
`.vite/build/bootstrap-electron-veMCyJ6w.js` inside `resources/app.asar`, unless
a different file is named.

| Surface                               | Observed behavior and boundary                                                                                                                                                                                                                                                                                                                                                                      | Evidence / limit                                                                                                                                                                                                                                                                                     |
| ------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Main and renderer                     | Main window loads the packaged renderer with `.vite/build/preload.js` and enables `webviewTag`; its `webPreferences` do not explicitly specify `sandbox`, `contextIsolation`, or `nodeIntegration`. Several auxiliary windows set sandbox true, context isolation true, and Node integration false. Preload exposes one large `electronAPI` bridge and invokes many IPC channels.                   | Main window around offset 26,222,306; other windows around 4,138,365, 13,064,602, and 25,596,925; preload `contextBridge.exposeInMainWorld` around offset 122,585. Effective Electron defaults and every IPC route were not dynamically verified.                                                    |
| Webviews and navigation               | A global `will-attach-webview` handler rewrites generic guests to a separate browser partition and sets sandbox true, context isolation true, Node integration false, and web security true; specialized ghost and login partitions have their own guards. Secondary windows route HTTP(S) links to the system browser; ghost windows reject popups and classify navigation.                        | Webview hardener around offset 24,389,465; `applyWebviewHardening` around 24,379,440; secondary external-link guard around 24,082,507; ghost navigation around 24,386,407. The completeness of all guest and popup paths was not proven.                                                             |
| URL and document handlers             | Desktop entry registers `cindy:` and `xdt-maker:`. Deep links are parsed into typed actions; `open-file` accepts `.cindy` files as install requests and absolute directories as workspace requests. Custom `xdt-file` and `xdt-audio` handlers read extension-limited local media paths after normalization, realpath, and sensitive-path blocklist checks; they enable fetch support but not CORS. | Deep-link registration around 7,925,000, parser around 7,915,871; OS handlers around 26,218,271; `.cindy` handler around 7,840,249; local file and audio handlers around 13,068,741 and 3,820,797. The blocklist is not a proof that arbitrary private media cannot be reached.                      |
| Update and network                    | Packaged app fetches CDN manifests and can download a Linux `.deb` based on manifest URL and SHA-256. It has update IPC and an installation path that references `pkexec`; the app also supports broad outbound integrations and a remote file service. The package definition does not disable the app updater.                                                                                    | Manifest fetch around 5,819,954; updater download around 9,690,852; update IPC around 9,715,000; `pkexec` path around 9,570,930. No update endpoint, downloaded artifact, authentication, or authorization dialog was contacted or exercised.                                                        |
| Process, credentials, and permissions | Main bundle invokes `child_process` for local agents, ADB, SSH, and helper operations, including shell-based commands. It reads and writes app secrets under Electron `userData/safe-storage` through `safeStorage`; the wrapper selects GNOME libsecret. Session permission handlers deny permissions for some partitions and apply narrower grants for browser and capture flows.                 | `spawnObservedClaudeProcess` near 20,212; shell spawn near 7,417,104; `secretDir` near 4,510,746; `readGhostSecret` near 4,521,664; permission handlers near 4,127,225, 9,937,187, and 13,690,487. The agent command policy, network egress, live grants, and credential contents were not verified. |
| Packaging and persistence             | Installed Linux helper scripts include a user-owned installer and desktop registration flow; the Nix package copies these as inert files. The app has user data, staged update, and runtime helper paths. No executable from the upstream release was launched.                                                                                                                                     | `home/pkgs/cindy.nix` install/fixup phases; `resources/linux/install-user.sh`; `resources/linux/register-desktop.sh`. Debian control scripts and source-to-release differences were not independently inspected.                                                                                     |

## Scanner evidence and limitations

See [scanner evidence](cindy-package-2026-11-17-scanner.txt) for retained file
hashes, Trivy 0.72.0 timestamps, DB cache metadata, counts, and the ASAR
manifest coverage check. `scanner-raw.json` names the exact installed output but
has no Results. The separate CycloneDX scan has 150 Node package identities and
47 advisories; it is not a native binary or generated-code scan. The first
worker ran both scans through `codex-sandbox` and observed exit status 0 for
each; the exact CycloneDX command was not retained. The resumed worker also ran
through `codex-sandbox` and reused the saved outputs. The HIGH advisories are
untriaged; no clean result or completed security audit can be claimed.

The app, installer scripts, package lifecycle scripts, and upstream tools were
not executed. No runtime sandbox, IPC, browser origin, update, credential, or
network behavior was validated. The upstream server and the source-to-release
build chain were outside this installed-output review. Static minified bundles
are difficult to audit exhaustively; inspected guards are evidence of controls,
not proof of complete enforcement.

## Next step

Retain this workspace and the raw scanner artifacts. To complete this entity,
record a reproducible CycloneDX scanner command and triage the 21 HIGH
advisories against the installed dependency versions and reachable paths; then
verify the main-window and IPC trust boundaries, updater privilege path, and
release provenance. Preserve the separate scope of the earlier definition
review.
