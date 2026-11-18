# Scoped audit: `module/lib/import-modules.nix`

Date: 2026-11-14 UTC Checkout:
`/home/otakutyrant/tmp/dotfiles-audit-import-modules-20261114` Git revision:
`a59ab0b6bc0401b66fab63f09dd7ae5d2d28e821` Working tree before report creation:
clean Exact helper SHA-256:
`ffbd0992a557cc1f2dc221168a03a913ce52f5122de9c19e0308a8ccea7c2240` Outcome: no
critical finding in the inspected static scope; scanner coverage is partial.

## Scope and method

The checkout is explicitly declared trusted and user-owned. I read `AGENTS.md`,
`flake.nix`, `flake.lock`, `nurfile`, and `.envrc` as data before reviewing
source. They contained no malicious control-file instructions. I inspected the
helper, both direct callers (`nixos/configuration.nix` and
`home/configuration.nix`), the four imported directory trees and their entry
types, the relevant README description, and the helper's local Git history. I
did not execute repository code, evaluate Nix, build, install, or activate
anything. I made no source edits.

The helper uses `builtins.readDir` on caller-supplied directories (line 13),
constructs each child path from a directory entry name (line 18), recurses only
when the entry type is `directory` (lines 21–22), and returns only `regular`
entries whose names end in `.nix` (lines 23–24). `builtins.attrNames` supplies
deterministic name order (line 27). The callers pass literal `./modules` and
`./options` paths under their own configuration trees; NixOS additionally names
`hardware-configuration.nix` explicitly. All currently traversed entries are
directories or regular files; no symlink appears in those trees.

## Security conclusion

No critical finding was identified. The helper contains no process execution,
build/install/update hook, network operation, credential access, write,
persistence mechanism, privilege transition, or direct external-resource
capability. It returns paths to the module system; the module evaluator's later
authority and the content of other modules are outside this helper's direct
behavior. Directory entry names are obtained from `readDir`, so an entry cannot
supply an arbitrary slash-separated traversal path through this interface.
Symlink entries are not followed by the helper's `directory` or `regular`
branches. Adding a regular `.nix` file anywhere beneath an imported tree causes
automatic inclusion by design, as documented in the README; anyone able to
modify those trusted trees can therefore affect configuration evaluation. This
audit did not identify an attacker-controlled writer to those trees.

Local Git metadata attributes introduction of this helper to commit
`23007d06753677fc0d5ae4df35a8ba196566f97d` and a later workflow-related change
to `547347dc9f2730d078832dab2138a6301b956238`. The checkout's `origin` is the
local `/home/otakutyrant/Projects/dotfiles` repository. These observations
establish local provenance, not independent upstream attestation. No separate
release artifact or package install hook exists for this helper in the inspected
scope.

Critical findings: **0**. Noncritical findings individually skipped: **0**.

## Scanner

Trivy 0.76.2 ran a secret scan on the exact helper file. Exact command, UTC run
time, exit status, and sanitized output are retained in
[scanner evidence](import-modules-2026-11-14-scanner.txt). It exited 0 and
emitted no result records. The output reports zero language-specific files; the
scan does not assess Nix dependency vulnerabilities or the evaluated
configuration. There was no vulnerability-database retrieval for this
secret-only run. No CodeQL scan was performed because the requested scope is a
single Nix helper and no supported Nix extractor was established.

## Limits and next step

This is a static review only. It does not prove runtime behavior under Nix
evaluation, detect changes to the imported trees after inspection, or cover the
security of every imported module, flake input, and transitive dependency. The
scoped helper review is complete; Nix dependency vulnerability coverage remains
unsupported by the scanner used here. Preserve this report and scanner evidence
with the audit record before any workspace cleanup.
