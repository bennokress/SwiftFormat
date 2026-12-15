---
name: commit
description: "Use when creating git commits in this repository. Invoke with /commit."
keywords: git, commit, stage, version control, rule, fix
---

# Commit

**Read `~/.agents/skills/commit-workflow/SKILL.md` and follow it.** That file holds the whole
workflow: build, test, lint, stage, title, commit. This file only records what is different here.

If that file does not exist, the shared skills are not installed on this machine. Say so and stop,
rather than improvising a commit; the point of the shared workflow is that every repository commits
the same way.

The machine-readable settings for this repository, including what to build and test and how the
prefix works, live in `.claude/commit.json`.

## Specific to this repository

- A change that holds both new rules and fixes becomes several commits: one per new rule, then one
  for the related fixes. Stage the files of each commit with `git add <files>`.
- The title has no body and never mentions AI involvement.
- Linting stays off: the code follows upstream's style, not the shared SwiftFormat rules.
- Before a push, `git pull --rebase origin main`. The workflow `sync-upstream.yml` rebases
  `origin/main` onto `nicklockwood/SwiftFormat` every night at 2:00 UTC and force-pushes, so the
  local `main` can lag behind. The push waits for the user's yes, since it goes to `main`.
- Run `/rebase` only when `sync-upstream.yml` failed with a conflict.
