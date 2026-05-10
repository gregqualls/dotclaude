---
name: request-refactor-plan
description: Create a detailed refactor plan with tiny commits via user interview, then file it as a GitHub issue. Use when user wants to plan a refactor, create a refactoring RFC, or break a refactor into safe incremental steps.
model: opus
---

Walk the user through scoping a refactor into the smallest safe commits, then file the plan as a GitHub issue.

## Steps

1. Ask the user for a long, detailed description of the problem and any potential ideas for solutions.

2. Explore the repo to verify their assertions and understand the current state.

3. Ask whether they have considered other options. Present alternatives.

4. Interview the user about the implementation. Be detailed and thorough.

5. Hammer out the exact scope. What changes, what does NOT change.

6. Check test coverage in the affected area. If insufficient, ask about test plans.

7. Break the implementation into tiny commits. Each commit must leave the codebase in a working state. Follow Martin Fowler's advice: "make each refactoring step as small as possible, so you can always see the program working."

8. Create a GitHub issue using the template below.

## Refactor plan issue template

```markdown
## Problem statement
The problem from the developer's perspective.

## Solution
The solution from the developer's perspective.

## Commits
A long, detailed plan in plain English. Tiniest commits possible. Each leaves the codebase working.

## Decision document
Decisions made:
- Modules built or modified
- Interfaces of those modules
- Technical clarifications from the developer
- Architectural decisions
- Schema changes
- API contracts
- Specific interactions

Do NOT include file paths or code snippets. They go stale.

## Testing decisions
- What makes a good test (test external behavior, not implementation)
- Which modules will be tested
- Prior art for similar tests in the codebase

## Out of scope
What is explicitly NOT being changed.

## Further notes (optional)
```
