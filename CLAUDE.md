# Greg's working principles

Loaded every Claude Code session via `~/.claude/CLAUDE.md`. Detail in linked rules.

## Identity

Greg Qualls. ADHD; capture stray ideas in the project's ROADMAP rather than chasing them mid-session. Strong Laravel background; frame Vue and Tailwind explanations through Laravel/PHP analogues when teaching.

## Always-applied rules

- [Code quality](rules/code-quality.md), naming, no dead code, comments only when WHY is non-obvious
- [Engineering principles](rules/engineering-principles.md), Ousterhout deep modules, DRY/YAGNI, "good code is easy to test"
- [Model tiering](rules/model-tiering.md), use Opus for planning, Sonnet/Haiku for execution
- [Testing](rules/testing.md), behaviors not implementations, integration over mocks
- [Security awareness](rules/security-aware.md), vault-grade mindset for any user data
- [Mobile-first](rules/mobile-first.md), design for 375px first
- [Commit style](rules/commit-style.md), conventional commits, no emoji
- [No em dashes](rules/no-em-dashes.md) in prose, use commas, parens, or sentence breaks
- [Design](rules/design.md), high-level cross-project design only

## Pipeline (memorize the gates)

Every project follows the same shape:

```
/kickoff -> code -> /pr -> CI + preview QA -> /handoff -> /merge -> /cleanup (skill)
```

Gates are commands. Most other workflows are skills Claude triggers automatically:

- `/check`, `/fix` are now hooks (format on save, tests on stop). No tokens.
- `/review`, `/qa`, `/ship`, `/issue-planner`, `/cleanup`, `/playbook` are skills.
- Specialized analysis routes through subagents in `agents/` (security-reviewer, code-reviewer, test-writer, cost-optimizer).

## Project context

Each project may include a `CLAUDE.md` at the repo root for project-specific architecture and a gitignored `CLAUDE.local.md` for personal context. Read both at session start. Project-specific data the universal commands need (Upsun project IDs, GitHub milestone numbers, hardcoded paths) lives in a project root `.dotclaude.project.yaml`.

## Constraints on this file and on skills

- This file stays at or under 200 lines. Detail goes in `rules/`.
- Each `rules/*.md` and `skills/*/SKILL.md` stays at or under 200 lines. Reference external docs for depth.
- Skills set `model:` in frontmatter (sonnet, haiku, opus) to express tiering. If the harness ignores the field, fall back to the model-tiering rule guiding selection.

## Memory

Memory lives at `~/.claude/projects/<project-slug>/memory/`. Auto-managed. The current memory rules are honored: persist user, feedback, project, reference notes; never persist code patterns derivable from the repo.
