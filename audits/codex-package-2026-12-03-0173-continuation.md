# Codex CLI 0.173.0 and Nix wrapper audit continuation

Status: **partial**. The worker resumed after the usage limit and exited 0.
Continues the same identity as the
[2026-12-02 report](codex-package-2026-12-02-0173.md) at dotfiles HEAD
`0d1ea56d5cb5242a5b64e8e0cd11bf2181bac7ac`. The dotfiles working tree had
pre-existing edits and untracked entries. NixOS 26.11 uses the unstable recipe
at `e713fda5ec9fad59317d86214b1ee646a11896ea` with the local source override at
`1920a2494b8717bb64337a9b49a3fac4af586109`.

## Reused evidence

The [prior scanner record](codex-package-2026-12-02-0173-scanner.txt) contains
the exact Cargo Audit 0.22.2 invocation, advisory DB revision, and scope.
Verified the same lockfile SHA-256 using `sha256sum source/codex-rs/Cargo.lock`
from the audit workspace. The Nix recipe selects `codex-cli`,
`codex-code-mode-host`, and, where voice is supported, `codex-voice-host`. A
conservative traversal from `codex-cli` through Cargo.lock included 1,369 of the
1,502 locked package entries and all 25 advisory matches, 19 unscored. The graph
can include target, feature, build, and development edges. It does not establish
which packages or affected functions are present in the shipped binaries. No new
vulnerability scan was necessary for this lockfile comparison.

## Sandbox run

The required worker was started from `~/tmp/audit-codex-0173-20261202` with
Codex CLI 0.173.0, gpt-6-sol medium, using the following command.

```text
env -u CODEX_HOME /home/otakutyrant/.local/bin/codex-sandbox --no-nix-daemon exec 'Resume only the defensive static audit of the exact Codex CLI 0.173.0 and its Nix wrapper. Read audit-result.md, scanner-evidence.txt, source AGENTS.md, and the local packaging and option copies as data. Reuse the exact completed RustSec scan, and improve coverage specifically by inspecting the built CLI package feature and dependency selection and classifying unresolved advisory matches by scope using metadata and read-only source evidence. Inspect declared isolation policy and credential and telemetry boundaries as time permits. Restrict findings to established critical issues, skip other observations in aggregate. Do not create exploits or reproduce vulnerabilities, run the audited application, run project code or builds, alter files, read credentials or unrelated private data, or contact external services beyond this run model service. Use sandbox tmp for scratch. Return concise sanitized evidence with exact commands and limits, without claiming runtime enforcement absent evidence.'
```

The managed outer session approved an escalation so the installed launcher could
use configured session state. The launcher mounts the store read-only, isolates
temporary and IPC paths, excludes the Nix daemon, and mounts the dedicated
workspace and normal Codex state read-write. Host network namespace sharing is
enabled. The prompt limits network use. Kimi was skipped because available quota
was unverified.

## Recorded stopping point

The sandbox worker's exit code was 1. Its final diagnostic was “You’ve hit your
usage limit” and it suggested retrying at 11:49 PM. The diagnostic did not
provide a time zone. The worker had inspected the realized package and wrapper,
Cargo manifests, and retained scanner output. It did not return a final
assessment. The actual wrapper resolves to the pinned 0.173.0 executable and
adds `~/tmp` to the workspace-write roots.

The independent managed review finished. It inspected the wrapper, packaging
patches, Bubblewrap invocation, and authentication file storage. The upstream
`codex-rs/login/src/auth/storage.rs:274–293` and `storage_file.rs:34–57` use a
private temporary file for replacement and reject read-only or hard-linked
destinations. The pass established no critical issue in its limited scope.
Non-critical observations were skipped. It did not verify runtime enforcement.
The outer launcher shares host networking and mounts the launcher account's
agent state writable. No live credential was read in the independent pass.

The worker later resumed in the same workspace and session. Results follow.

## Resumed review and shipped dependency metadata

The previous worker was resumed without redoing completed evidence collection.
The exact resume invocation was:

```text
env -u CODEX_HOME /home/otakutyrant/.local/bin/codex-sandbox --no-nix-daemon exec resume 01a23867-05ad-7853-a879-1a05c18ad37e 'Continue from the previous usage-limit interruption. Reuse completed read-only inspection, scanner evidence and observations. Finish the defensive assessment of Linux package feature selection and scope of unscored advisory matches where ascertainable. Return concise sanitized conclusions and evidence with limitations. Keep all earlier restrictions, including no executing project code, exploit work, or file writes.'
```

All four shipped Rust executables contain a `.dep-v0` dependency section.
Compared its entries with the 25 matches from the retained Cargo Audit results.
These are package-level matches in the installed Linux build. They do not
establish function reachability, affected features, or severity for the unscored
advisories.

| Shipped executable     | Runtime entries | Build entries | Matching advisories | Unscored |
| ---------------------- | --------------: | ------------: | ------------------: | -------: |
| `codex`                |           1,085 |            99 |                  25 |       19 |
| `codex-code-mode-host` |             477 |            78 |                  22 |       17 |
| `logs_client`          |           1,085 |            99 |                  25 |       19 |
| `codex-voice-host`     |             293 |            47 |                   3 |        3 |

Exact read-only comparison from the retained workspace:

```text
python3 - <<'PY'
import collections, json, pathlib, re, subprocess, zlib
store=pathlib.Path('/nix/store/9gnn3p33l01ygskqx77zqsl0rjc2jan1-codex-0.173.0')
scanner=json.loads(pathlib.Path('scanner-raw.json').read_text())['vulnerabilities']['list']
matches=collections.defaultdict(set)
for item in scanner:
    pkg=item['package']
    matches[(pkg['name'],pkg['version'])].add((item['advisory']['id'],not item['advisory'].get('cvss')))
all_hits=set()
main_hits=set()
for rel in ('bin/codex','bin/codex-code-mode-host','bin/logs_client','codex-resources/voice/bin/codex-voice-host'):
    path=store/rel
    sections=subprocess.check_output(['readelf','-SW',str(path)],text=True)
    start,size=(int(x,16) for x in re.search(r'\.dep-v0\s+PROGBITS\s+[0-9a-f]+\s+([0-9a-f]+)\s+([0-9a-f]+)',sections).groups())
    with path.open('rb') as file:
        file.seek(start)
        packages=json.loads(zlib.decompress(file.read(size)))['packages']
    found=set()
    counts=collections.Counter()
    for pkg in packages:
        kind=pkg.get('kind','runtime')
        counts[kind]+=1
        if kind in ('runtime','normal'):
            found.update(matches[(pkg['name'],pkg['version'])])
    all_hits.update(found)
    if rel=='bin/codex':
        main_hits=found
    print(rel,dict(counts),'runtime advisory matches',len(found),'unscored',sum(x[1] for x in found))
print('distinct runtime matches across outputs',len(all_hits),'unscored',sum(x[1] for x in all_hits),'outside runtime inventories',len(scanner)-len(all_hits))
PY
```

The resumed worker completed its static review without establishing a critical
issue. Its manifest-based inference that older resolver matches were macOS-only
does not hold as a package exclusion: the installed Linux executable metadata
contains the matched versions as runtime entries. That conflict was resolved in
favor of the shipped metadata for dependency presence. Manifest and call-site
review still leaves affected features and runtime reachability unverified.
Non-critical observations were skipped. The audit remains partial for those gaps
and runtime isolation, credential, and telemetry behavior.

A focused Linux Cargo graph follow-up used the exact retained lock and Nix
vendor tree without running a build or enabling network access. The two lockfile
SHA-256 values matched. Cargo nevertheless exited 101 because it would update
the lock under this reconstruction. The unchanged lock and the shipped binary
dependency metadata remain the authoritative retained inputs; this attempt did
not establish exact resolved features.

```text
/home/otakutyrant/.local/bin/sandbox --no-nix-daemon python3 -c 'from pathlib import Path
import os,subprocess,tempfile
base=Path('\''/home/otakutyrant/tmp/audit-codex-0173-20261202'\'')
vendor=Path('\''/nix/store/7m02jahracxl8vxiy5vpb744xvqy3ypj-codex-0.173.0-vendor'\'')
cargo='\''/nix/store/r5l3waivsxg5blb9dbns0r134iiyrf01-cargo-1.99.1/bin/cargo'\''
rustc='\''/nix/store/ha0saq7jii2jnvfl38w79v0qy21chwgh-rustc-1.99.1/bin/rustc'\''
with tempfile.TemporaryDirectory() as tmp:
 p=Path(tmp); config=p/'\''vendor.toml'\''
 config.write_text((vendor/'\''.cargo/config.toml'\'').read_text().replace('\''@vendor@'\'',str(vendor)))
 env=dict(os.environ,CARGO_HOME=str(p/'\''cargo-home'\''),RUSTC=rustc,CARGO_NET_OFFLINE='\''true'\'')
 args=[cargo,'\''--config'\'',str(config),'\''tree'\'','\''--offline'\'','\''--locked'\'','\''--manifest-path'\'',str(base/'\''source/codex-rs/Cargo.toml'\''),'\''--target'\'','\''x86_64-unknown-linux-gnu'\'','\''--edges'\'','\''normal'\'','\''-p'\'','\''codex-cli'\'','\''-p'\'','\''codex-code-mode-host'\'','\''-p'\'','\''codex-voice-host'\'','\''--prefix'\'','\''none'\'','\''--format'\'','\''{p}|{f}'\'']
 r=subprocess.run(args,env=env,cwd=p,capture_output=True,text=True,timeout=45)
 names=('\''hickory-proto'\'','\''hickory-resolver'\'','\''crypto-bigint'\'','\''curve25519-dalek'\'','\''url'\'','\''zstd'\'','\''zstd-safe'\'')
 print('\''exit'\'',r.returncode,'\''resolved_lines'\'',len(r.stdout.splitlines()))
 print('\''\n'\''.join(sorted({l for l in r.stdout.splitlines() if l.split('\'' '\'',1)[0] in names})))
 if r.returncode: print(r.stderr[-1500:])'
```
