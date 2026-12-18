Revision: 6

# Classify comments

Review existing comments and any new comments you are about to write using these
five categories, each with an explicit label prefix when labeled:

- **Explanation** (`EXPLANATION:`): Explains code to humans who lack the
  background knowledge (including restating syntax or logic). Because agents
  write and maintain the source code, humans rarely need code explanations. Keep
  explanations to a minimum or omit them completely, unless the project's
  `AGENTS.md` says otherwise.
- **Knowledge** (`KNOWLEDGE:`): Explains hidden rules, edge cases, or pitfalls
  specifically for agents (and human maintainers). Without this, changes will
  easily go astray. Add this when a user corrects your mistake, or proactively
  during a retrospective when you spot a trap.
- **Declaration** (`DECLARATION:`): Captures the user's true design intentions
  and constraints (similar to an ADR). Distill these from user prompts. If a new
  prompt conflicts with an existing declaration, judge whether to update the
  declaration or pause and ask the user to clarify.
- **Workaround explanation** (`#WORKAROUND:`): Explains why local code works
  around an upstream bug or limit that we cannot fix ourselves yet. Keep it
  until we upgrade to an upstream version that fixes the issue.
- **Excuse** (`#EXCUSE:`): Justifies a lazy shortcut or hack for a problem we
  can fix locally. Never write new excuses, and actively fix the code behind
  existing ones.

# Handle surprises and stale comments

When code behavior contradicts expectations and causes a surprise, analyze it
and act:

1. **Acceptable surprise**: If the user understands and accepts the behavior,
   and agents also need to learn it to avoid future mistakes, record it as a
   `KNOWLEDGE:` comment.
2. **Unacceptable surprise**: Eliminate the surprise in the code:

- If you fix the root cause directly, no comment is needed.
- If you bypass it with a lazy local hack, that is an Excuse (`#EXCUSE:`)—which
  is never acceptable. Fix the hack and eliminate the surprise.
- If the surprise comes from an upstream dependency we cannot fix right now,
  apply a workaround and document it as a Workaround explanation
  (`#WORKAROUND:`).

**Stale comments**: Regardless of category, if a comment no longer matches the
actual code or behavior, delete it immediately.

# Track workarounds, excuses, and labeled comments

Use explicit category labels so readers and tooling can distinguish them at a
glance. Not every comment needs a label—handle multiline comments by form:

- **API / contract docs (JSDoc, docstrings, `@param`, `@returns`, `@throws`)**:
  Keep standard documentation format without forcing a category label. Only add
  `DECLARATION:` or `KNOWLEDGE:` when embedding a specific design constraint or
  runtime trap inside the block.
- **Linter directives (for example, `// oxlint-disable-next-line ...`)**: Exempt
  from comment labels.
- **Single-line / brief declarations, knowledge, and explanations**: Prefix with
  `EXPLANATION:`, `KNOWLEDGE:`, or `DECLARATION:`. For multiline notes, use
  consecutive line comments with matching indentation and put the label only on
  the first line—do not repeat the label on every line.
- **Tracked workarounds and excuses**: Tag workarounds with `#WORKAROUND:` and
  existing excuses with `#EXCUSE:`. Keep the tracking status right next to the
  code so maintainers know when to delete them. Use a block comment where
  supported, or consecutive line comments with matching indentation.
  1. Line 1: `#WORKAROUND:` or `#EXCUSE:` followed by a short summary.
  2. Line 2: `Date: YYYY-MM-DD` (the date this status was last checked or
     updated).
  3. Line 3: `Status:` followed by the tracking details below:
     - For `#WORKAROUND:`: Include the upstream issue or PR URL and a brief
       status. Use `Pending` if no upstream fix path exists yet, or `Permanent`
       with a reason if upstream will never fix it.
     - For `#EXCUSE:`: Use `Pending` before work starts, a plain-text plan for
       the local fix, or `Permanent` only if the project explicitly decides to
       keep the shortcut. Never put URLs in an excuse status.

```ts
/**
 * #WORKAROUND: Keep createMany calls below PostgreSQL's bind-parameter limit.
 * Date: 2026-12-17
 * Status: [https://github.com/prisma/orm/pull/29468](https://github.com/prisma/orm/pull/29468) Recheck once the fix ships.
 * KNOWLEDGE: A split call can submit concurrent statements on one transaction client.
 */
const LEXICON_INSERT_BATCH_SIZE = 4000;
```

# List labeled comments

If the project has no listing task, copy `assets/list_comments.nu` from the
`project-agents-md` skill to `tasks/list_comments.nu` in the project. Expose the
command through `nurfile` before working on the comment list.

```nu
use tasks/list_comments.nu list-comments

# List labeled source comments and their locations.
export def "nur comments list" [...categories: string]: nothing -> table {
    list-comments ...$categories
}
```

Run `nur comments list` from the project root to list all labeled comments, or
pass `explanation`, `knowledge`, `declaration`, `workaround`, or `excuse` to
filter the list. The command shows file paths and line numbers, sorted from
oldest to newest. You can also run `nu tasks/list_comments.nu` directly with the
same arguments.

# Clean up workarounds and excuses

Run `nur comments list workaround excuse` and pick the oldest actionable item
based on its date and status. Work on one item at a time. Inspect the code that
the comment describes and check the upstream or dependency status before
changing anything. Delete the comment once the workaround or shortcut is gone.

Skip an item for now if its status shows it is still waiting on an external step
(for example, an upstream PR awaiting review or release) and there is nothing to
do locally. Revisit skipped items once their upstream status changes, and update
the `Date:` line whenever you update a status.

# Lint comment format

Install the `tyrant-comments` rule group for the project's linter. It **only**
validates labeled comments (`EXPLANATION:`, `KNOWLEDGE:`, `DECLARATION:`,
`#WORKAROUND:`, and `#EXCUSE:`): valid label prefixes, calendar dates for
tracked items, and the order and format of tracking fields. It does **not**
require every comment in the codebase to carry a label, and it ignores standard
JSDoc / docstrings, ordinary unlabeled comments, and linter directives. For
multiline line comments, use consecutive comment lines with the same
indentation.

You still need to review manually whether a comment fits its category, is stale,
or can be removed. The linter only checks formatting—it does not check upstream
URLs or verify statuses. Languages without a supported linter rely on manual
review.

## Oxlint

Merge this into the project's configuration for JavaScript and TypeScript files:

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

Load the plugin and enable `enforce-comment-format` in the project's
configuration. Merge these options into existing sections:

```toml
[tool.pylint.main]
init-hook = "import sys; from pathlib import Path; sys.path.insert(0, str(Path.cwd()))"
load-plugins = ["tools.tyrant_comments.pylint"]

[tool.pylint."messages control"]
enable = ["enforce-comment-format"]
```

The rule reads Python line comments, including source passed via `--from-stdin`.
Put `#` before the label:

```python
# #EXCUSE: Keep the duplicate parser until both callers can share one.
# Date: 2026-12-17
# Status: Pending
parsed = parse_legacy_input(raw)
```

# Verify enforcement

Run the project's normal lint task. Confirm that standard unlabeled
comments/JSDoc, valid `EXPLANATION:` / `KNOWLEDGE:` / `DECLARATION:` prefixes,
and properly formatted `#WORKAROUND:` / `#EXCUSE:` blocks pass, and that a
missing date, invalid status, or an excuse status containing a URL triggers an
error.
