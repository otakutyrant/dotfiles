Revision: 5

# Classify comments

Review existing comments and proposed additions using these six categories.

- **Syntax tautology.** Explains what the code's syntax means. For example,
  `// Wait for the promise to settle` above `await save()` just explains what
  `await` does.

- **Logic tautology.** Restates behavior visible in the code. It can help
  readers understand the logic without tracing the implementation.

- **Workaround explanation.** Explains why local code compensates for an
  upstream limitation or bug. An upstream fix can make both the workaround and
  its explanation obsolete.

- **Excuse.** Justifies a shortcut the project can fix locally. Leaving the
  shortcut in place can encourage agents to repeat it elsewhere.

- **Stale comment.** Describes code or implementation details that no longer
  apply.

- **Other.** Covers comments such as API documentation and decision records.

# Apply the comment rules

- Remove syntax tautologies and stale comments.

- Actively fix the shortcuts that excuses justify and pursue upstream fixes for
  workarounds. Remove the corresponding comments when the underlying code no
  longer needs them.

- Follow the project's `AGENTS.md` for whether it allows logic tautologies and
  other comments.

- Label logic tautologies, workaround explanations, and excuses with
  `#LOGIC-TAUTOLOGY:`, `#WORKAROUND:`, and `#EXCUSE:`, respectively. Linters can
  check these labels.

# Comment sources

The same rules apply to comments from two sources.

- **User prompts.** When the project's `AGENTS.md` allows new comments, turn
  durable local intent into self-contained source comments in an allowed
  category.

- **Existing comments in the codebase.** Classify them and apply the rules for
  their category.

When a user asks a question or expresses confusion, answer the question and
record any durable clarification that belongs in the source under these rules.

# Track workarounds and excuses

Keep the status beside the workaround so maintainers can tell what needs to
happen before they remove it. An upstream fix often starts with an issue and
continues in a pull request. Upstream may merge the fix or decline it
permanently. A merged fix may still need to reach the project's dependencies.
For example, dotfiles may need to wait for nixpkgs to merge a package update and
publish a release that includes it.

Use a block comment where the project's syntax rules permit it. Use the same
fields in consecutive line comments where required.

1. Start with `#WORKAROUND:` or `#EXCUSE:` and a short explanation on the same
   line.
2. Put `Date: YYYY-MM-DD` on the second line. Record the date the status was
   last updated so maintainers can tell how long it has been in that state.
3. Put `Status:` on the third line. Add any extra context below it.

For a workaround, use the upstream issue or pull request URL followed by a brief
status or next step. Use `Pending` when the workaround is recorded but removal
work has not started and its resolution path is still unknown. Use `Permanent`
with a brief explanation when there is no planned upstream resolution.

For an excuse, use `Pending` before work starts, a plain-text plan for the local
fix, or `Permanent` when the project has decided to keep the shortcut. Keep URLs
out of the status.

```ts
/**
 * #WORKAROUND: Keep createMany calls below PostgreSQL's bind-parameter limit.
 * Date: 2026-12-17
 * Status: https://github.com/prisma/orm/pull/29468 Recheck once the fix ships.
 * A split call can submit concurrent statements on one transaction client.
 */
const LEXICON_INSERT_BATCH_SIZE = 4000;
```

# List labeled comments

If the project has no listing task, copy `assets/list_comments.nu` from the
`project-agents-md` skill to `tasks/list_comments.nu` in the project. Expose the
command through `nurfile` before starting work on the comment list.

```nu
use tasks/list_comments.nu list-comments

# List labeled source comments and their locations.
export def "nur comments list" [...categories: string]: nothing -> table {
    list-comments ...$categories
}
```

Run `nur comments list` from the project root to list all three categories, or
pass one or more of `logic-tautology`, `workaround`, or `excuse` to filter the
list. The command shows the file path and line number and lists dated
workarounds and excuses together from oldest to newest. The script also runs
directly with `nu tasks/list_comments.nu` and the same arguments.

## Work through workarounds and excuses

Run `nur comments list workaround excuse` and use the dates and statuses to
choose the oldest actionable item. Work on one item at a time. Inspect the
owning code and verify any dependency or upstream status before making a change.
Remove the comment when the shortcut or workaround is gone.

Skip an item for the current pass if its latest status shows it is waiting on an
external step and there is no useful local action. For example, if an upstream
fix is awaiting review or has merged and is awaiting a release, continue with
the next actionable item. Revisit skipped items when their blocking state
changes. Update the recorded date when the status changes.

# Lint comment format

Install the `tyrant-comments` rule group for the project's selected engine. The
checks validate recognized hash-prefixed labels, calendar dates, and the order
and content of the tracking fields. For a multiline line comment, use
consecutive comment lines with the same indentation.

Review whether a comment belongs in its category, should carry a label, is
stale, or can be removed along with a workaround. The rules check the written
format. They do not consult upstream or verify the status. Languages without one
of the supported engines rely on manual review.

## Oxlint

Merge this into the project's configuration for the relevant JavaScript and
TypeScript files.

```ts
jsPlugins: [
  {
    name: "tyrant-comments",
    specifier: "./tools/tyrant_comments/oxlint/index.ts",
  },
],
rules: {
  "tyrant-comments/enforce-comment-format": "error",
},
```

The rule reads actual line and block comments.

## Pylint

Load the installed plugin and enable `enforce-comment-format` in the project's
configuration. Merge the options into existing sections.

```toml
[tool.pylint.main]
init-hook = "import sys; from pathlib import Path; sys.path.insert(0, str(Path.cwd()))"
load-plugins = ["tools.tyrant_comments.pylint"]

[tool.pylint."messages control"]
enable = ["enforce-comment-format"]
```

The rule reads Python line comments from the source Pylint is checking,
including source supplied through `--from-stdin`. Use Python's comment delimiter
before the label.

```python
# #EXCUSE: Keep the duplicate parser until both callers can share one.
# Date: 2026-12-17
# Status: Pending
parsed = parse_legacy_input(raw)
```

## Verify enforcement

Run the project's normal lint task. Confirm that a correctly formatted comment
passes and that a missing date, invalid status, or excuse status containing a
URL produces a diagnostic.
