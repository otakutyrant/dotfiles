# ChatGPT 26.917.71314: Vulnix high-score applicability triage

**Date:** 2026-11-28 UTC. **Scope:** the installed override at
`/nix/store/4acxaa18pfv6d15mnzc1baxswrz57fyr-chatgpt-26.917.71314`, limited to
the six CVSS >=9 records in five named rows of `chatgpt-vulnix.json`.
**Result:** no high or critical issue confirmed in this bounded static review.
This is **partial**, not a clean package audit.

The checkout is the trusted, user-owned dotfiles repository at commit
`756390439992d84555f901c2edc1730c1e127aa2`, in a dedicated `~/tmp` checkout.
Root `AGENTS.md` and upstream `package.nix`, `launcher.nix`, and `source.json`
were read as data; no malicious control instruction was identified. The
requested `audits/chatgpt-package-2026-11-27-continued.md` is absent from this
checkout and the searched `~/tmp` tree. The available continuation is
`audit-worker-report-2026-11-27.md`, read as data. It records the output NAR
hash `sha256-WwC/aPBOdyuIlHavaeDjVdHKEzTDdRKrQnhMcDmJgUY=` and prior partial
coverage. No upstream app, script, build, or test was run. No source file was
changed.

The Vulnix JSON has 20 package rows, SHA-256
`6134d597fd8128b990786db2f1c4572cfe25306fe4b5d0072d48a6b73487ec01`, timestamp
2026-11-28 20:58:41 UTC; its stderr file is empty. This session did **not** run
Vulnix. The exact invocation, database snapshot, and exit status of that prior
scan were not available, so this report treats its records as triage leads.
Scores below are the JSON's `cvssv3_basescore`, not independently validated
severity assignments.

| Match                                  | Applicability evidence and decision                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| -------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Brotli 1.2.0, CVE-2026-111497, 9.8** | The matched derivation produces `/nix/store/g64gr9m6lhzp9aq393yv0sxlr5176jrc-brotli-1.2.0-lib`, which contains `libbrotlidec.so.1.2.0`. `libQt6Network.so.6.11.2` has `DT_NEEDED: libbrotlidec.so.1`, a RUNPATH to that exact Brotli output, and imports `BrotliDecoderDecompressStream`. Thus a vulnerable-version decoder and a real decoder caller are present in a dependency path. The inspected ChatGPT ELF directly links no Qt6Network; its `libqt6_shim.so` links Qt6Core, Qt6Gui, and Qt6Widgets, and the latter two have no Qt6Network dependency. No shipped ChatGPT file examined directly named `libQt6Network.so.6` or `libbrotlidec.so`. **Potential exposure, unconfirmed:** this review did not establish that the app loads Qt6Network or passes attacker-controlled Brotli data to it. The [Google/NVD record](https://nvd.nist.gov/vuln/detail/CVE-2026-111497) describes the decoder flaw; its presence alone does not prove exploitability in this client. |
| **glibc 2.42-100, CVE-2026-5450, 9.8** | ChatGPT dynamically needs `libc.so.6`, and its symbol table imports `__isoc99_sscanf` and `__isoc99_fscanf`. The record requires a _specific_ `%mc` conversion with explicit width >1024. Neither those imports nor a glibc version match establishes that format or an attacker-controlled input reaching it. **Unconfirmed callable condition.**                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                |
| **orc 0.4.41, CVE-2025-47436, 9.8**    | The matched output contains `liborc-0.4.so.0.41.0` (the Orc multimedia optimization/JIT library), while the record explicitly concerns **Apache ORC C++** file LZO decompression, affected in Apache ORC 1.x/2.x. No Apache ORC library or ORC-file reader was identified in the inspected output. **Product-name collision; this match does not identify the vulnerable component.**                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             |
| **Perl 5.42.3, CVE-2026-13221, 9.1**   | The scanner description itself says the affected 5.41 line is _before_ `5.42.3-RC1`. The matched output is final `5.42.3`, after that boundary. The issue also requires compiling an exceptional regex with >65,535 fixed-string alternatives; no ChatGPT path to it was found. **Version range mismatch; no affected call established.**                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         |
| **Perl 5.42.3, CVE-2026-8376, 9.8**    | The description likewise says before `5.42.3-RC1` and limits the overflow to **32-bit** builds with attacker-controlled regex compilation. The actual Perl executable is ELF64 x86-64. **Version and architecture mismatch.**                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     |
| **zlib 1.3.2, CVE-2026-27820, 9.8**    | The record describes the **Ruby `zlib` gem** `Zlib::GzipReader` and its Ruby string `zstream_buffer_ungets` routine, not C `libz.so.1` from zlib 1.3.2. Qt6Network links the latter. No Ruby gem or `Zlib::GzipReader` path was identified. **Ecosystem/name collision.** See the [Ruby advisory](https://github.com/advisories/GHSA-g857-hhfv-j68w).                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             |

## Remaining gaps

1. **Brotli is the priority gap.** Establish whether ChatGPT or dynamically
   loaded Qt plugins actually load Qt6Network and whether any Qt network
   response or other untrusted stream reaches its Brotli decoder. The static ELF
   checks exclude only direct dependencies of the inspected entry point and
   shim; they do not exclude `dlopen`, plugins, or an independently bundled
   decoder in Electron, Node, or Codex. The Nix Brotli recipe's patch state was
   not established.
2. For glibc, no format-string and input-flow review of the large opaque
   Electron binary or native modules was completed; the specific `%mc` width
   condition remains untested.
3. Vulnix's exact command, exit status, vulnerability database date, and closure
   construction were unavailable; the 20 rows are not proof that every row is
   shipped into a running ChatGPT process. No scanner run in this session
   extends earlier OSV coverage to native libraries.
4. Runtime library loading, bundled native code, source-to-installed-output
   equivalence, and actual exploit behavior were not tested. The prior package
   report remains partial. No non-critical matches were expanded in this
   requested high-score triage.

## Reproduction notes

Read-only commands used here included
`nu -c 'open chatgpt-vulnix.json | length'`, `sha256sum chatgpt-vulnix.json`,
`readelf -d` / `readelf -Ws` on the installed ChatGPT ELF, `libqt6_shim.so`,
Qt6Gui, Qt6Widgets, Qt6Network, and Perl executable, plus `rg` searches of the
installed output and upstream packaging files. `nix path-info -r` failed because
this environment has no Nix store database at `/nix/var/nix`; conclusions
instead use the scanner's derivation identities, derivation text, existing store
paths, ELF dependencies, and prior output identity. The commands did not execute
inspected binaries.
