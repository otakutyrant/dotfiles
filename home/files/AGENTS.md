# Choose a workspace for the task

Use a dedicated linked Git worktree and branch for each trusted Codex editing
session. A session may own multiple worktrees. Each worktree belongs to one
session. Create the worktree under `/tmp` using
`{repo-name}-{agent-name}-{date}-{branch-name}`, such as
`nixpkgs-codex-20261214-bump-wayshot`. Reuse an existing worktree only after
checking that it belongs to the session and points to the intended branch.

Use a dedicated standalone clone for each sandboxed session. Start the trusted
launcher at the clone root so it can verify the public GitHub origin. The
launcher requires the clone to have its own `.git` directory.

For a direct read-only review, use the existing checkout. Follow the sandbox
requirements whenever the review runs through a sandboxed agent.

When the work is done, if the user confirms or the previous prompts allows,
rebase the current branch on the main branch and use fast-forward merge.

End every final response with `Directory: <directory name>` or
`Directory: None.`, listing exactly the directories involved to do the current
task in the session. Do not include those directories involved by the already
completed task and therefore unrelated to the current task.

# Disclose applied skills in every final response.

End every final response with `Skills applied: <skill names>`, or
`Skills applied: None`, listing exactly the skills applied to the single prompt
that triggered that response. Do not include skills applied only to earlier
prompts in the conversation.
