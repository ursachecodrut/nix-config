---
name: gt-resolve-conflicts
description: Resolve merge conflicts from a halted Graphite (gt) restack, sync, or modify, then continue it. Never pushes or submits. Use when the user says gt restack/sync stopped on conflicts, or asks to resolve conflicts with Graphite.
---

# Resolve Graphite conflicts (no push)

1. `git status` and `git diff --name-only --diff-filter=U` to list conflicted files and see which commit is being replayed.
2. For each file, read every conflict block. Understand both sides (`git log -1 <sha>` for intent if unclear). Keep both sides' intent; usually both changes belong. Never just pick one side to make it go away. Remove all `<<<<<<<`, `|||||||`, `=======`, `>>>>>>>` markers.
3. Check the result:
   - `grep -rn '^<<<<<<<\|^>>>>>>>' <files>` returns nothing.
   - Format and run the tests for touched files (for Elixir: `mix format`, `mix test <files>`; run `mix deps.get` first if `mix.lock` changed).
4. `git add <files>`, then `gt continue` (not `git rebase --continue`, so Graphite keeps tracking the stack). Repeat from step 1 if the next branch in the stack conflicts.
5. When done, show `gt log short` and summarize what each conflict was and how it was resolved.

## Never

- `gt submit`, `gt sync`, `git push`, or any force push. Tell the user to push when they are ready.
- `gt abort` / `git rebase --abort` or `--skip` without asking.
- Resolving a conflict you don't understand: stop and ask.
