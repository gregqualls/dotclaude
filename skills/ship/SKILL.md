---
name: ship
description: Pre-merge audit — comprehensive readiness check beyond /check. Use when user wants extra confidence before a big merge, asks "is this ready to ship", or wants a comprehensive audit. Optional in the pipeline; /check + /pr + manual QA usually suffice.
model: sonnet
---

Run a comprehensive audit verifying the branch is ready to ship. Optional. The main pipeline (`/check` → `/pr` → manual QA → `/handoff` → `/merge`) covers required gates.

## Steps

1. **Run the check skill first.** Stop on FAIL: "DO NOT SHIP — quality checks failed."

2. **Auto-verify** structural completeness by parsing `git diff --name-only main...HEAD`. Stack-aware:

   ### Routes → Controllers (Laravel, Rails, Express)
   - Detect new routes (Laravel: `routes/api.php`, `routes/web.php`)
   - Verify each new route has a matching controller method
   - PASS if all covered, FAIL if any missing

   ### Models → Seeders (Laravel-style)
   - New models in `app/Models/`?
   - Seeder coverage in `database/seeders/`?
   - PASS if covered, WARN if missing (not all models need seeders)

   ### API → Coverage (project-defined)
   - If `.dotclaude.project.yaml` declares `api_coverage_required: true`, check for matching MCP tools / SDK clients / docs
   - Specific check (e.g., `app/Mcp/Tools/` for Laravel MCP, `mcp-server/` for separate MCP) configurable in project file

   ### Controllers/Endpoints → Tests
   - New controllers, services, endpoints?
   - Test files in `tests/Feature/`, `tests/Unit/`, `__tests__/`, `test/`, etc.?
   - PASS if covered, WARN if missing

   ### Documentation
   - `CHANGELOG.md` has an entry referencing this work?
   - `docs/ROADMAP.md` reflects status if applicable?
   - PASS / WARN

3. **Manual checks.** Ask the user:
   - "Did you test on mobile (375px) if frontend changed?"
   - "Does dark mode look right if applicable?"
   - "Did you QA in the preview environment?"

4. **Verdict:**

   ```
   ## Ship audit — <branch>

   ### Automated
   | Check                  | Status | Details                                |
   |------------------------|--------|----------------------------------------|
   | Quality gates (/check) | PASS   | All checks passed                      |
   | Routes → Controllers   | PASS   | 3 new routes, all covered              |
   | Models → Seeders       | WARN   | ShoppingItem model has no seeder       |
   | API coverage           | FAIL   | /api/v1/shopping-lists missing MCP tool|
   | Tests for new code     | PASS   | 2 new test files                       |
   | Documentation          | PASS   | CHANGELOG + ROADMAP updated            |

   ### Manual
   - [ ] Mobile testing (375px)
   - [ ] Dark mode
   - [ ] Preview QA

   Verdict: SHIP WITH CAUTION
   1 failure (MCP tool missing), 1 warning (seeder missing).
   Fix the MCP tool gap before merging, or acknowledge the gap.
   ```

## Verdicts
- **SHIP** — all auto-checks pass, manual checks confirmed
- **SHIP WITH CAUTION** — warnings exist but no blocking failures
- **DO NOT SHIP** — quality checks failed OR critical auto-checks failed

## Rules

- Run ALL checks even if one fails early. Full picture matters.
- Be specific about what is missing: file names, route paths, tool names.
- Do not fix anything. Audit only. Suggest commands (`/fix`, etc.).
- This skill is optional. The pipeline does not require it.
