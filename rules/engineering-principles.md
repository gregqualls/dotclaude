# Engineering principles

Distilled from John Ousterhout's *A Philosophy of Software Design*, Hunt and Thomas's *The Pragmatic Programmer*, and Robert Martin's *Clean Code*. The principles, not the dogma.

## Complexity is the enemy

Complexity is anything that makes software hard to understand or modify. It compounds. Every shortcut today is rent paid every day after. Two forces drive complexity:

- **Dependencies**, when one piece of code requires another to behave a certain way.
- **Obscurity**, when the information needed to do work is not where it should be.

Tactical effort to reduce complexity always beats heroics later. Boy-scout the code: leave it cleaner than you found it.

## Deep modules

A deep module hides a lot of behavior behind a small interface. Callers see a simple surface; the implementation does the hard work.

A shallow module exposes nearly everything. Its interface is almost as complex as its body. Shallow modules add work without adding value, callers must learn both the interface and the implementation.

When designing or refactoring, ask: **does this module deepen, or just relocate complexity?** If the interface is wider than the implementation, you have a wrapper, not a module.

## Good code is easy to test

If a function is hard to test, the design is wrong, not the test. Tests pull on the seams. When seams are bad, tests reveal it first. Listen to the test pain.

- Pure functions are easy to test. Prefer them at the core.
- Stateful code is testable when state is injected. Resist hidden globals and singletons.
- Wide side effects (networking, filesystem, time) belong at the edges, not the middle.

## DRY, in the right form

DRY (Don't Repeat Yourself) is about *knowledge*, not characters. Two functions that look similar but encode different knowledge are not duplication, deduplicating them couples concepts that need to evolve separately. Three nearly identical lines often beat a premature abstraction.

The signal: when one fact about the system would need to change in N places, that is duplication. When two changes happen to look alike but stem from different facts, leave them alone.

## YAGNI

You Aren't Gonna Need It. Do not build for hypothetical futures. Add the abstraction the third time you see the duplication, not the first. Premature abstraction is more expensive than the duplication it prevents.

## Orthogonality

Independent things stay independent. Auth should not know about analytics. The pricing engine should not know how invoices render. When two unrelated features touch the same change, the design is leaking.

## Define errors out of existence

Where possible, design types that make invalid states unrepresentable. A `NonEmptyList` cannot be empty. A parsed `Email` is always valid. Errors caught at the type level cost zero runtime checks.

## Tracer bullets

When uncertain, build the thinnest end-to-end slice first, real input through real code to real output. Each follow-on test or feature improves on the last. Avoid horizontal slicing, do not write all the tests then all the implementation.

## The interface is the test surface

Test through the public interface, not internal helpers. If your tests reach into private methods, the interface is wrong. A test that breaks during a refactor that did not change behavior was testing implementation, not contract.

## Small steps

Refactor in tiny commits. Each commit leaves the system working. Big-bang refactors are how teams lose weeks. Make the change easy, then make the easy change.

## Do not over-engineer

The job is to ship value, not artifacts. The fewest moving parts that solve the problem usually wins. Beware of cleverness, code that is fun to write is usually painful to read.
