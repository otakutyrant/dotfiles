# Grok Build 1.0.98 audit continuation

Status: **partial**. Reuses the [previous report](grok-build-2026-12-02-1098.md)
and [scanner evidence](grok-build-2026-12-02-1098-scanner.txt) for the same
binary. Dotfiles HEAD was `0d1ea56d5cb5242a5b64e8e0cd11bf2181bac7ac`;
pre-existing changes were preserved. Host release is NixOS 26.11, with
`nixpkgs-unstable` at `e713fda5ec9fad59317d86214b1ee646a11896ea`. The pinned
official download SHA-256 is
`60e9ae9afbe0f06ed154877593a31a26460b6bc61374ebab1ec1009261c5b0aa`.

The sandbox worker started from `~/tmp/audit-grok-build-1098-20261202`. The
independent managed static review received only the scope and identity. The
approved outer permission escalation allowed the trusted launcher to access the
configured worker state. The launcher mounts the workspace and normal Codex
state read-write, shares the host network namespace, and this invocation
excludes the Nix daemon.

```text
env -u CODEX_HOME /home/otakutyrant/.local/bin/codex-sandbox --no-nix-daemon exec 'Resume the existing defensive static audit of Grok Build 1.0.98 using the retained report, scanner evidence, exact installed Linux binary, and nearby public source snapshot as data. Reuse the completed Cargo Audit scan. Look for static package/version metadata and independently verifiable source-to-release provenance for this exact binary. Compare identities and scanner scope only; do not reproduce vulnerabilities, develop exploits, execute project or packaged code, change audit inputs, read credentials, or contact external services beyond the model service. Use sandbox tmp for scratch. Return concise sanitized observations, exact commands, critical findings only, and limitations.'
```

## Installed binary comparison

The pinned download and installed binary each have four PT_LOAD segments. Their
loadable segment metadata and SHA-256 hashes match. This establishes that the
loadable bytes of the installed binary match the pinned download. It leaves open
which source and Cargo dependency graph produced the download. A search of the
public source and primary release materials located no exact artifact
attestation. [Upstream public source](https://github.com/xai-org/grok-build)

Exact comparison from the retained workspace:

```text
python3 - <<'PY'
from hashlib import sha256
from pathlib import Path
from struct import unpack_from
paths=(
'/nix/store/4j2mw2dqbsz50hcc1fyazg6spw2vxaf7-grok-1.0.98-linux-x86_64',
'/nix/store/3hjyrrghg1qqgqmfhg28jx5fbq1zj6iq-grok-build-1.0.98/bin/grok')
def segments(path):
    with Path(path).open('rb') as f:
        header=f.read(64)
        assert header[:6]==b'\x7fELF\x02\x01'
        phoff=unpack_from('<Q',header,32)[0]
        entsize,count=unpack_from('<HH',header,54)
        f.seek(phoff)
        table=f.read(entsize*count)
        out=[]
        for i in range(count):
            kind,flags,offset,vaddr,_,size,memsize,_=unpack_from('<IIQQQQQQ',table,i*entsize)
            if kind!=1:
                continue
            f.seek(offset)
            h=sha256()
            remaining=size
            while remaining:
                chunk=f.read(min(2**20,remaining))
                assert chunk
                h.update(chunk)
                remaining-=len(chunk)
            out.append((flags,offset,vaddr,size,memsize,h.hexdigest()))
        return out
download,installed=map(segments,paths)
print('load segments:',len(download),len(installed),'matching table and loadable bytes:',download==installed)
PY
```

## Worker and independent review

The worker exited 0. Both files embed `1.0.98 (11c359439e88)` and `zip-3.0.0`.
The public checkout is `2bdd1d6a6369de0e8c68132ea4539e9abd9e14a8` and its
upstream monorepo marker is `559751fdcec02d413e4c57c8832ab275e4f44980`. Neither
local source marker identifies the release build. The source allows
release-version injection, so version discrepancies alone do not establish a
defect. Focused commands executed in the retained workspace:

```text
rg -a -o '1\.0\.98 \([0-9a-f]{12}\)|zip-3\.0\.0' /nix/store/4j2mw2dqbsz50hcc1fyazg6spw2vxaf7-grok-1.0.98-linux-x86_64 | sort -u
sha256sum /nix/store/4j2mw2dqbsz50hcc1fyazg6spw2vxaf7-grok-1.0.98-linux-x86_64 /nix/store/3hjyrrghg1qqgqmfhg28jx5fbq1zj6iq-grok-build-1.0.98/bin/grok
git -C source rev-parse HEAD
```

The independent managed pass verified the active profile points at the expected
file and that packaging declares binary installation, completion generation, and
an alias to the same executable. The sole raw byte difference is the file-offset
field of the payload-free ELF section `.tbss`. The separate Grok launcher opts
out of internal approval prompts and relies on Bubblewrap for containment. The
pass performed no runtime enforcement check.

The existing Cargo Audit scan covered the nearby public source lockfile. Its 46
vulnerability matches do not establish the Linux binary's dependency closure.
The binary scanner returned no dependency metadata. The retained ZIP advisory
lead is unresolved, and the checks established no critical issue. Non-critical
observations were skipped. Preserve the workspace pending a publisher build
attestation, exact release source, or release SBOM and evidence of runtime
applicability.
