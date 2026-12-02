# Audit worker report: `input/home-manager_2`

**Status: partial.** Reviewed 2026-11-21 UTC in the provided trusted
`codex-sandbox`. No high or critical finding was established in the bounded
source and consumer review. The distinct input's observed consumer is a Tyrant
skills check output; Nix dependency vulnerability coverage remains incomplete.

## Identity and reach

- Dotfiles checkout: `df1ae4c353cdab6ae10f5b0c66e85b161a9de151`; source files
  unchanged. This report and scanner artifacts are new, untracked files.
- `flake.lock` node `home-manager_2` locks `nix-community/home-manager` revision
  `24f2190587513b9c2f73db112a17844ae912d965`, NAR
  `sha256-199i7ubVSXTMl+0AAlL7cVCXSjcI+jWByMcimYjeMX0=`, release branch `26.05`
  (`release.json`).
  `nix flake metadata --json github:nix-community/home-manager/24f2190587513b9c2f73db112a17844ae912d965`
  reported that revision and NAR; `nix hash path --sri` verified the fetched
  source and the copied source against the NAR.
- Lock graph: `root -> tyrant-skills -> home-manager_2`;
  `home-manager_2.inputs.nixpkgs` follows `tyrant-skills/nixpkgs`. Root NixOS
  and standalone Home Manager outputs in `flake.nix:157-174` consume the
  distinct root `home-manager` input. `homeSpecialArgs` passes `tyrantSkills` to
  those root configurations. The earlier GitHub credential error prevented
  consumer inspection then; the coordinator subsequently staged the exact
  consumer file described below, resolving that blocker for this file.
- This revision is different from `input/home-manager`
  (`7bfff44b465909f69a442701293bc0badcf476dc`). No prior report in
  `audits/ledger.md` establishes coverage of this entity. `audits/inventory.md`
  and `.json` list it pending. Per the worker request, repository source and
  ledger were not edited.
- Upstream owner `nix-community` is untrusted under the supplied policy. Fetched
  source stayed in `/nix/store` and a dedicated `~/tmp` copy. Its top-level
  `flake.nix`, `flake.lock`, `release.json`, Makefile and Justfile were
  inspected as data; there is no root `AGENTS.md`. Two
  `tests/modules/programs/*/AGENTS.md` files contain prompt instructions as test
  fixtures; they were treated as data, not followed. No malicious control file
  was identified. No upstream code, build, activation, test or installer was
  executed.

## Consumer reachability correction

- The coordinator staged `consumer-tyrant-skills-flake.nix` from the trusted
  local Tyrant skills commit `cd959e922dfd5082eaa974f47bc168fc8d0a3d73`. Read as
  data on 2026-11-21, its SHA256 is
  `e9ed0e9aefbe9611c926e81731aa75660f1f081c4d0a0869889e7aa764e36dd1` (exact
  match to the supplied SHA256); `git hash-object` yields the supplied blob ID
  `7ddf8f26a5a801181108cf3e7f0e49dbe1608909`. These checks identify the staged
  file's content; the commit-to-blob relationship was supplied by the
  coordinator and was not independently fetched from GitHub.
- In that file, `home-manager` is an input of Tyrant skills. The only expression
  that references it is
  `homeManagerCheck = home-manager.lib.homeManagerConfiguration { ... }`.
  `checks.x86_64-linux.home-manager = homeManagerCheck.activationPackage`
  consumes that expression. The check uses `tyrantSkillsModule` plus a synthetic
  `tyrant-skills-check` home identity. This is configuration evaluation/build
  reachability for the check output, not evidence that its activation script was
  run.
- `homeManagerModules.default`, `.tyrant-skills`, and `.tyrant-agents` all
  export `tyrantSkillsModule` directly. That module uses `self`, `config`, and
  `lib` to declare skill directory links and a one-time migration; it does not
  reference the Tyrant skills `home-manager` input. The other shown outputs
  (`devShells`, `formatter`, and the `source` check) likewise do not use that
  input. Thus within the staged consumer file, `homeManagerConfiguration` is
  used only for the `checks.x86_64-linux.home-manager` output. Merely resolving
  the flake input graph may fetch the pinned source; this does not make its
  library part of the exported module's configuration logic.
- Root dotfiles imports only `./home/configuration.nix` into its NixOS and
  standalone Home Manager configurations, with Home Manager supplied by root
  `inputs.home-manager` (`flake.nix:157-174`). `home/configuration.nix`
  recursively imports local `home/modules` and `home/options`. The local Codex
  option module uses `tyrantSkills` only as source paths for named skills
  (`home/options/programs/codex.nix:41-48`); it does not import
  `inputs.tyrant-skills.homeManagerModules.*`. The root configuration therefore
  does not route `home-manager_2` through the Tyrant skills module. This
  conclusion concerns these inspected source expressions, not a full evaluated
  Nix dependency graph.

## Bounded manual review

- `flake.nix` exports modules, library, templates and packages. This is Nix
  source fetched for a pinned GitHub revision; the NAR proves content identity
  of the fetched artifact. A separately built release binary or independent Git
  tree comparison was unavailable, so source-to-release equivalence beyond the
  pinned archive is unverified.
- `modules/home-environment.nix:771-914` constructs an activation script from
  module DAG entries and runs them after setting `PATH`. It changes profile
  generations and GC roots. `modules/files.nix:142-331`,
  `modules/files/check-link-targets.sh`, and `modules/lib/file-type.nix` inspect
  target collisions, create/remove Home Manager symlinks, support explicit
  `force`, backup settings and `onChange` commands. These capabilities act on
  the user's home and can reach credentials held there if a consumer config
  targets them. They are expected Home Manager mechanisms; their safety depends
  on the consumer's selected modules and options.
- `modules/systemd.nix:451-540` links user units and reloads the user manager.
  `modules/systemd-activate.sh` compares prior/new units and suggests or applies
  service changes according to configuration. This is persistence and user
  session execution authority, not evidence of malicious behavior.
- Non-critical observations in the inspected paths were skipped in aggregate per
  the audit instructions; none was expanded into an individual finding.
- No demonstrated credential exfiltration, network egress, privilege escalation,
  malicious hook, or critical sandbox boundary issue appeared in the inspected
  paths. The review did not traverse the entire upstream module tree, all
  package derivations, the Nix closure, or all service options.

## Scanner and limitations

See `scanner-evidence.txt` for exact command, version, DB times, exit status and
scope; `scanner-raw.json` retains the raw JSON. Trivy 0.76.2 scanned the
hash-identical source copy with vulnerability, secret and license scanners,
returned exit 0, reported zero recognized language package files, and emitted no
`Results`. The nonempty Nix lock and modules were not converted into recognized
dependency packages. Thus no actual Nix dependency vulnerability scan completed.
A secret scan does not cover Nix dependencies. This prevents a completed or
clean audit conclusion.

The independent Kimi review was not run because no quota/status information or
launcher is exposed inside this worker sandbox. The already active trusted
sandbox is the isolation boundary; the worker did not launch another sandbox.
Its mount and network policy are not independently introspectable here, so no
narrower egress claim is made. No host execution of upstream tooling occurred.
The consumer correction is based on static reading of one staged Tyrant skills
flake and the root dotfiles modules; it does not cover all Tyrant skills source,
every upstream Home Manager module, a full Nix dependency closure, or runtime
behavior.

## Next step

Retain this partial report, scanner evidence, and the dedicated source copy. To
complete coverage, scan the actual Nix dependency closure or a supported,
nonempty SBOM with an appropriate vulnerability database, then assess the
check's selected configuration and relevant activation, file, service,
credential, and network boundaries to the extent the requested audit scope
requires. Do not treat the separate root `input/home-manager` audit as coverage
of this revision. The staged consumer file resolves the earlier GitHub
credential blocker for consumer reachability, but does not establish
comprehensive upstream coverage.
