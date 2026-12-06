# Docker 29.9.3 on NixOS 26.11 audit continuation

Status: **partial**. Dotfiles HEAD `0d1ea56d5cb5242a5b64e8e0cd11bf2181bac7ac`
pins stable nixpkgs `8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`. The inventory
had carried Docker 29.9.1, but the active 26.11 system generation resolves to
Docker CLI and Moby **29.9.3**. The prior
[29.9.1 audit](docker-2026-11-29-continued.md) is preserved as historical.

Read the active system generation's Docker service and socket units, plus the
immutable CLI and Moby packaging metadata. The service uses socket activation
and a Unix socket. The repository enables Docker without a local package
override. The CLI wrapper includes Buildx 0.38.1 and Compose 5.7.1. The
installed Moby derivation identifies its containerd, runc and tini outputs. The
selected static tini version string is 0.19.0, and its source derivation pins
upstream commit `369448a167e8b3da4ca5bca0b3307500c3371828`. The
[upstream security page](https://github.com/krallin/tini/security/advisories)
was checked as a supplementary source. Trivy did not identify tini as a target.

## Offline scan

Trivy 0.76.2 rootfs scans ran inside the installed generic sandbox from
`~/tmp/dotfiles-audit-docker-20261127`, without agent-state mounts or Nix daemon
access. The launcher shares host networking. Scanner flags disabled database
updates, online dependency lookup, version checks, and telemetry. Copied the
cached DB to sandbox scratch. It was updated 2026-11-28 19:00:28 UTC. Its
next-update date was 2026-11-29. It was stale on the scan date, 2026-12-03
00:05:28 UTC.

| Current artifact | Recognized targets | Vulnerability records | Critical records |
| ---------------- | -----------------: | --------------------: | ---------------: |
| Docker CLI       |                  1 |                     0 |                0 |
| Moby             |                  2 |                     5 |                0 |
| containerd       |                  4 |                    37 |                0 |
| runc             |                  1 |                    11 |                0 |
| tini             |                  0 |                     0 |      No coverage |
| Buildx           |                  1 |                    16 |                0 |
| Compose          |                  1 |                     5 |                0 |

All scans exited 0. An initial filesystem-mode attempt produced no recognized
targets. Only the successful rootfs mode counts as coverage of the identified Go
targets. No critical issue was substantiated. Non-critical observations were
skipped. Runtime daemon and isolation behavior, fresher advisory evidence, and
native tini scanner coverage remain open.

Exact rootfs scan invocation:

```text
/home/otakutyrant/.local/bin/sandbox --no-nix-daemon python3 -c 'import datetime,json,pathlib,shutil,subprocess,tempfile
root=pathlib.Path('\''/nix/store'\'')
names={
 '\''docker_cli'\'':'\''pq5n988ki50yjli8z6jxvhafanbk9qdw-docker-29.9.3'\'',
 '\''moby'\'':'\''55ajv66j7p15c1ww6y3ljkp7nzbv8gi8-moby-29.9.3'\'',
 '\''containerd'\'':'\''rwqqw3pspxrjd8x09kmvwg2f525793ww-docker-containerd-29.9.3'\'',
 '\''runc'\'':'\''v1pchjspxmfjbjbxr0wmy1g87j46fss0-docker-runc-29.9.3'\'',
 '\''tini'\'':'\''g40dkyd0smrbgj0cnly5069czgyzb8ij-docker-tini-29.9.3'\'',
 '\''buildx'\'':'\''bh7gagivds31x29fx3vc4p3ls36mdhrh-docker-buildx-0.38.1'\'',
 '\''compose'\'':'\''smwmk4s93iq03ylxa5bg04z57xc1zw0w-docker-compose-5.7.1'\'',
}
tool='\''/nix/store/8j3xrr3fmdlsngmpq54gnvcw91p21pla-trivy-0.76.2/bin/trivy'\''
with tempfile.TemporaryDirectory() as tmp:
 cache=pathlib.Path(tmp)
 shutil.copytree('\''.docker-trivy-cache/db'\'',cache/'\''db'\'')
 print('\''scan_utc'\'',datetime.datetime.now(datetime.timezone.utc).isoformat(),'\''db'\'',json.loads((cache/'\''db'\''/'\''metadata.json'\'').read_text()))
 for name,rel in names.items():
  cmd=[tool,'\''rootfs'\'','\''--scanners'\'','\''vuln'\'','\''--skip-db-update'\'','\''--skip-java-db-update'\'','\''--offline-scan'\'','\''--skip-version-check'\'','\''--disable-telemetry'\'','\''--quiet'\'','\''--format'\'','\''json'\'','\''--cache-dir'\'',str(cache),str(root/rel)]
  run=subprocess.run(cmd,capture_output=True,text=True)
  doc=json.loads(run.stdout) if run.returncode==0 and run.stdout else {}
  results=doc.get('\''Results'\'') or []
  vulns=[v for r in results for v in (r.get('\''Vulnerabilities'\'') or [])]
  critical=sorted({(v['\''VulnerabilityID'\''],v.get('\''PkgName'\''),v.get('\''InstalledVersion'\'')) for v in vulns if v.get('\''Severity'\'')=='\''CRITICAL'\''})
  print(name,'\''exit'\'',run.returncode,'\''targets'\'',len(results),'\''vulnerabilities'\'',len(vulns),'\''critical'\'',critical,'\''stderr_bytes'\'',len(run.stderr),flush=True)'
```

## Historical identity worker

The retained workspace's worker and separate static review initially used
29.9.1, the version recorded in the inventory when the task started. That
evidence cannot establish coverage for 29.9.3. The worker was started with this
exact command, after the approved outer escalation. This agent launcher shares
host networking and mounts its Codex state read-write. No project binaries were
launched by the coordinator.

```text
env -u CODEX_HOME /home/otakutyrant/.local/bin/codex-sandbox --no-nix-daemon exec 'Resume a defensive static audit of Docker 29.9.1 for pinned stable NixOS 26.11 from the retained sandbox workspace. The current declared CLI is /nix/store/kmjc4q8yylkr0xgdc7f344zbhnrbf66v-docker-29.9.1. Directory source configuration and previous evidence can be historical. Inspect control files as data, compare artifact and companion identity with retained reports. Look for static authoritative version evidence and appropriate offline advisory coverage for tini using available trusted scanners and cached databases. Keep existing scan artifacts and source unchanged. Do not run Docker, other project code, exploit work, vulnerability reproduction, contact external services beyond the model service, or read credentials. Use /tmp scratch. Report evidence, exact commands, database scope, remaining limits and any substantiated critical issue only.'
```

## Fresh database retry

The first download attempt failed because the managed environment could not
resolve the registry hostname. The retry was approved and used the same trusted
sandbox and temporary cache. Only the advisory database download used network
access. The rootfs scans ran with the earlier offline flags. Database schema 2
was updated 2026-12-02 19:16:36 UTC, downloaded 2026-12-03 00:07:17 UTC, with
next update 2026-12-03 19:16:36 UTC. All seven scans exited 0 and matched the
cached run's target and result counts. Tini still had zero recognized targets.
No application was executed.

Exact retry invocation:

```text
/home/otakutyrant/.local/bin/sandbox --no-nix-daemon python3 -c 'import datetime,json,pathlib,shutil,subprocess,tempfile
root=pathlib.Path('\''/nix/store'\'')
names={
 '\''docker_cli'\'':'\''pq5n988ki50yjli8z6jxvhafanbk9qdw-docker-29.9.3'\'',
 '\''moby'\'':'\''55ajv66j7p15c1ww6y3ljkp7nzbv8gi8-moby-29.9.3'\'',
 '\''containerd'\'':'\''rwqqw3pspxrjd8x09kmvwg2f525793ww-docker-containerd-29.9.3'\'',
 '\''runc'\'':'\''v1pchjspxmfjbjbxr0wmy1g87j46fss0-docker-runc-29.9.3'\'',
 '\''tini'\'':'\''g40dkyd0smrbgj0cnly5069czgyzb8ij-docker-tini-29.9.3'\'',
 '\''buildx'\'':'\''bh7gagivds31x29fx3vc4p3ls36mdhrh-docker-buildx-0.38.1'\'',
 '\''compose'\'':'\''smwmk4s93iq03ylxa5bg04z57xc1zw0w-docker-compose-5.7.1'\'',
}
tool='\''/nix/store/8j3xrr3fmdlsngmpq54gnvcw91p21pla-trivy-0.76.2/bin/trivy'\''
with tempfile.TemporaryDirectory() as tmp:
 cache=pathlib.Path(tmp)
 refresh=subprocess.run([tool,'\''fs'\'','\''--download-db-only'\'','\''--skip-version-check'\'','\''--disable-telemetry'\'','\''--quiet'\'','\''--cache-dir'\'',str(cache)],capture_output=True,text=True,timeout=45)
 print('\''database_refresh_exit'\'',refresh.returncode,'\''stderr'\'',refresh.stderr[:700],flush=True)
 if refresh.returncode:
  raise SystemExit(refresh.returncode)
 print('\''scan_utc'\'',datetime.datetime.now(datetime.timezone.utc).isoformat(),'\''db'\'',json.loads((cache/'\''db'\''/'\''metadata.json'\'').read_text()))
 for name,rel in names.items():
  cmd=[tool,'\''rootfs'\'','\''--scanners'\'','\''vuln'\'','\''--skip-db-update'\'','\''--skip-java-db-update'\'','\''--offline-scan'\'','\''--skip-version-check'\'','\''--disable-telemetry'\'','\''--quiet'\'','\''--format'\'','\''json'\'','\''--cache-dir'\'',str(cache),str(root/rel)]
  run=subprocess.run(cmd,capture_output=True,text=True)
  doc=json.loads(run.stdout) if run.returncode==0 and run.stdout else {}
  results=doc.get('\''Results'\'') or []
  vulns=[v for r in results for v in (r.get('\''Vulnerabilities'\'') or [])]
  critical=sorted({(v['\''VulnerabilityID'\''],v.get('\''PkgName'\''),v.get('\''InstalledVersion'\'')) for v in vulns if v.get('\''Severity'\'')=='\''CRITICAL'\''})
  print(name,'\''exit'\'',run.returncode,'\''targets'\'',len(results),'\''vulnerabilities'\'',len(vulns),'\''critical'\'',critical,'\''stderr_bytes'\'',len(run.stderr),flush=True)'
```

## Exact current-identity worker

The historical 29.9.1 worker exited 0. Its Trivy and OSV experiments did not
establish native advisory coverage. A bounded 29.9.3 worker was started after
identifying the installed generation. It used this exact invocation:

```text
env -u CODEX_HOME /home/otakutyrant/.local/bin/codex-sandbox --no-nix-daemon exec 'Read-only defensive static final comparison for current Docker 29.9.3. Inspect only exact output /nix/store/pq5n988ki50yjli8z6jxvhafanbk9qdw-docker-29.9.3, Moby /nix/store/55ajv66j7p15c1ww6y3ljkp7nzbv8gi8-moby-29.9.3, linked companions and relevant derivations. Current CLI and components already scanned with fresh Trivy DB. Audit packaging scope and confirm exact components, native tini provenance and limits. Do not rerun scanners, inspect older version, run audited code, read credentials, change files, reproduce vulnerabilities, or contact outside services aside from model inference. Return succinct exact evidence and limits promptly.'
```

The neutral current-generation follow-up verified the exact selected package and
its Moby links. It also checked
`/run/current-system/etc/systemd/system/docker.service.d/overrides.conf`, which
replaces the base unit's start command with the selected Docker wrapper and
generated daemon configuration. The socket unit remains scoped to
`/run/docker.sock` with the Docker-group permission boundary. This checks the
generated files without querying the running daemon. The current containerd
derivation's injected version label differs from the source revision indicated
by its fixed-output input. Both packaging and binary identities were therefore
kept explicit. Upstream source directories for comprehensive current review were
unavailable locally.

The exact current-identity worker exited 0. It corroborated the CLI/Moby and
plugin links and the source pin of the linked static tini ELF. The installed
static tini SHA-256 is
`4cabfc30e9bb47872a6c5dc44e7f3b114d7564a8d8a55bf169375af60a5e0cd5`.
