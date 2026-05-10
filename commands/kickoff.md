---
description: Start-of-session briefing — reads context across PR, git, issues, ROADMAP, and presents what's next
model: sonnet
---

Run a session kickoff for the current project. Read all relevant context and present a concise briefing so work can start immediately.

## Steps

1. **Detect project context.** Read `.dotclaude.project.yaml` from the repo root if present. It may declare:
   - `repo_owner` and `repo_name` (otherwise infer from `gh repo view --json owner,name`)
   - `upsun_project_id`
   - `milestones:` map (label or phase to milestone number)
   - `priority_label` (default `priority`)
   - `stack` override (laravel, node, python, etc.)

2. **Read carry-over context (in priority order):**
   - **Open PR for current branch:** `gh pr view --json number,title,body,state,statusCheckRollup`. The `<!-- handoff:start -->` block in the PR body is the canonical handoff for this branch. Parse it.
   - **Most recent merged PR's archived handoff:** if `~/.claude/projects/<repo-slug>/handoffs/` exists, read the most recent `<pr#>.md`.
   - **Project README context:** read `CLAUDE.md` and `CLAUDE.local.md` at the repo root if present.
   - **Roadmap:** read `docs/ROADMAP.md` if it exists.
   - **Latest CHANGELOG entry:** read the top entry of `CHANGELOG.md` if it exists.
   - **Local handoff fallback:** read `.claude/handoff.md` only if no open PR was found and no archived handoff exists. (Stale handoff drift is the bug we are avoiding.)

3. **Sync git state.** Always fetch first so nothing downstream uses stale refs:
   - `git fetch origin --prune`
   - **Refresh local main**: find the main worktree path from `git worktree list` (the line tagged `[main]`, or current directory if not in a worktree). Then check `git -C <main-path> rev-list --left-right --count origin/main...main`:
     - `0	0` → already current.
     - `N	0` (only behind) → fast-forward with `git -C <main-path> merge --ff-only origin/main`.
     - `N	M` with M>0 (diverged) → STOP. List local-only commits with `git -C <main-path> log origin/main..main --oneline`. Ask: "Local main has M commits not on origin/main. Usually these are squash-merge dupes. Safe to `reset --hard origin/main`?" Do NOT auto-reset.
   - `git status` for uncommitted changes; `git log --oneline -5`; `git branch --show-current`.
   - **Worktree freshness**: if inside a worktree, run `git rev-list --left-right --count origin/main...HEAD`. If the left number is greater than zero, flag it: "This worktree is N commits behind origin/main. Consider rebasing before continuing."

4. **GitHub pulse:**
   - **Milestones (use API, not `gh milestone`):** `gh api repos/<owner>/<repo>/milestones --jq '.[] | {title, due_on, open_issues, closed_issues, state}'`. Show progress as `closed/(open+closed)` and a percent. Highlight the active milestone (lowest phase with open issues). Flag any past-due or within 7 days.
   - **Open PRs:** `gh pr list --state open`. Note any stale or needing review.
   - **Current priority issues:** if `.dotclaude.project.yaml` declares a `priority_label`, run `gh issue list --state open --label "<label>"`. Otherwise show top 5 most recently updated open issues.
   - **Recently closed momentum check:** `gh issue list --state closed --limit 5`.

5. **Present the briefing.** One screen, scannable, ADHD-friendly:

   ```
   ## Session Briefing — YYYY-MM-DD

   **Repo:** <owner/name> — <branch> at <commit>
   **Last session:** <one line from PR/handoff/changelog>

   ### Milestones
   - **<title>** — N/M done (P%) ← active
   - <other open milestones with progress>

   ### Open PRs
   - #N <title> — <CI status>
   - or "None"

   ### Priority Queue
   - #N <title> (size, labels)
   - (top 3-5 from priority_label or recently updated)

   ### Recently Shipped
   - #N <title> (closed YYYY-MM-DD)

   ### Blockers / Carry-over
   - <from PR handoff block, archived handoff, or git state>

   **What do you want to focus on?**
   ```

6. **Quality tool health check.** Detect the stack and verify formatters/linters are configured:
   - `composer.json` + `pint` in dev-deps? If yes, expect `pint.json` (or default config). If `phpstan.neon` exists, note it.
   - `package.json`? If yes, expect `prettier` config or `eslint.config.js` / `.eslintrc*`.
   - `pyproject.toml`? Expect `ruff` config.
   - Flag missing configs: "Quality tool config missing for detected stack — `/check` may be incomplete."

7. **Branch creation offer.** After the briefing:
   - Identify the next priority issue (top of priority queue).
   - Offer: "Want to start on **#N — <title>**? I'll create `feature/<N>-<slug>` from latest main."
   - On yes:
     - `git checkout main && git pull origin main`
     - `git checkout -b feature/<N>-<slug>`
     - Confirm: "Branch created. Ready to code."
   - If a worktree is preferred, use `git worktree add ../<repo>-<slug> -b feature/<N>-<slug>`.

## Rules

- This is a briefing, not work. Do not start coding (except branch creation if Greg opts in).
- Keep the briefing to one screen. Do not dump entire files.
- If the repo is dirty (uncommitted changes, wrong branch), flag it prominently at the top.
- Always end by asking what to focus on.
- If `gh` is not authenticated, surface that and instruct: "Run `gh auth login` to enable GitHub-aware features."
