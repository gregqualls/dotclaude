---
name: review
description: Code review analysis — catches design, security, and convention issues before PR. Read-only. Use when user wants a code review, asks "review my changes", or requests a pre-PR audit. Universal across stacks; reads project conventions from CLAUDE.md, docs/CONVENTIONS.md, and .dotclaude.project.yaml.
model: opus
---

Analyze the current branch's changes against `main` and report issues by category. READ-ONLY: suggest fixes, do not make changes.

## Steps

1. **Get the diff and changed files.**
   - `git diff main...HEAD` for committed changes; `git diff` for uncommitted. Combine.
   - `git diff --name-only main...HEAD` for the file list.

2. **Read the FULL content of each changed file** to understand context, not just the diff.

3. **Read project conventions:**
   - `CLAUDE.md` and `CLAUDE.local.md` at repo root if present
   - `docs/CONVENTIONS.md` if present
   - `.dotclaude.project.yaml` for project-specific scoping rules

4. **Analyze by category:**

### Security (severity: BLOCK)
- Missing tenant scoping (e.g., new query without `where('family_id', $user->family_id)` in a multi-tenant app)
- Missing authorization (new controller actions without Policy / Gate / `authorize()` calls)
- Exposed secrets (API keys, tokens, passwords in code)
- SQL injection risk (raw queries without parameter binding)
- Mass assignment (Models without `$fillable`/`$guarded`)
- XSS vectors (`v-html`, `innerHTML`, `dangerouslySetInnerHTML` with user data)
- CSRF gaps (new routes missing middleware)
- Upload risks (missing MIME/size validation)

### Architecture (severity: WARN)
- Frontend bypassing the API to access data directly
- Missing store/state-management for new features that need it
- Business logic in controllers that should be in a Service class
- N+1 query risks (Eloquent relations in loops without `with()`)
- New API endpoints without corresponding documentation/MCP coverage if the project requires it

### Conventions (severity: WARN)
- Vue components using Options API instead of `<script setup>` if the project uses Composition API
- Missing dark mode classes if the project supports dark mode
- Non-mobile-first breakpoint usage (no base class, only `md:`/`lg:`)
- Custom CSS / inline styles where Tailwind utilities exist
- Naming violations (controllers, stores, routes per project conventions)

### Completeness (severity: INFO)
- New controllers/services without tests
- Missing seeders for new models
- CHANGELOG/ROADMAP not updated for visible changes
- Migrations missing for new model fields

### Performance (severity: WARN)
- N+1 queries
- Missing pagination on unbounded collections
- Heavy library imports where lighter alternatives exist
- Missing indexes for new columns used in `where`/`orderBy`
- Synchronous blocking operations that should be queued

### Accessibility (severity: WARN)
- Missing alt on `<img>`
- Non-semantic clickable `<div>`s
- Icon-only buttons without `aria-label` or sr-only text
- Inputs without labels
- Missing focus styles on custom components
- Contrast risks (custom colors)

### Dependencies (severity: INFO)
- New packages in `composer.json`/`package.json`/`pyproject.toml`
- Justification ask: is this dependency really needed?
- License compatibility (flag GPL/AGPL when project uses MIT/Elastic/Apache)

5. **Output:**

```
## Code review — branch: <branch>

### BLOCK (must fix before PR)
1. [Security] ShoppingListController@index queries without family_id scoping
   → app/Http/Controllers/Api/V1/ShoppingListController.php:42
   → Fix: add `where('family_id', $user->family_id)` or use Policy

### WARN (should fix)
2. [Architecture] New /api/v1/shopping-lists endpoint has no MCP tool
   → Create tool in app/Mcp/Tools/

### INFO (consider)
3. [Completeness] No tests for ShoppingListController
4. [Completeness] CHANGELOG.md not updated

Summary: 1 blocker, 1 warning, 2 info items
```

## Rules

- READ-ONLY. Do not modify files. That is `/fix` or the developer's job.
- Always read the FULL file for changed files. Diff alone misses missing patterns.
- Be specific: file paths and line numbers.
- Security issues are always BLOCK. No exceptions.
- Skip nitpicks. Focus on bugs, security, maintenance debt.
- Cross-reference project's CLAUDE.md and CONVENTIONS.md.
- If no issues: "No issues found. Code looks good for PR."
