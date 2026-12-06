# Sudo 1.9.17p2 on NixOS 26.11 audit continuation

Status: **partial**. The selected system package is
`/nix/store/yfc6sadm6zij5px1vs1pfvpj0yffx6a5-sudo-1.9.17p2`. Dotfiles HEAD
`0d1ea56d5cb5242a5b64e8e0cd11bf2181bac7ac`, stable nixpkgs
`8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`. Reused the
[previous source review](sudo-2026-11-29-continued.md) where identities match.
The retained source archive matches the current build input SHA-256
`4a38a1ab3adb1199257edc2a7c4a2bd714665eb605b04368843b06dada2cfcfb`. The prior
package output and its scan remain historical.

Read the generated sudoers for the active system generation as data, without
executing sudo. It contains five noncomment directives, one wheel entry, zero
explicit NOPASSWD rules and zero include directives. The generated file is 0444
in the store; the installed live file is 0440 and unreadable in the managed
session. The system sudo and sudoedit wrappers have the setuid bit. The tool
environment remaps ownership, so numeric owner is not proof of the host owner.
No live privilege test was performed.

```text
env -u CODEX_HOME /home/otakutyrant/.local/bin/codex-sandbox --no-nix-daemon exec 'Defensive read-only ledger continuation for current sudo 1.9.17p2 output /nix/store/yfc6sadm6zij5px1vs1pfvpj0yffx6a5-sudo-1.9.17p2 on NixOS 26.11. Reuse exact archive evidence, SHA-256 4a38a1ab3adb1199257edc2a7c4a2bd714665eb605b04368843b06dada2cfcfb. Retained workspace is historical. Compare current package with earlier scoped source review, and record packaging and privilege boundary differences only. Do not run sudo, test privileges, access live sudoers or credentials, scan already reviewed identical source, develop exploits, reproduce vulnerabilities, edit files, or contact services beyond model inference. Return a brief evidence-based critical-only result and limits.'
```

Exact current package advisory scan invocation from the retained workspace:

```text
/home/otakutyrant/.local/bin/sandbox python3 -c 'import collections,json,pathlib,shutil,subprocess,tempfile
with tempfile.TemporaryDirectory() as tmp:
 cache=pathlib.Path(tmp)
 for n in ('\''Data.fs'\'','\''Data.fs.index'\''):
  shutil.copyfile(pathlib.Path('\''.sudo-vulnix-cache-reused'\'')/n,cache/n)
 cmd=['\''/nix/store/lv49a7vn6mfaq7sl85dxhwqz03nizm1h-vulnix-1.12.4/bin/vulnix'\'','\''--closure'\'','\''--json'\'','\''--cache-dir'\'',str(cache),'\''/nix/store/yfc6sadm6zij5px1vs1pfvpj0yffx6a5-sudo-1.9.17p2'\'']
 r=subprocess.run(cmd,capture_output=True,text=True,timeout=60)
 print('\''exit'\'',r.returncode,'\''stderr'\'',r.stderr[-800:])
 if r.stdout.strip().startswith('\''['\''):
  for row in json.loads(r.stdout):
   print({k:row.get(k) for k in ('\''pname'\'','\''version'\'','\''cvssv3_basescore'\'','\''affected_by'\'')})'
```

Vulnix 1.12.4 exited 2 with two dependency package rows and three non-critical
advisory matches. The copied NVD cache originated in the earlier audit, from
2026-11-28. No fresh database timestamp was captured by this invocation. The
sandbox launcher retained its Nix-daemon trust check and used approved access
for the read-only closure query. No scanner finding established a critical issue
in this review. Non-critical matches were skipped.

The worker exited 0. It found the same installed permissions and layout, new
store paths, and glibc 2.44 in place of 2.42. The independent review
corroborated the generated policy and PAM paths, and traced the selected
non-setuid store executable through the generated root-owned setuid wrapper
declaration. No critical issue was established. Keep the audit partial until
live sudoers and enforcement can be checked without relying on the generated
policy alone. The dedicated workspace is retained.

A separate no-prompt hash comparison could not obtain read access to the live
sudoers file. It returned exit 1 and did not display the policy.
