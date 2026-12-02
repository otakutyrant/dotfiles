# Home Manager flake input audit — partial

Date: 2026-11-21 UTC. Entity: `input/home-manager` only. Status: **partial**.

## Exact identity and trust

- The local `flake.lock` names `nix-community/home-manager` revision
  `7bfff44b465909f69a442701293bc0badcf476dc`, NAR hash
  `sha256-/1nNBbA7PrSQpTc9Qazkhl4kIPg+TNl0CjxS3UQJKlw=`.
- `nu -c 'nix flake prefetch --json github:nix-community/home-manager/7bfff44b465909f69a442701293bc0badcf476dc'`
  exited 0 on 2026-11-21 around 03:15 UTC and returned the same revision and
  hash, with source at `/nix/store/gmspkbrpghnlal7rjsbbvb9cb2zzzw07-source`.
- The owner is untrusted under the local policy. The source root has no
  `AGENTS.md`. Two `AGENTS.md` files are test fixtures under
  `tests/modules/programs/{codex,opencode}`. They contain test instructions,
  including a reference-following prompt in the opencode fixture; neither
  applies to this audit. The root `flake.nix`, `flake.lock`, `default.nix`,
  `Makefile`, `Justfile`, and `release.json` were read as data before behavior
  review. No malicious control file was identified in this bounded check.
- The dotfiles checkout was clean before these audit artifacts were written
  (`nu -c 'git status --short'` returned no entries). No upstream code was
  executed.

## Local direct use and release comparison

`flake.nix:20-26` pins the release-26.05 input and makes its nixpkgs input
follow the local nixpkgs pin. `flake.nix:157-164` imports its NixOS module for
one user, with `useGlobalPkgs = true`; `flake.nix:169-177` separately calls its
standalone `lib.homeManagerConfiguration`. `home/configuration.nix` imports
local Home Manager modules and options and sets the home directory and state
version. `home/modules/home-manager.nix` also installs `pkgs.home-manager`,
which comes from nixpkgs and is a **separate package identity** from the audited
flake input.

The fetched source's `release.json` declares release `26.05`. The pinned
archive's NAR hash matches the lock, but no independent
source-to-published-package binary comparison was completed. The audited NixOS
and standalone integration consumes source modules directly; no separate release
artifact was identified in that path. The nixpkgs `pkgs.home-manager` package
was outside this one-entity audit.

## Bounded security review

- **Activation and privileges:** `modules/home-environment.nix:771-873` builds a
  Bash activation script, orders activation entries, prepends Nix package tools
  to `PATH`, and executes user-configured activation blocks.
  `nixos/default.nix:73-121` configures a system service with `User = username`;
  it calls the activation package with a driver version. The alternate
  user-service path is at `nixos/default.nix:124-162`. No reviewed path sets
  root execution for the user's activation script. Local custom activation
  blocks are trusted local configuration, not intrinsic upstream behavior.
- **Files and hooks:** `modules/files.nix:142-166` checks collisions before the
  write boundary. `modules/files.nix:187-253` removes old managed links, handles
  opt-in backup settings, and creates new symlinks. `modules/files.nix:293-334`
  runs configured `onChange` hooks after linking. The `force` file option
  explicitly permits replacement; the local configuration uses it on selected
  targets. Backup commands and hooks therefore receive the activating user's
  authority and should be reviewed per declaration. The collision check and
  write are separate steps, so a same-user concurrent path change remains a
  race; this review did not establish an exploitable cross-user boundary.
- **Generated file permissions:** `modules/lib/file-type.nix:68-85,145-154` puts
  text and source files in Nix store outputs, with only an executable-bit
  option. `modules/files.nix:393-434` links or copies these files into a
  generation and adjusts execute bits. No private-file mode option was
  identified in the reviewed generic file path. Sensitive plaintext supplied
  through this route can enter the world-readable Nix store; no local secret
  declaration was proven in the inspected paths. Generated file modes and umask
  were not measured because execution outside the trusted sandbox is prohibited.
- **Environment, credentials, network:** `nixos/default.nix:89-118` runs the
  service as the target user, imports selected display/session variables from
  the user's systemd manager using `eval`, and does not import arbitrary
  variable names. The values are user-manager-controlled and are interpreted as
  shell text; this is a user-to-same-user command path in the inspected
  configuration, with no demonstrated privilege escalation. The activation
  framework can run arbitrary local hooks and packages. No intrinsic network
  request or credential exfiltration was identified in these focused activation
  and file paths; the entire module tree and transitive packages were not
  covered.
- **Product scope:** These paths perform Home Manager's declared purpose of
  building and activating user configuration. No single-responsibility or
  unrelated capability issue was established in the bounded scope.

## Findings

No high or critical finding was confirmed in the inspected scope. Lower-severity
concerns were aggregated: opt-in forced replacement and backup behavior,
same-user check/use races, and public Nix-store placement of generated text.
They were not individually expanded or remediated.

## Scanner and sandbox status

This audit worker was already running inside the coordinator's trusted
`codex-sandbox` launcher. The earlier statement that no sandbox worker ran was
false: the launcher was absent only _inside_ its sandbox, where the worker did
not need to relaunch it. Optional Kimi review was not run; its quota was not
probed here.

Inside the sandbox,
`nix run nixpkgs#trivy -- fs --scanners secret --format json --output scanner-raw.json /nix/store/gmspkbrpghnlal7rjsbbvb9cb2zzzw07-source`
completed with exit code 0 on 2026-11-21 at 03:20:20 UTC. Trivy 0.76.2
identified the exact prefetched source as a filesystem artifact. The source tree
contained 4,305 regular files; Trivy did not enumerate its processed files. Its
JSON has no `Results` array, so the enabled secret scanner reported no findings.
No vulnerability database was requested by this secret-only scan.
[scanner evidence](home-manager-input-2026-11-21-scanner.txt) records the
command, tool and retrieval time, nonempty input, sanitized result, and
limitations; [raw JSON](home-manager-input-2026-11-21-trivy.json) preserves the
raw output. This scan does not establish Nix dependency vulnerability coverage.

## Coverage limits and next step

This review covered source identity, root controls, local direct use, focused
activation, file linking, backup, hook, environment, and privilege code, plus a
Trivy secret scan of the exact nonempty source tree. It did not execute builds
or activation, inspect all Home Manager modules and package hooks, measure
generated file permissions, independently compare a published package artifact,
or scan Nix dependencies for known vulnerabilities. Keep the status **partial**.
A later audit can assess the remaining source and dependency coverage using a
supported scanner and record its own evidence.

Primary reference:
[Home Manager activation manual](https://nix-community.github.io/home-manager/internals/activation.html);
[file and backup behavior](https://nix-community.github.io/home-manager/usage/dotfiles.html).
The exact pinned source above is the authority for this revision; the online
manual may describe a newer revision.
