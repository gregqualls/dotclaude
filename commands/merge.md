---
description: Merge the current branch's PR — verifies CI, archives handoff, tags release, monitors deploy
model: haiku
---

Merge the current branch's PR after QA. Verifies all gates, archives the PR description as the canonical handoff, tags the release if version was bumped, monitors production deploy.

## Steps

1. **Pre-flight:**
   - Refuse if on `main`: "You're on main. Switch to the feature branch to merge its PR."
   - Find PR: `gh pr view --json number,url,title,body,state,mergeable,statusCheckRollup`.
   - If no PR: "No PR found. Run /pr first."
   - If already merged: "PR #N is already merged." Stop.
   - If not mergeable (conflicts): "PR has merge conflicts. Resolve them first." Stop.

2. **Verify CI is green:**
   - `gh pr checks`.
   - If any required check is failing: "CI failing. Fix before merging." Show which.
   - If still running: "CI in progress. Wait, then retry." Stop.

3. **Verify handoff freshness:**
   - The PR body should contain a `<!-- handoff:start --> ... <!-- handoff:end -->` block.
   - If missing or last-updated more than ~24 hours ago (heuristic via `gh pr view --json updatedAt`), warn: "Handoff missing or stale. Run /handoff before merging." Confirm before continuing.

4. **Confirm with Greg:**
   ```
   ## Ready to Merge
   **PR:** #N — <title>
   **Branch:** <branch> → main
   **CI:** All checks passed
   **Handoff:** Present and current

   This will squash-merge and trigger production deploy.
   **Proceed?**
   ```
   Wait for explicit confirmation. NEVER auto-merge.

5. **Archive the handoff** (BEFORE merge so we have the body):
   - Get repo slug: `gh repo view --json nameWithOwner --jq .nameWithOwner | tr '/' '-'` (e.g., `gregqualls-kinhold`).
   - Path: `~/.claude/projects/<slug>/handoffs/<pr#>.md`.
   - Create dirs if needed.
   - Write the entire PR body (minus the HTML markers) plus a header:
     ```
     # PR #N: <title>
     **Merged:** YYYY-MM-DD
     **Branch:** <branch>
     **Commit:** <will be filled after merge>

     ---
     <PR body content here>
     ```

6. **Execute merge:**
   - `gh pr merge <N> --squash --delete-branch`.
   - On failure (permissions, race conditions), surface the error and suggest resolution. Stop.

7. **Update archive with final commit hash:**
   - `git checkout main && git pull origin main`.
   - Get squash commit: `git log -1 --pretty=format:'%h %s' origin/main`.
   - Patch the archived handoff file's `**Commit:**` line with the actual hash.

8. **Tag release (if version was bumped):**
   - Detect version source per project's `.dotclaude.project.yaml` `stack` (or auto-detect):
     - Laravel: `config/version.php`.
     - Node: `package.json`.
     - Python: `pyproject.toml` or `__version__`.
   - Read current version. Check if tag exists: `git tag -l "v<version>"`.
   - If no tag AND the merged PR diff included a version bump:
     - `git tag v<version> && git push origin v<version>`.
     - Report: "Tagged v<version>. GitHub Release will trigger if your repo has a release workflow."
   - Otherwise skip.

9. **Monitor deploy** (if `upsun_project_id` is in `.dotclaude.project.yaml`):
   - Wait 10 seconds.
   - Use `list-activity` MCP tool with the configured project_id, find latest activity on `main` environment.
   - Report status: in_progress / pending / complete / failed.
   - On failure, surface the log via `log-activity` MCP tool.
   - If no Upsun project ID: skip silently. The user's deploy may be on a different platform; do not invent.

10. **Output:**
    ```
    ## Merge Complete
    **PR:** #N merged into main
    **Commit:** <hash>
    **Handoff:** Archived to ~/.claude/projects/<slug>/handoffs/<N>.md
    **Release:** Tagged v<version> — or "No version bump"
    **Production:** <Deploying / Deployed / Skipped (no Upsun configured)>

    Next: /cleanup skill to prune local branches and worktrees.
    ```

## Rules

- ALWAYS confirm before merging. Never auto-merge.
- Use `--squash` and `--delete-branch`. One commit per feature on main.
- Refuse if CI not green.
- Refuse (with confirm-override) if handoff missing/stale.
- Archive the handoff BEFORE merge so the body is preserved.
- Never invent platform behavior; if Upsun (or another deploy target) is not configured for the project, skip the deploy step rather than guessing.
- Never push to main directly under any circumstance.
