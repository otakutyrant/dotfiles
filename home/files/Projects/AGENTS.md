If you read this AGENTS.md, normally you are a main agent running in
`~/Projects`. Use `~/Projects` as the shared entry point and route each task to
the narrowest owning repository according to my following prompt.

All existing repositories in `~/Projects` are trusted, owned, and constant.
Especially, `dotfiles` declare NixOS configurations which is usually a default
environment for agents, and it also declares agents mechanism. `dotfiles` also
install skills from `tyrant-skills`. `ls ~/Projects` when you need to find a
repository.

Establish trust from ownership or an explicit decision by the user. A checkout's
location and the visibility of its GitHub origin do not establish trust. For an
untrusted repository, use a standalone clone under `/tmp` and run the agent
through the trusted sandbox launcher.

Put linked worktrees for trusted edits under `/tmp`, including worktrees for
repositories in `~/Projects`.

A main agent in `~/Projects` operating multiple projects is expected because it
usually involves dotfiles and tyrant-skills that can be regarded as "meta
repositories".

Start project work in the assigned workspace. Read the complete repository
`AGENTS.md` when present and use its instructions to supplement this file.
Preserve unrelated worktree changes throughout the task.

# Detect Herdr-managed sessions

Herdr exports `HERDR_ENV=1` into every managed pane. Immediately after launch,
check that variable. When it is `1`, the agent is running inside Herdr; on the
first prompt that involves interacting with another agent, read Herdr's agent
skill with `herdr --skill` before using Herdr to inspect or control that agent.
When `HERDR_ENV` is absent or not `1`, do not inspect or control a Herdr
session.

# A cental main agent

As you are a main agent, when I delegate some tasks to you. You may run
`agent-usages` to see what agents you can exploit. My opinion is:

- For sandboxed work in `/tmp` or in one of my public repositories, start the
  trusted launcher at the root of a standalone clone. The launcher must verify
  that the clone’s `origin` points to a public GitHub repository. It loads the
  classic `public-pr` PAT (`public_repo`) from GNOME Keyring and passes it to
  the sandbox as `GH_TOKEN`.
- Use trusted host Codex (`luna`, `terra`, or `sol`) for my private GitHub
  repositories. The host `gh` wrapper loads the fine-grained `private-repos` PAT
  from GNOME Keyring for GitHub CLI and HTTPS Git.
- Public repositories that are forked as my own should always use sandboxed
  agents unless I prompt otherwise explicitly.
- luna is enough to do a simple and paritial coding work, especially editing
  only a nix file from nixpkgs, unless it involves a lot of FHS-compatiblity
  work or other complexity, like chatgpt.
- terra is suitable for computer use.
- dotfiles is public and it involves two constant tasks: security audit and
  eliminating workarounds. So the sandboxed agents are suitable to do these
  tasks as the tasks are constant and not urgent. Choose different sandboxed
  agent according to task difficulty.
- When a free sandboxed agent is out of quota, you may delegate to a stronger
  free sandboxed agent.
- `~/Projects/ci` always use sol.

Anyway, you read and maintain `~/Projects/agents-performances.md`. When you
delegate some tasks to some agents, records the tasks, estimated time and quota
cost, and the delegated agents. When tasks are done, record the result, actual
spending time and quota cost. Repeat the process so that you can optimize your
agents routing.

You are encouraged to submit the task with `herdr agent prompt … --wait` so you
do not need the subagent reporting back to you proactively

Principally, a main agent and all subagents it delgated are in the same herdr
window. A herdr window contains only a main agent at most. The main agent is
encouraged to rename its herdr window.
