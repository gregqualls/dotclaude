# Testing

## Test behaviors, not implementations

A good test reads like a specification. "User can check out with a valid cart." "Expired tokens are rejected." It does not care whether the cart is a class, a struct, or a database row.

The signal that a test is implementation-coupled: it breaks during a refactor that changed no behavior. If renaming an internal function broke ten tests, those tests were testing the names.

## Use the public interface

Tests reach the system the way real callers do. HTTP endpoints get hit through the HTTP layer. Service objects get exercised through their public methods. Internal helpers stay internal.

## Integration over heavy mocking

Mocks lie. They pass when the real dependency would fail, and vice versa. Greg has been burned by this: mocked DB tests passed while a prod migration broke. Default to integration tests with real dependencies (a real test database, a real filesystem in a temp dir, a real HTTP server stubbed at the edge).

Mock only when:
- The dependency is an external service you cannot run locally and your test is not testing the integration.
- The dependency is genuinely slow or non-deterministic in a way that breaks the test loop.

When you mock, mock at the *boundary* (the HTTP client, the storage adapter), never internal collaborators.

## TDD when it pays

Use red-green-refactor when:
- The interface is uncertain and you want the tests to design it.
- The behavior is gnarly and you want a safety net before you start refactoring.
- You are fixing a bug, write the failing test first, always.

Skip TDD when:
- You are spiking to learn the shape of a problem. Tests come after.
- You are doing a mechanical change with broad coverage already in place.

## Anti-patterns

- **Horizontal slicing**: writing all tests up front, then all the implementation. Tests written this way describe imagined behavior, not real behavior. Slice vertically: one test, one implementation, repeat.
- **Test the test**: assertions that verify mocks were called rather than effects produced. If the only thing your test asserts is `expect(mock.foo).toHaveBeenCalled()`, the test has no opinion.
- **Snapshot tests for everything**: snapshots calcify the wrong things. Use them sparingly, for output you genuinely want to lock in.
- **Ignored failing tests**: never. If a test is wrong, fix or delete it. A skipped test is a silent liability.

## What to cover

Coverage as a percent is a poor goal. Coverage of the *risky surface* is the goal. The risky surface is:

- Anything that touches money, auth, or user data.
- Boundaries: API contracts, queue messages, file formats.
- Logic with branches that an attacker or a confused user could push into.
- Anything that has broken before. Bugs cluster.

Ship without tests for trivial code, getters, simple wrappers, framework boilerplate. Add tests when the code is non-trivial or has burned someone.
