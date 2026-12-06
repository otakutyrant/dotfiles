# Nix 2.35.6 on NixOS 26.11 audit continuation

Status: **partial**. The previous Nix 2.34.9 record is historical. The active
system client and generated daemon unit select
`/nix/store/pk7xa9f9jdjlhivyx6pldkczyxvrd8sw-nix-2.35.6`. The system generation
identifies stable nixpkgs `8ffbc60b79e394393670d18a3c9a6b3d72aac6eb`. Dotfiles
HEAD was `0d1ea56d5cb5242a5b64e8e0cd11bf2181bac7ac`.

The downloaded GitHub tag archive did not reproduce the expected recursive hash
after extraction. It was excluded from the review. The official Nix cache NAR
was verified against the fixed-output derivation's expected SHA-256
`f51bfbeb8f9302167498d6e391178d3811eb6871cdb8c82a20bbcf8b81c74b67`, then
restored without registering it in the system store. The exact source is
`~/tmp/dotfiles-audit-nix-2356-20261203/exact-source`.

The isolated static review was resumed after a quota interruption, with the same
working directory, launcher and guardrails. No project code was executed for the
review.

```text
env -u CODEX_HOME /home/otakutyrant/.local/bin/codex-sandbox --no-nix-daemon exec resume 01a23940-92ae-7cd0-b90c-0ce9ea322d99 'Continue the interrupted Nix 2.35.6 defensive static review from your existing inspection, using only the already verified exact source and staged evidence. Keep all prior restrictions and avoid repeating checks.'
```

The bounded Cppcheck scan used the following invocation in that workspace.

```text
/home/otakutyrant/.local/bin/sandbox --no-nix-daemon /nix/store/lzgx0ad2s26x3jfl18yjm0w4prdvq3x4-cppcheck-2.22.0/bin/cppcheck --quiet --enable=warning,portability --language=c++ --std=c++23 --template='{id} {severity}' exact-source/src/libstore exact-source/src/nix-daemon
```

Cppcheck 2.22.0 exited 0. The first invocation produced five warnings and two
parser errors. Its second directory argument did not exist, so only
`src/libstore` counts toward coverage. The separate scan of the actual daemon
entry point exited 0 with empty output. Missing build macros and flags limit
both checks. Neither establishes advisory coverage for native dependencies.

```text
/home/otakutyrant/.local/bin/sandbox --no-nix-daemon /nix/store/lzgx0ad2s26x3jfl18yjm0w4prdvq3x4-cppcheck-2.22.0/bin/cppcheck --quiet --enable=warning,portability --language=c++ --std=c++23 --template='{id} {severity}' exact-source/src/nix/unix/daemon.cc
```

The independent pass matched daemon peer metadata to trust assignment, sampled
privileged RPC and signature checks, and reviewed the generated settings with
strict sandboxing and root-only daemon trust. No critical issue was established
in that static scope. No build, runtime boundary validation, or vulnerability
reproduction was carried out.

The resumed sandbox worker exited 0 and also found no confirmed critical issue
in the sampled daemon and client authority paths. Non-critical observations were
skipped. Retain the source workspace. Build-aware static extraction, native
dependency advisories, and running-daemon enforcement remain outside the
verified scope.

A subsequent [current closure scan](native-closure-2026-12-03-evidence.md)
covered NVD advisory matching for the exact selected output. Its scanner
Critical records were excluded by vendor version range or product identity. The
cached NVD snapshot and static checks leave build-aware and runtime limitations
as stated above.
