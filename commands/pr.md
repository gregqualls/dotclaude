---
description: Create a pull request — runs the check skill as a gate, links issues, includes handoff
model: sonnet
---

Create a pull request for the current branch. Refuses to create if quality checks fail.

## Steps

1. **Pre-flight:**
   - Verify NOT on `main`: refuse with "Switch to a feature branch first."
   - `git status`: warn if uncommitted changes; ask whether to stash, commit, or abort.
   - `gh pr view --json number,url 2>/dev/null`: if a PR exists, surface it and offer to update its description (run /handoff against it) instead of creating a new one.

2. **Extract issue number** from branch name:
   - Patterns: `feature/<N>-<slug>`, `fix/<N>-<slug>`, `chore/<N>-<slug>`, `refactor/<N>-<slug>`.
   - If no number, ask which issue this relates to (or none).

3. **Quality gate (run the check skill).** Trigger the `check` skill which detects the stack and runs lint+typecheck+tests. Refuse to create the PR if any gate fails. Surface the failure table and suggest `/fix` skill or manual fixes.

4. **Tests-exist warning (informational, not blocking).**
   - `git diff --name-only main...HEAD` to see changes.
   - If new controllers/services/components were added but no test files, warn: "No new tests for new functionality. Consider adding tests."

5. **Version bump (optional).** Detect the project's version source:
   - Laravel: `config/version.php` (if it exists with a `'current'` key).
   - Node: `package.json` `version`.
   - Python: `pyproject.toml` `[project] version` or `__version__`.
   - If a version source exists, ask: "Patch / minor / major / skip?" On non-skip, bump and commit `chore: bump version to <new>`. Note the version in the PR body so /merge tags it after squash.

6. **Build the PR:**

   **Title** — generate from branch and issue title:
   - Fetch issue title: `gh issue view <N> --json title --jq .title` (if issue number found).
   - Type mapping: `feature/` → `feat`, `fix/` → `fix`, `chore/` → `chore`, `refactor/` → `refactor`.
   - Format: `<type>: <issue title>` (e.g., `feat: shopping list module`).

   **Body**:
   - Start with project's `.github/PULL_REQUEST_TEMPLATE.md` if it exists; otherwise:
     ```
     ## Summary
     - <3-5 bullets from `git log main..HEAD --oneline` and key diff highlights>

     ## Linked Issues
     Closes #<N>

     ## Test Plan
     - [ ] <stack-aware checklist based on changed files>

     ## Checklist
     - [x] Tested locally
     - [ ] Mobile-first verified (375px) — if frontend changed
     - [ ] Dark mode verified — if frontend changed
     - [x] No credentials committed
     - [ ] API changes documented — if API changed
     ```
   - **If `.claude/handoff.md` exists locally** (handoff written before PR existed): append its content under a `<!-- handoff:start --> ... <!-- handoff:end -->` block. Then DELETE the local file. The PR description now owns the handoff.

   **Labels and milestone:** copy from the linked issue if present.

7. **Push and create:**
   - `git push -u origin <branch>` if not pushed.
   - `gh pr create --title "<title>" --body "<body>" --label "<labels>" --milestone "<milestone>"`.
   - The `Closes #N` in body auto-links and auto-closes on merge.

8. **Output:**
   ```
   ## PR Created
   **PR:** #N — <title>
   **URL:** <github url>
   **Linked Issue:** #N
   **Version:** v<new> (will be tagged on merge) — or "No version bump"
   **CI:** Running... (check with /qa)

   Next: /qa to verify CI + preview environment, then /handoff to update the PR description, then /merge.
   ```

## Rules

- Never create a PR if the check gate fails. No exceptions.
- Always push the branch before creating the PR.
- Always include `Closes #N` if there's a linked issue.
- Use conventional commit format in the title (matches the squash-merge commit).
- Do not over-describe in the summary. 3-5 bullets. The diff speaks for itself.
- If Greg explicitly wants to bypass the gate, he can run `gh pr create` directly. This command enforces the pipeline.
