---
description: Capture session context to PR description (or local fallback). Idempotent, never goes stale.
model: sonnet
---

Capture session context where it can never go stale: in the PR description for the current branch. Re-running just updates it.

## Steps

1. **Detect state:**
   - Current branch: `git branch --show-current`. If on `main`, refuse: "You're on main. Switch to a feature branch first."
   - Open PR for branch: `gh pr view --json number,title,body,headRefName 2>/dev/null`.
   - `gh` auth: if `gh auth status` fails, fall back to local `.claude/handoff.md` (see step 5).

2. **Build the handoff block.** Capture this content:

   ```
   <!-- handoff:start -->

   ## Session Handoff (auto-updated by /handoff)

   **Updated:** YYYY-MM-DD HH:MM
   **Branch:** <branch>
   **Last commit:** <short hash> <subject>

   ### What was done this session
   - <3-5 bullets from `git log main..HEAD --oneline` plus uncommitted changes>

   ### Quality state
   - <Stack-detected results — see step 3>

   ### What's next
   - <1-3 specific next steps in priority order. Pull from open issues, ROADMAP, or context.>

   ### Blockers / gotchas
   - <Anything the next session needs. "None" is fine.>

   ### Open questions
   - <Anything unresolved. "None" is fine.>

   <!-- handoff:end -->
   ```

3. **Quality snapshot (best-effort, do not block on failures).** Detect stack via `.dotclaude.project.yaml` `stack` override or project root files:
   - Laravel (composer.json + Pint): `./vendor/bin/phpunit`, `./vendor/bin/pint --test`, `./vendor/bin/phpstan analyse --memory-limit=512M` if configured.
   - Node (package.json): `npm test --silent`, `npx prettier --check .`, `npx eslint .` (or whatever the project's `lint`/`test` scripts call).
   - Python (pyproject.toml): `pytest -q`, `ruff check`, `ruff format --check`.
   - Mixed: detect both, run both. Capture pass/fail and counts. Record "skipped" if a tool is not configured.

4. **Update CHANGELOG / ROADMAP if needed.** If the session shipped something user-facing and `CHANGELOG.md` lacks an entry for it, append one (ask Greg what was accomplished if unclear). Same for `docs/ROADMAP.md` if a feature changed status. These are the only writes outside the handoff block.

5. **Write the handoff:**

   **Path A — open PR exists:**
   - Read existing PR body via `gh pr view --json body --jq .body`.
   - If body contains `<!-- handoff:start -->` ... `<!-- handoff:end -->`, replace that block.
   - Otherwise append the block to the body (preserve everything that was already there).
   - Push: `gh pr edit <number> --body "<new body>"`.
   - Confirm: "Handoff written to PR #<number> description. Re-run /handoff anytime to refresh."

   **Path B — no open PR yet:**
   - Write the handoff content (without the HTML markers) to `.claude/handoff.md`.
   - Note: "No open PR yet. Handoff saved locally. /pr will promote it into the PR description and clear the local file."

   **Path C — `gh` not authenticated:**
   - Same as Path B. Add: "Run `gh auth login` to enable PR-description handoff."

6. **Show the handoff.** Print what was written and confirm. Ask if anything is missing.

## Rules

- This command does NOT do git operations (commit, push code, merge). Only reads git state and updates the PR body.
- Quality snapshot is informational only. Do not block on failing checks.
- The "What's next" section is the most important part. Be specific. "Continue UI work" is bad. "Implement shopping list module (issue #65)" is good.
- Idempotent: re-running replaces the block, never duplicates it.
- The PR description is the source of truth. Local handoff.md is a fallback used only when no PR exists.
