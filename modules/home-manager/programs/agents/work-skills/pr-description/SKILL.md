---
name: pr-description
description: Fill the team's PR description template (Motivation, Summary of Changes, Testing Instructions / Screenshots, Dependencies / Special Considerations) from the current branch's changes. Very short bullets, output as markdown. Use when asked to write or fill a PR description.
disable-model-invocation: true
---

# PR description

Write the PR description for the current branch's changes.

## Gather context

1. Find the base: `gh pr view --json baseRefName -q .baseRefName`. If there is no PR, use the parent branch from `gh stack view`, or `main`.
2. Read the changes: `git log --oneline <base>..HEAD`, `git diff <base>...HEAD --stat`, and `git status --short` for uncommitted work. Read the diffs of the key files.
3. Find the ticket id in the branch name (e.g. `vuln-3512-...` → `VULN-3512`). If the Linear MCP is available, read the ticket for the motivation and acceptance criteria.
4. Use what this conversation already knows about the work. Do not invent facts.

## Output

Output only this markdown in one fenced ```markdown block, with nothing before or after it:

```markdown
# Motivation

- <why, one line>
- <ticket id, parent ticket if any>

# Summary of Changes

- <one bullet per meaningful change>

# Testing Instructions / Screenshots

- <steps a reviewer can follow in the UI or shell>

# Dependencies / Special Considerations

- <flags, migrations, stack position, known limits, or "None">
```

## Style

- A few words per bullet. Plain words that are easy to understand.
- Name code with backticks: modules, functions, flags, paths.
- No filler, no recap, no AI attribution.
- Leave out empty bullets. Use "None" if a section has nothing.
- If the user adds extra instructions after the command, follow them.
- Do not create or edit the PR unless the user asks. If they ask, run `gh pr edit --body-file -` with the text.
