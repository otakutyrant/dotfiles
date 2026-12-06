# Nix, OpenSSH and polkit current closure scans

Vulnix 1.12.4 checked the exact installed NixOS 26.11 outputs. The local NVD
database cache was originally retrieved on 2026-11-28. The scanner used a
scratch copy, retaining the generic launcher's Nix-daemon trust check for the
approved read-only closure query. Each invocation exited 2 with advisory matches
and empty stderr.

| Output         | Affected-package rows | Advisory records | Scanner Critical records |
| -------------- | --------------------: | ---------------: | -----------------------: |
| Nix 2.35.6     |                     6 |               17 |                        2 |
| OpenSSH 10.6p2 |                     3 |                5 |                        1 |
| polkit 128     |                     3 |                5 |                        1 |

The scanner's CVE-2026-111497 match was on Brotli 1.2.1. The CVE record's
affected Google Brotli versions end at 1.2.0. CVE-2026-27820 was matched to
native zlib 1.4 in all three closures. The maintainer advisory covers the Ruby
zlib gem. These version/package matches are excluded from the critical finding
tally. Other observations were skipped in aggregate.
[Brotli CVE record](https://nvd.nist.gov/vuln/detail/cve-2026-111497)
[Ruby maintainer advisory](https://github.com/ruby/zlib/security/advisories/GHSA-g857-hhfv-j68w)

Exact invocation from `~/tmp/dotfiles-audit-sudo-20261118`:

```text
/home/otakutyrant/.local/bin/sandbox python3 -c 'import json,pathlib,shutil,subprocess,tempfile
targets=['\''pk7xa9f9jdjlhivyx6pldkczyxvrd8sw-nix-2.35.6'\'','\''r8ifq0dl070z8namhk6mirxschy9lc8a-openssh-10.6p2'\'','\''ylgd6gwn87ff2ixyi7ffsb5vkaciqsgs-polkit-128'\'']
with tempfile.TemporaryDirectory() as tmp:
 cache=pathlib.Path(tmp)
 for n in ('\''Data.fs'\'','\''Data.fs.index'\''):
  shutil.copyfile(pathlib.Path('\''.sudo-vulnix-cache-reused'\'')/n,cache/n)
 for t in targets:
  cmd=['\''/nix/store/lv49a7vn6mfaq7sl85dxhwqz03nizm1h-vulnix-1.12.4/bin/vulnix'\'','\''--closure'\'','\''--json'\'','\''--cache-dir'\'',str(cache),'\''/nix/store/'\''+t]
  r=subprocess.run(cmd,capture_output=True,text=True,timeout=60)
  rows=json.loads(r.stdout) if r.stdout.strip().startswith('\''['\'') else []
  high=[(x.get('\''pname'\''),x.get('\''version'\''),c,s) for x in rows for c,s in x.get('\''cvssv3_basescore'\'',{}).items() if isinstance(s,(int,float)) and s>=9]
  print(t,'\''exit'\'',r.returncode,'\''rows'\'',len(rows),'\''matches'\'',sum(len(x.get('\''affected_by'\'',[])) for x in rows),'\''critical'\'',high,'\''stderr_bytes'\'',len(r.stderr),flush=True)'
```
