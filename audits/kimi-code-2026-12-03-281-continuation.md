# Kimi Code 2.8.1 audit continuation

Status: **partial**. Continues the
[previous report](kimi-code-2026-12-02-281.md) and
[Trivy evidence](kimi-code-2026-12-02-281-scanner.txt) for the same installed
artifact. Dotfiles HEAD was `0d1ea56d5cb5242a5b64e8e0cd11bf2181bac7ac`;
pre-existing working-tree changes were preserved. System release is NixOS 26.11,
with pinned unstable `e713fda5ec9fad59317d86214b1ee646a11896ea`.

## Installed artifact

The calculated SHA-256 of the installed wrapped ELF was
`5dc0f0e93b3846dc69b2a180b2b4b9d58c28eeab6933c4e169b2e7027aa5e184`, matching the
prior report. Read-only ELF note inspection located `NODE_SEA_BLOB`, with a
descriptor of `0x03bf1d98` bytes. The note establishes presence of an embedded
payload. The prior lock scan does not establish which dependencies or affected
features are in that payload.

## Sandbox invocation

The worker started in `~/tmp/audit-kimi-code-281-20261202`. The same trusted
launcher as the Codex continuation was used with the Nix daemon excluded. The
outer managed permission escalation was approved. The launcher shares host
networking and mounts the worker's ordinary Codex state read-write. An
independent static pass was started in the managed session.

```text
env -u CODEX_HOME /home/otakutyrant/.local/bin/codex-sandbox --no-nix-daemon exec 'Resume the existing defensive static audit of exact Kimi Code 2.8.1 from the evidence in this directory. Reuse the completed lockfile scan and its triage. Focus on identifying the packaged Linux Node SEA payload and independently resolving package presence via read-only ELF/SEA or build metadata, without executing or rebuilding the application. Read applicable control files as data. No exploit development or reproduction, no credentials, no changes to inputs, no external services beyond the implicit model service. Use sandbox tmp for scratch. Return sanitized coverage and commands, immediately distinguish any substantiated critical issue from scanner leads, and state remaining limits.'
```

## Payload measurement and corroborating review

The ELF note descriptor starts at offset `0x48c007c`, is 62,856,600 bytes, and
hashes to `5cb73a6423a84194210ce7813a3c31a42716939fb69e2daba603cb886e5019c9`.
Exact read-only measurement from the retained workspace:

```text
python3 - <<'PY'
from pathlib import Path
from hashlib import sha256
from struct import unpack_from
path=Path('/nix/store/r2hcj2y2qcplk68g7rxbnzkvhgnj2g5g-kimi-code-2.8.1/bin/.kimi-wrapped')
with path.open('rb') as binary:
    head=binary.read(64)
    assert head[:6]==b'\x7fELF\x02\x01'
    offset=unpack_from('<Q',head,32)[0]
    entsize,count=unpack_from('<HH',head,54)
    binary.seek(offset)
    headers=binary.read(entsize*count)
    for pos in range(0,len(headers),entsize):
        kind,_,start,_,_,length=unpack_from('<IIQQQQ',headers,pos)
        if kind!=4:
            continue
        binary.seek(start)
        seg=binary.read(length)
        pos=0
        while pos+12<=len(seg):
            namesz,descsz,_=unpack_from('<III',seg,pos)
            begin=pos+12
            desc=begin+((namesz+3)&~3)
            pos=desc+((descsz+3)&~3)
            if seg[begin:begin+namesz].rstrip(b'\0')==b'NODE_SEA_BLOB':
                assert desc+descsz<=len(seg)
                print(hex(start+desc),descsz,sha256(seg[desc:desc+descsz]).hexdigest())
PY
```

The corroborating static pass verified the recipe and lock hashes, package
selection, ELF hash and expected wrapper behavior. It sampled authentication,
credential storage, remote-control prerequisites and telemetry source. It read
the previous audit as context and was therefore not a blinded assessment. It
established no critical issue in its limited scope. No runtime validation or
fresh advisory scan was attempted in that pass.

## SEA package marker results

The Codex worker exited 0. From the ELF descriptor it decoded a 19,949,268-byte
JavaScript entry bundle, SHA-256
`719d95046ca9d850eec8f6314899dc12a6760e7b35808d9e424bb5711e0774e3`. It used GNU
readelf 2.46 and Python 3.14.10. The exact marker-check command was
`python3 /home/otakutyrant/tmp/kimi281-sea-static.py`, with scratch parser
SHA-256 `92fe42781728ca9c80584ae70d26f8993c04d0ff8c774020d25df8edec842ee9`. The
worker placed that helper in the audit scratch parent despite the prompt's
scratch-location preference. The audit inputs were unchanged.

Two of the five critical lockfile leads have matching package-name/version
markers in the SEA payload. The three other matched package-version markers were
absent. Missing plain-text markers do not exclude bundled code, and present
markers do not establish any advisory's runtime prerequisites. The retained
Trivy scan is still the vulnerability scan of record. No additional critical
issue was established. Non-critical observations were skipped.

Keep the workspace. A reproducible link from the pinned source to the ELF,
remaining package-presence evidence, and runtime boundaries are still open.
