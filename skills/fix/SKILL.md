---
name: fix
description: Auto-fix formatting and lint issues for the detected stack — Pint, Prettier, ESLint, Ruff, etc. Use when user wants to fix lint errors, format code, clean up style issues, or asks for auto-fix. Most format-on-save work is now done by the format-on-save hook with no token cost; use this skill for batch fixes.
model: haiku
---

Auto-fix formatting and lint for the current project's detected stack. Diagnostics first, fixes second, re-check third.

## Stack detection

See [check skill](../check/SKILL.md) for detection logic. Reads `.dotclaude.project.yaml` `stack:` override or auto-detects from project root.

## Steps

1. **Diagnostics first.** Show what would change before changing it:
   - Laravel: `./vendor/bin/pint --test`, `npx eslint resources/js/` (if Vue/JS in resources)
   - Node: `npx prettier --check .`, `npx eslint .`
   - Python: `ruff format --check`, `ruff check`
   - Rust: `cargo fmt --check`, `cargo clippy`
   - Go: `gofmt -d .`, `go vet ./...`
   - Report counts: "Found N format issues and M lint issues."

2. **Apply fixes:**
   - Laravel: `./vendor/bin/pint`; `npx eslint resources/js/ --fix` if frontend touched
   - Node: `npx prettier --write .`; `npx eslint . --fix`
   - Python: `ruff format`; `ruff check --fix`
   - Rust: `cargo fmt`; `cargo clippy --fix --allow-dirty --allow-staged`
   - Go: `gofmt -w .`

3. **Re-check** to verify fixes worked:
   - Re-run the diagnostic step.
   - List any remaining issues that could not be auto-fixed (typically logic-level lint warnings) with file:line so the user can fix manually.

4. **Output:**

   ```
   ## Auto-fix results

   ### Format
   Fixed N files: <list, capped at 10>

   ### Lint
   Fixed M issues. K remain (manual fix needed):
   - resources/js/components/X.vue:42 — no-unused-vars: remove `tempData`

   ### Verification
   - Format: PASS
   - Lint: K errors remaining

   Changes are staged but NOT committed. Review with `git diff` before committing.
   ```

## Rules

- Never commit automatically. Leave changes staged.
- Run diagnostics BEFORE fixing so the user sees what will change.
- Always re-check after fixing.
- If nothing to fix: "Code is already clean."
- Do not touch anything beyond formatters and auto-fixable lint rules. No refactors. No semantic changes.
- Most formatting now happens automatically via the format-on-save hook; this skill is for batch fixes (e.g., after a big merge or when picking up someone else's branch).
