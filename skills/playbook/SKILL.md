---
name: playbook
description: Pipeline guide — detects current pipeline position from git/PR/handoff state and suggests the next step. Use when user is unsure what to do next, asks "what's next", or wants pipeline guidance. Surfaces the kickoff → code → pr → qa → handoff → merge → cleanup flow.
model: haiku
---

Figure out where the user is in the development pipeline and suggest the next step.

## Steps

1. **Detect signals (in order):**

   - `git branch --show-current`: on `main` or feature branch?
   - `git status --porcelain`: uncommitted changes?
   - `git log main..HEAD --oneline 2>/dev/null`: any commits beyond main?
   - `gh pr view --json number,state,statusCheckRollup,body 2>/dev/null`: PR exists? CI state? Handoff block in body?
   - Look at recently merged PRs and any archived handoffs in `~/.claude/projects/<repo-slug>/handoffs/`.

2. **Determine pipeline position:**

   | State | Signals | Position | Next |
   |---|---|---|---|
   | Fresh on main | branch=main, clean | START | `/kickoff` |
   | Branched | branch=feature/*, no commits yet | PLAN | Pick an issue, start coding |
   | Coding | feature branch, uncommitted changes | CODE | Keep coding, then `/review` (skill) |
   | Code complete | feature branch, clean, commits ahead of main | REVIEW | `/review` skill |
   | Reviewed | review run | CHECK | `/check` skill (or it runs inside `/pr`) |
   | Ready for PR | check passed | PR | `/pr` |
   | PR open, CI running | PR exists, CI in flight | QA | `/qa` skill, then manual testing |
   | QA done | CI green, manual tests done | HANDOFF | `/handoff` |
   | Handoff in PR | PR body has handoff block | MERGE | `/merge` |
   | Just merged | PR merged, on main | CLEANUP | `/cleanup` skill |

3. **Show position:**

   ```
   ## Pipeline — <branch>

   /kickoff -> code -> /review -> /check -> /pr -> /qa -> /handoff -> /merge -> /cleanup

   You are at: CHECK

   Run `/check` (skill) or just `/pr` (which runs check internally).

   Status:
   - Branch: feature/65-shopping-lists (4 commits ahead of main)
   - Working tree: clean
   - PR: not created yet
   - Handoff: PR will include it on creation
   ```

4. **Edge cases:**
   - On main with uncommitted changes: "Stash or commit before starting a feature."
   - Feature branch with no commits yet: "You are branched but not coding yet. Start coding."
   - PR exists but CI failed: "CI failed. Check with `/qa` skill or fix and push."

5. If the user says yes, run the suggested command/skill immediately.

## Rules

- Guide, not a gate. The user can skip steps.
- Never suggest a downstream step without the upstream done (do not suggest `/pr` if `/check` would fail).
- Keep output to one screen. Visual hierarchy, not paragraphs.
- Be opinionated. One next step. Not a menu.
- If clearly a session start (on main, clean), just suggest `/kickoff` without the full visual.
