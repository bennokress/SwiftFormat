---
name: rebase
description: "Use when syncing the SwiftFormat fork with upstream. Rebases local commits on main on top of nicklockwood/SwiftFormat's main branch. Trigger on /rebase or requests to sync with upstream, pull upstream changes, or rebase onto the original SwiftFormat repo."
keywords: rebase, upstream, sync, fork, swiftformat
---

# Rebase

Syncs the local SwiftFormat fork (`bennokress/SwiftFormat`) with the upstream original (`nicklockwood/SwiftFormat`) by rebasing local commits on top of `upstream/main`.

## Workflow

### 1. Ensure upstream remote

```bash
git remote get-url upstream 2>/dev/null || git remote add upstream https://github.com/nicklockwood/SwiftFormat.git
```

### 2. Fetch upstream

```bash
git fetch upstream
```

### 3. Analyze state

```bash
bash .claude/skills/rebase/scripts/analyze.sh
```

The script determines which scenario applies:

| Scenario | Condition | Action |
|----------|-----------|--------|
| A | HEAD == upstream/main | Nothing to do |
| B | upstream/main is ancestor of HEAD | Already rebased |
| C | HEAD is ancestor of upstream/main | Fast-forward |
| D | Branches diverged | Rebase needed |

Report the scenario and details to the user before taking action.

### 4. Execute based on scenario

- **Scenario A or B**: Report status to user. Done.
- **Scenario C or D**: Register the union merges, then rebase. If successful, report result. If conflicts (non-zero exit), go to step 5.

  ```bash
  git show HEAD:.gitattributes > "$(git rev-parse --git-path info/attributes)"
  git rebase upstream/main
  ```

  While older commits are replayed, the work tree holds an older `.gitattributes`, so its `merge=union` lines would apply too late.

  `CLAUDE.md` and its link `AGENTS.md` belong to upstream alone, the fork's own instructions are in `.claude/rules/fork.md`. After the rebase this prints nothing:

  ```bash
  git diff --stat upstream/main HEAD -- CLAUDE.md AGENTS.md
  ```

  If it prints something, a fork commit changed one of the two files: name the commit from `git log upstream/main..HEAD -- CLAUDE.md AGENTS.md` to the user, with the proposal to move its text to `.claude/rules/fork.md`.

### 5. Handle conflicts

When `git rebase upstream/main` exits with a non-zero code:

1. List conflicted files with `git diff --name-only --diff-filter=U`. If `CLAUDE.md` or `AGENTS.md` is among them, a fork commit changed a file that belongs to upstream:
   - Show the user every such commit up to this one and its text with `git log -p upstream/main..REBASE_HEAD -- CLAUDE.md AGENTS.md`, with the proposal to move the text to `.claude/rules/fork.md`.
   - Take upstream's version without asking: `git checkout upstream/main -- CLAUDE.md AGENTS.md`. This drops the text of all of them, and the commits stay reachable by the hashes you showed.
   - If no other file is in conflict, run `git rebase --continue` and skip the steps below.
2. Report the conflicted files to the user
3. Ask the user using AskUserQuestion with two options:
   - **"Abort rebase"**: Run `git rebase --abort`, report aborted. Done.
   - **"Resolve in Kaleidoscope"**: Continue to step 5a.

#### 5a. Resolve with Kaleidoscope

Ensure ksdiff is configured as a git mergetool, then launch it:

```bash
git config mergetool.ksdiff.cmd 'ksdiff --merge --output "$MERGED" --base "$BASE" -- "$LOCAL" "$REMOTE"'
git config mergetool.ksdiff.trustExitCode true
git mergetool -t ksdiff --no-prompt
```

Use a 600000ms (10 min) timeout for the mergetool command since it blocks until the user finishes resolving.

After the user resolves all conflicts in Kaleidoscope, continue the rebase:

```bash
git rebase --continue
```

If further conflicts arise on subsequent commits, repeat from step 5.

Clean up `.orig` files after successful rebase:

```bash
git clean -f -- '*.orig'
```

## Notes

- All work is assumed to be on the `main` branch
- Upstream remote: `https://github.com/nicklockwood/SwiftFormat.git`
- Kaleidoscope (`ksdiff` at `/usr/local/bin/ksdiff`) is used for conflict resolution
- The skill does NOT push after rebasing -- push separately if needed
