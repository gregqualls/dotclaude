---
name: tdd
description: Test-driven development with red-green-refactor loop. Use when user wants to build features or fix bugs using TDD, mentions "red-green-refactor", wants integration tests, or asks for test-first development.
model: sonnet
---

# Test-driven development

## Philosophy

**Core principle**: Tests verify behavior through public interfaces, not implementation details. Code can change entirely; tests should not.

**Good tests** are integration-style: they exercise real code paths through public APIs. They describe *what* the system does, not *how*. They survive refactors because they do not care about internal structure.

**Bad tests** couple to implementation. They mock internal collaborators, test private methods, or verify through external means (querying a database directly instead of using the interface). The warning sign: a test breaks when you refactor, but behavior has not changed.

See [tests.md](tests.md) for examples and [mocking.md](mocking.md) for mocking discipline.

## Anti-pattern: horizontal slices

**Do NOT write all tests first, then all implementation.** This is "horizontal slicing" — RED becomes "write all tests" and GREEN becomes "write all code."

It produces crap tests:

- Bulk-written tests describe *imagined* behavior, not actual behavior
- You test the *shape* of things (data structures, signatures), not user-facing behavior
- Tests become insensitive to real changes — pass when behavior breaks, fail when behavior is fine
- You outrun your headlights, committing to test structure before understanding the implementation

**Correct approach**: vertical slices via tracer bullets. One test → one implementation → repeat. Each test responds to what you learned from the previous cycle.

```
WRONG (horizontal):
  RED:   test1, test2, test3, test4, test5
  GREEN: impl1, impl2, impl3, impl4, impl5

RIGHT (vertical):
  RED→GREEN: test1→impl1
  RED→GREEN: test2→impl2
  RED→GREEN: test3→impl3
```

## Workflow

### 1. Planning

Before writing any code:

- [ ] Confirm what interface changes are needed
- [ ] Confirm which behaviors to test (prioritize)
- [ ] Identify [deep module](deep-modules.md) opportunities (small interface, deep implementation)
- [ ] Design interfaces for [testability](interface-design.md)
- [ ] List the behaviors to test (not implementation steps)
- [ ] Get user approval on the plan

Ask: "What should the public interface look like? Which behaviors are most important to test?"

You cannot test everything. Confirm exactly which behaviors matter most.

### 2. Tracer bullet

Write ONE test that confirms ONE thing:

```
RED:   test for first behavior → fails
GREEN: minimal code to pass → passes
```

This proves the path works end-to-end.

### 3. Incremental loop

For each remaining behavior:

```
RED:   next test → fails
GREEN: minimal code to pass → passes
```

Rules:
- One test at a time
- Only enough code to pass current test
- Do not anticipate future tests
- Tests focus on observable behavior

### 4. Refactor

After all tests pass, look for [refactor candidates](refactoring.md):

- Extract duplication
- Deepen modules (move complexity behind simple interfaces)
- Apply SOLID where natural
- Run tests after each refactor step

**Never refactor while RED.** Get to GREEN first.

## Per-cycle checklist

```
[ ] Test describes behavior, not implementation
[ ] Test uses public interface only
[ ] Test would survive internal refactor
[ ] Code is minimal for this test
[ ] No speculative features added
```
