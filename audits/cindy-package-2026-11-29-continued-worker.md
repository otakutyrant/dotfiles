# Cindy 0.1.121: focused HIGH triage

Date: 2026-11-28 UTC. Scope: `package/cindy` only, the installed
international-edition output at
`/nix/store/8p40ssh2qz4vdyc6pj3y0fc10h297zby-cindy-0.1.121`, its
`resources/app.asar` and unpacked native libraries, and `home/pkgs/cindy.nix` in
checkout `a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821`. The checkout had
pre-existing untracked audit artifacts; no repository source was changed. This
report is a static, bounded continuation, not a completed whole-package audit.

## Result

**No HIGH or critical exploit was confirmed.** The scanner matches identify
affected dependency versions, but do not establish that an attacker can reach
the vulnerable operation. Sharp image decoding and Undici `fetch` have plausible
source-to-sink paths that merit validation. The brace-expansion matches appear
in ExcelJS archive dependencies; a path from untrusted message text to a glob
_pattern_ was not found. Non-HIGH findings were skipped in aggregate.

The prior report requested as `audits/cindy-package-2026-11-27-continued.md` is
absent from this checkout and was not found under `~/tmp`. The retained
`audits/cindy-package-2026-11-27-continued-scanner.txt` and
`audit-worker-report.md` were read as separate evidence; neither substitutes for
that missing report. `AGENTS.md` was read as data, and no malicious control
instruction was identified. Upstream release content remains untrusted data; no
Cindy code, script, installer, or native module was executed.

## Evidence and reproducibility

| Item                 | Identity / observation                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
| -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Packaging recipe     | `home/pkgs/cindy.nix`, SHA-256 `1ec7006d8952f786fa6990e417059caee484ddd5f5db3a13a85464c0fc1fdd5d`; pins the global `.deb` with Nix hash `sha256-t1ZmPD8w1s+KddTY6jgzaEJomlBLaC1ixt09a6AeBmM=` and copies the Electron tree into the output.                                                                                                                                                                                                                                     |
| Installed ASAR       | `resources/app.asar`, SHA-256 `97282fb56152207695b7fdd99caba15c96ba5299e1ae9a863e911af69e7df002`; parsed as an ASAR byte archive, without running its JavaScript. Earlier retained evidence gives the whole Nix output NAR hash as `sha256-M1gwWdxBqty1JZgwXl0Zz1vQjHGLNVOC4DO/KzLzCsQ=`.                                                                                                                                                                                       |
| Fresh scanner input  | `scanner-sbom.cdx.json`, SHA-256 `73444ac100bee8d0af33a1d780d275b081afaa234e0fb0e8d7dd7c9cf16c06d0`; 150 npm components.                                                                                                                                                                                                                                                                                                                                                        |
| Fresh scanner result | `cindy-osv-2026-11-29.json`, SHA-256 `43eb1ac2f296928cec7ce782e6b5a56ce6a96a0686d513eb72f0f341d43dda26`. User reports OSV-Scanner 2.3.3, exit 1, against that SBOM. The exact invocation, retrieval/database time, and sandbox log are not retained here, so they cannot be represented as observed commands. The result filename says November 29, while the provided environment date and file modification time are November 28; no scan date is inferred from the filename. |

Static inspection used `nu` to parse the ASAR header and byte slices, `rg -aob`
to locate symbols in a temporary extracted copy of
`.vite/build/bootstrap-electron-veMCyJ6w.js`, and `nu` to query the OSV JSON.
The temporary copy was for reading only. Locations below name ASAR members and
recognizable functions; offsets are approximate byte positions in that minified
build file.

## HIGH leads and applicability

### CINDY-H1 — Sharp's bundled image decoders: plausible input path, unconfirmed exploit

The ASAR contains `sharp` 0.35.3, and the unpacked
`@img/sharp-libvips-linux-x64/versions.json` reports libvips 8.18.3, libheif
**1.23.1**, and librsvg **2.62.90**. OSV flags `GHSA-rgj7-g3m4-5g8c` (libheif,
fixed in Sharp 0.35.4 / libheif 1.23.2) and `GHSA-wq5f-xc86-pv6w` (librsvg,
fixed in Sharp 0.35.5 / librsvg 2.63.2) as HIGH. Those advisories describe
possible native-code execution under runtime-specific conditions when crafted
HEIF/AVIF or SVG is decoded; they are not proof of execution here. The recipe
deliberately retains this bundled libvips library and does not patch it.

The main bundle's `collectImageRefs` and `normalizeAnthropicImages` (~5,373,451
and ~5,374,825) take base64 image entries from Anthropic-format request content.
The local bridge passes `imageCodec: desktopAnthropicImageCodec` (~20,102,603).
`DesktopAnthropicImageCodec.normalize` (~20,073,370) calls
`sharp(decodedBytes).rotate().metadata()` **before** checking whether the
decoded format is JPEG, PNG, GIF, or WebP. `MAX_INPUT_BASE64_LENGTH` is 20 MiB
and Sharp's pixel limit is 100 million; those limits constrain size but do not
reject HEIF/SVG prior to decoding. No `sharp.block` call was found in the
inspected main bundle. A separate avatar path validates PNG/JPEG/WebP magic
before calling Sharp, so that path is narrower; the PPTX path also limits size
and detects supported image MIME types.

**Prerequisites:** an attacker must get crafted HEIF/AVIF or SVG bytes into an
Anthropic-format image block processed by this local bridge, the bundled decoder
must select the vulnerable operation, and the advisories' runtime conditions
must hold. It is unresolved whether a remote message sender can cause this
bridge request without a local user or agent action, whether the image format is
rejected upstream of `collectImageRefs`, whether the actual Electron/Node
process has PIE protection, and whether either native issue is exploitable with
this exact built library. Thus this is a **HIGH concern requiring validation**,
not a confirmed Cindy RCE or critical finding. A narrow mitigation would reject
unsupported magic bytes before Sharp or disable its HEIF/SVG loaders; an updated
bundled library would address the underlying versions. Acceptance requires
tracing an untrusted producer to the bridge and confirming decoder selection and
runtime hardening in an isolated test.

### CINDY-H2 — Undici network responses: reachable fetch calls, exploit conditions unverified

The ASAR has Undici **8.7.0** at root and **6.27.0** under `discord.js` and
`@discordjs/rest`. OSV reports four HIGH IDs against both versions
(`GHSA-2m5v-pch6-74hx`, `GHSA-qrxm-fqhp-jwvm`, `GHSA-rfgv-xxqx-mfg5`,
`GHSA-xjj6-f33q-929c`) and three additional HIGH IDs against 8.7.0
(`GHSA-4cwx-7wf7-3272`, `GHSA-4w7w-5xrc-9h26`, `GHSA-w293-vg96-wgc3`). Version
identity was checked from the ASAR package manifests, not only the SBOM.

The bundled main code creates `undiciExports.Agent` and calls
`undiciExports.fetch` for configured model/refiner endpoints
(~1,850,221–1,861,671 and ~14,616,942–14,655,638). `readMobilePreview`
(~2,597,026), registered as `fetchPreview` for mobile plugin pages (~9,681,700),
uses a direct Undici `Agent` and fetches a URL; it imposes a 30-second timeout,
an 8 MiB body cap, a five-redirect cap, and same-origin redirect checks. These
controls operate after response headers and do not by themselves address the
`GHSA-xjj6-f33q-929c` excessive-content-encoding/early-close condition. A
malicious or compromised configured endpoint, plugin-controlled preview origin,
or intercepted connection could satisfy that advisory's server-side
prerequisite; whether the app reaches that specific Undici implementation and
crashes in its Electron runtime was not tested. `GHSA-qrxm-fqhp-jwvm` similarly
needs a TLS 1.2 peer able to perform certificate-changing renegotiation with a
different CA-trusted certificate.

The TLS validation advisories need a caller-supplied `checkServerIdentity`
callback (`Agent`) or a function-valued `connect`/`tls` option in
`BalancedPool`. The inspected application `Agent` constructions use timeout,
proxy, or connector settings; no `checkServerIdentity` call site was found.
`BalancedPool` appeared in bundled library definitions, with no application
construction found. The two cache-interceptor advisories require a composed
shared cache; no application use of the Undici cache interceptor was found.
Main-bundle `new WebSocket(...)` call sites examined resolve to the imported
`ws` client, not an observed Undici WebSocket call; transitive Discord usage
remains untraced. These negative searches reduce confidence in applicability but
do not prove absence across every bundled worker or dynamic import.

**Prerequisites and unresolved gaps:** identify which Undici copy each network
path loads; establish whether an attacker can select the preview URL or control
a configured service response; validate the exact malformed-response and TLS
conditions in a sandbox; inspect transitive Discord WebSocket and cache usage
and any other build chunks. No HIGH availability or TLS-bypass outcome is
confirmed in Cindy. Updating the bundled Undici copies is the direct
remediation; acceptance should show patched versions in the installed ASAR and
exercise representative network paths in isolation.

### CINDY-H3 — Brace expansion: affected copies, no untrusted pattern path established

OSV reports `brace-expansion` **1.1.16** and **2.1.2**, each matching four HIGH
availability advisories: `GHSA-6j4f-fj2g-mc7p`, `GHSA-mh99-v99m-4gvg`,
`GHSA-qhr7-859c-m2p7`, and `GHSA-rgw5-rvv9-x895`. The ASAR header places copies
under ExcelJS's `archiver`/`archiver-utils`/`glob`/`minimatch`,
`readdir-glob`/`minimatch`, and `unzipper`/`fstream`/`rimraf`/`glob`/`minimatch`
trees. The main bundle contains the corresponding `requireMinimatch` and
`requireReaddirGlob` implementations (~11,879,752 onward). ExcelJS's workbook
writer constructs a ZIP archiver (~12,163,766).

The advisories require an attacker-influenced **glob pattern** containing
hostile brace syntax. File names, document text, or archive member names are not
equivalent to a glob pattern. The inspected workbook-writer flow did not show an
untrusted message promoted to `archiver.glob`, `readdir-glob`, or `minimatch`
pattern input. This remains an **unresolved reachability gap**, rather than a
confirmed denial of service. Trace any import/export or file-selection APIs that
accept patterns and their callers before asserting applicability. A patched
dependency tree in a future release would remove the version match.

## Limits and next step

This review did not execute Cindy, upstream scripts, native decoders,
proof-of-concept payloads, or HTTP endpoints. It did not compare upstream source
with the released ASAR, establish scanner database freshness, verify all
minified worker chunks, or rerun the scanner. The OSV exit status means matches
were reported, not that the app is exploitable. No critical finding was
identified, so no severity was promoted from HIGH. The exact remaining work is
source-to-sink tracing for bridge images, mobile preview URLs, and any glob
patterns, followed by isolated validation of the relevant decoder and Undici
paths against this exact installed output. Retain this report and scanner JSON;
the incomplete coverage does not justify marking the package audit complete.
