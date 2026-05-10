---
name: cleanup
description: Post-merge git hygiene — prune worktrees (including stale ones), delete merged branches, fast-forward main. Use when user wants to clean up after a merge, prune worktrees, or asks for "cleanup". Replaces both the old /cleanup and /prune-worktrees commands.
model: haiku
---

Run post-merge git hygiene for the current repo. Pure git operations: no documentation updates.

## Pre-flight

Optional handoff check: if `.claude/handoff.md` exists locally without an open PR (meaning a handoff was written but never promoted), warn: "Local handoff.md exists. Run /handoff or /pr first to make sure context is captured." Continue on confirmation.

## Context detection

- `git rev-parse --git-dir` and check whether the current dir is inside a worktree under `.claude/worktrees/` (or any worktree path).
- If inside a worktree, note its name and branch so we never remove or strand it.

## Steps

1. **Prune dead worktrees:**
   - `git worktree prune` to clean stale refs
   - List directories under `.claude/worktrees/` (and any other worktree roots `git worktree list` shows)
   - Cross-reference: directories without a matching live worktree are orphans, remove them
   - SKIP the current worktree's directory and the `[main]` worktree always

2. **Remove inactive valid worktrees** (worktrees git tracks but are not the current session):
   - Remove with `git worktree remove <path>`
   - If a worktree has uncommitted changes, list them and ask before forcing
   - SKIP the current one

3. **Delete merged branches:**
   - `git branch --merged main` to find branches fully merged into main
   - Delete each with `git branch -d`
   - NEVER delete `main`, NEVER delete the current branch
   - List unmerged branches separately and ask whether to keep, force-delete, or merge first

4. **Fast-forward main** (idempotent):
   - `git fetch origin --prune`
   - Find main worktree path from `git worktree list` (line tagged `[main]`). If we are on main directly, that is the current dir.
   - `git -C <main-path> rev-list --left-right --count origin/main...main` reads `<behind> <ahead>`:
     - `0 0`: already current. Skip.
     - `N 0`: behind only. Fast-forward: `git -C <main-path> merge --ff-only origin/main`.
     - `N M` with M>0: diverged. STOP. List local-only commits with `git -C <main-path> log origin/main..main --oneline`. Ask: "Local main has M commits not on origin/main. Usually squash-merge dupes. Reset to origin/main?" Do NOT auto-reset.
   - **NEVER `git checkout main`** if we are inside a worktree. That kills the session.

5. **Report.** Show what was cleaned, what was kept (and why), current state. If the current worktree's branch was merged, warn: "Your current worktree's branch is merged. This session will be stranded after cleanup. Start a new session and run /kickoff."

## Rules

- NEVER remove the worktree we are currently inside.
- NEVER force-remove a worktree with uncommitted changes without asking.
- NEVER delete unmerged branches without asking.
- NEVER push to main; this skill is local hygiene only.
- Safe to run anytime, even mid-session.
