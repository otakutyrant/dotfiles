# Cindy installed package continuation — partial

**Entity:** `package/cindy`, international edition 0.1.121. **Host release:**
`nixos-26.05`. **Date:** 2026-11-27 CST (scan 2026-11-26 UTC). **Status:**
partial. The current trusted dotfiles commit is
`756390439992d84555f901c2edc1730c1e127aa2`; `home/pkgs/cindy.nix`, its selection
in `home/modules/development.nix`, and `flake.lock` were unmodified when
checked. The stable nixpkgs revision is
`cd4ea8d57de16f4810bc5f14207bac45fbf19f67`. The selected recipe pins the
international `.deb` at `sha256-t1ZmPD8w1s+KddTY6jgzaEJomlBLaC1ixt09a6AeBmM=`;
the previously verified installed output is
`/nix/store/8p40ssh2qz4vdyc6pj3y0fc10h297zby-cindy-0.1.121`, NAR hash
`sha256-M1gwWdxBqty1JZgwXl0Zz1vQjHGLNVOC4DO/KzLzCsQ=`. This continues the
[2026-11-17 partial package review](cindy-package-2026-11-17.md) and retains its
static-surface limits.

## Scan and HIGH lead triage

The required trusted `codex-sandbox --no-nix-daemon exec` worker ran in the
retained dedicated `~/tmp/dotfiles-audit-cindy-package-20261117` checkout. A
separate `~/tmp/dotfiles-audit-cindy-20261127` checkout was created to verify
current committed identity and hold copied prior SBOM inputs. The worker reran
Trivy 0.72.0 against the CycloneDX SBOM derived from the installed ASAR
manifests; the exact command, exit 0, timestamps, and cache metadata are in
[scanner evidence](cindy-package-2026-11-27-continued-scanner.txt), with
[machine results](cindy-package-2026-11-27-continued-scanner-raw.json). It
matched 150 Node package identities and reported 21 HIGH, 22 MEDIUM, 4 LOW, and
0 CRITICAL records. The database was updated 2026-11-17 and had passed its
`NextUpdate` by this run, so these are a reproducible snapshot, not a current
comprehensive advisory assessment. Prior review checked that the 149
named/versioned ASAR package manifests were represented in the SBOM. That
establishes manifest identity coverage, not executable reachability, bundled
native-library versions, or exploitability.

The following are the **21 scanner HIGH leads**. “Present” means the named
package/version appears in the installed ASAR manifest-derived SBOM; no row is a
confirmed exploitable Cindy vulnerability. The specific vulnerable function,
attacker-controlled input route, and app-side call path remain unverified unless
stated otherwise.

| #   | Advisory            | Shipped manifest         | Applicability judgment                                                   |
| --- | ------------------- | ------------------------ | ------------------------------------------------------------------------ |
| 1   | CVE-2026-102276     | `brace-expansion` 1.1.16 | Present; crafted-pattern route not established.                          |
| 2   | CVE-2026-102278     | `brace-expansion` 1.1.16 | Present; crafted-pattern route not established.                          |
| 3   | CVE-2026-14257      | `brace-expansion` 1.1.16 | Present; crafted-pattern route not established.                          |
| 4   | CVE-2026-69152      | `brace-expansion` 1.1.16 | Present; crafted-pattern route not established.                          |
| 5   | CVE-2026-102276     | `brace-expansion` 2.1.2  | Present; crafted-pattern route not established.                          |
| 6   | CVE-2026-102278     | `brace-expansion` 2.1.2  | Present; crafted-pattern route not established.                          |
| 7   | CVE-2026-14257      | `brace-expansion` 2.1.2  | Present; crafted-pattern route not established.                          |
| 8   | CVE-2026-69152      | `brace-expansion` 2.1.2  | Present; crafted-pattern route not established.                          |
| 9   | GHSA-rgj7-g3m4-5g8c | `sharp` 0.35.3           | Present; affected libheif version and image-input route not established. |
| 10  | GHSA-wq5f-xc86-pv6w | `sharp` 0.35.3           | Present; affected librsvg version and SVG-input route not established.   |
| 11  | CVE-2026-109383     | `undici` 6.27.0          | Present; affected Agent TLS-option path not established.                 |
| 12  | CVE-2026-109869     | `undici` 6.27.0          | Present; excessive-encoding response path not established.               |
| 13  | CVE-2026-19534      | `undici` 6.27.0          | Present; WebSocket subprotocol path not established.                     |
| 14  | CVE-2026-87018      | `undici` 6.27.0          | Present; TLS renegotiation path not established.                         |
| 15  | CVE-2026-109383     | `undici` 8.7.0           | Present; affected Agent TLS-option path not established.                 |
| 16  | CVE-2026-109829     | `undici` 8.7.0           | Present; cross-origin redirect cache path not established.               |
| 17  | CVE-2026-109869     | `undici` 8.7.0           | Present; excessive-encoding response path not established.               |
| 18  | CVE-2026-13697      | `undici` 8.7.0           | Present; malformed Cache-Control path not established.                   |
| 19  | CVE-2026-19534      | `undici` 8.7.0           | Present; WebSocket subprotocol path not established.                     |
| 20  | CVE-2026-84961      | `undici` 8.7.0           | Present; affected BalancedPool TLS-option path not established.          |
| 21  | CVE-2026-87018      | `undici` 8.7.0           | Present; TLS renegotiation path not established.                         |

No malicious behavior or critical issue was established in the inspected scope.
The 26 MEDIUM/LOW records were skipped in aggregate. The HIGH records are
unresolved leads: scanner package matching and severity do not establish that
Cindy invokes the vulnerable paths or accepts attacker-controlled input there.
The prior report's Electron main-window, webview IPC, updater and `pkexec` paths
also require further trust-boundary verification. No app, installer, package
lifecycle script, or upstream code was executed on the host. Kimi was skipped
because no pre-existing quota availability evidence was available; no quota
probe was spent. The workspace remains retained while this entity is partial.
