# Audit worker report: Codex Home Manager module

- Date: 2026-11-18 UTC.
- Status: completed within the module scope; one high-severity finding. No
  critical finding identified.
- Entity: `home/options/programs/codex.nix` at commit
  `df1ae4c353cdab6ae10f5b0c66e85b161a9de151`, SHA-256
  `5ca29d5c643f7976ba00334f68c5b8bf2d24629888cf820f30c33b7135d25c17` (verified).
- Trust: explicitly declared trusted by the user. `AGENTS.md`, `.envrc`,
  `flake.nix`, `dotfiles.yml`, and directly relevant context files were
  inspected as data; no malicious control instruction was identified.
- Prior coverage: the 2026-11-14 report covers SHA-256
  `135853476f09bd7050f9ba8887735bded065c1a97418c6dc50fd6d4820dde2ac`, before the
  new writable-root flag. It does not cover this revision.

## High: global writable root crosses independent workspaces

`home/options/programs/codex.nix:25-27` adds
`sandbox_workspace_write.writable_roots='["/home/otakutyrant/tmp"]'` to every
invocation of the wrapped Codex CLI. OpenAI Docs defines this setting as
_additional writable roots_ in `workspace-write` mode and places CLI `--config`
above project and user configuration. Consequently, a normal workspace-write
Codex session launched in one repository can write to sibling checkouts and
audit workspaces anywhere under `~/tmp`, including their source, evidence, and
reports. A misleading instruction or an erroneous command in one session could
alter another workspace without a sandbox escalation prompt. This is a
high-severity integrity and least-privilege issue because `~/tmp` is the
designated location for untrusted checkouts and independent audit workspaces. It
is not evidence of root privilege or access outside that tree. Exploitation
requires a wrapped CLI session in workspace-write mode and a target writable by
the user under `~/tmp`. The separate `codex-sandbox` Bubblewrap launcher still
restricts its worker to the current checkout; this finding concerns ordinary
wrapped sessions outside that launcher. Recommended action: grant only the
specific audit checkout per session, through a scoped CLI invocation, instead of
adding `~/tmp` globally.

The wrapper's Nix interpolation uses the configured absolute home directory, and
the nested quoting is intended to pass a TOML array as one `--config` value. The
module itself does not set sandbox mode or network access; the added root
applies when the effective mode is workspace-write. The module selects
`pkgs.unstable.codex`, preserves its version for Home Manager, installs
repository-owned context and pinned skill paths, and introduces no privileged
service or network endpoint. Home Manager activation was not run, so generated
wrapper arguments and live deployed state were not dynamically verified. The
Codex binary, generated wrapper output, imported command-rule module, and
declared tools are separate entities, not audited here.

Lower-severity observations were skipped in aggregate. Trivy 0.72.0 ran a
secret-pattern scan on the exact module file and returned zero matches; see
`scanner-evidence.txt`. That scan does not assess Nix semantics, dependencies,
binary behavior, or Home Manager deployment. No source file was changed or
repository code executed.

Official references:
[Codex configuration reference](https://learn.chatgpt.com/docs/config-file/config-reference),
[configuration precedence](https://learn.chatgpt.com/docs/config-file/config-basic),
and
[CLI TOML overrides](https://learn.chatgpt.com/docs/config-file/config-advanced).
