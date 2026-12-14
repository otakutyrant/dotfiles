# Choose a workspace for the task

A session normally follows one task. Compare each new request with the work
already done in the session. A request that continues, corrects, or completes
the same objective is part of that task. A session can also handle separate
tasks when the user asks for them.

Use a dedicated linked Git worktree and branch for trusted Codex edits. Reuse
the session's worktree for closely related requests when the repository and
branch are still suitable. Create a separate worktree when a new task needs
isolation from earlier work. Each worktree belongs to one session. Create new
worktrees under `/tmp` using `{repo-name}-{agent-name}-{date}-{branch-name}`,
such as `nixpkgs-codex-20261214-bump-wayshot`.

Use a dedicated standalone clone for each sandboxed session. Start the trusted
launcher at the clone root so it can verify the public GitHub origin. The
launcher requires the clone to have its own `.git` directory.

For a direct read-only review, use the existing checkout. Follow the sandbox
requirements whenever the review runs through a sandboxed agent.

## Integrate completed work

When the user authorizes integration, rebase the task branch onto the main
branch and fast-forward merge.

When the user asks to squash commits, you may do it directly in the main
branch's existing checkout. Verify the commit range and preserve unrelated work.

# Report the directories used

End every final response with `Directory: <directory name>` or
`Directory: None.`, listing exactly the directories involved to do the current
task in the session. Do not include those directories involved by the already
completed task and therefore unrelated to the current task.

# Disclose applied skills in every final response.

End every final response with `Skills applied: <skill names>`, or
`Skills applied: None`, listing exactly the skills applied to the single prompt
that triggered that response. Do not include skills applied only to earlier
prompts in the conversation.
