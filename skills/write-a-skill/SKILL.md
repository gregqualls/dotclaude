---
name: write-a-skill
description: Create new agent skills with proper structure, progressive disclosure, and bundled resources. Use when user wants to create, write, or build a new skill.
model: sonnet
---

# Writing skills

## Process

1. **Gather requirements** — ask:
   - What task or domain does this skill cover?
   - Specific use cases that should trigger it?
   - Does it need executable scripts, or just instructions?
   - Any reference materials to bundle?

2. **Draft** — create:
   - SKILL.md with concise instructions (≤200 lines)
   - Reference files (`*.md`) when content exceeds the SKILL.md limit
   - Utility scripts when deterministic operations are repeated

3. **Review with user** — present draft and ask:
   - Does this cover the use cases?
   - Anything missing?
   - Sections too detailed or too thin?

## Structure

```
skill-name/
├── SKILL.md           # Main instructions (required, ≤200 lines)
├── REFERENCE.md       # Detailed docs (if needed)
├── EXAMPLES.md        # Usage examples (if needed)
└── scripts/           # Utility scripts (if needed)
```

## SKILL.md template

```md
---
name: skill-name
description: Brief description. Use when [specific triggers].
model: sonnet  # or opus / haiku, see model-tiering rule
---

# Skill name

## Quick start
[Minimal example.]

## Workflows
[Step-by-step processes with checklists.]

## Advanced
[Link out: see [REFERENCE.md](REFERENCE.md).]
```

## Description requirements

The description is the only thing the agent sees when deciding which skill to load. It must clearly answer:

1. What capability this skill provides.
2. When to trigger it (specific keywords, contexts, file types).

**Format:**
- Max 1024 chars
- Third person
- First sentence: what it does
- Second sentence: "Use when [triggers]"

**Good:** "Extract text and tables from PDFs, fill forms, merge documents. Use when working with PDF files or when user mentions PDFs, forms, or document extraction."

**Bad:** "Helps with documents." (no triggers, indistinguishable from siblings)

## When to add scripts

Add scripts when:
- The operation is deterministic (validation, formatting).
- The same code would be regenerated repeatedly.
- Errors need explicit handling.

Scripts save tokens and improve reliability.

## When to split files

Split into reference files when:
- SKILL.md exceeds ~150 lines (target ≤200 hard cap).
- Content has distinct sub-domains (e.g., finance vs sales schemas).
- Advanced features are rarely needed.

## Review checklist

- [ ] Description includes specific triggers
- [ ] SKILL.md ≤200 lines
- [ ] No time-sensitive info
- [ ] Consistent terminology
- [ ] Concrete examples
- [ ] References go one level deep, not nested chains
- [ ] `model:` set explicitly per `rules/model-tiering.md`
