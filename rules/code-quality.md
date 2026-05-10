# Code quality

## Naming

Names carry the design. A clear name removes the need for a comment. If you cannot name a thing, you do not understand it yet.

- Functions: verbs that describe behavior, not implementation. `chargeCard` over `processStripePayment`.
- Variables: nouns that describe content, not type. `expiredSessions` over `sessions2`.
- Booleans: read like a question. `isExpired`, `hasPaid`, `canEdit`.
- Types and classes: nouns. Avoid suffixes that restate the kind (`UserClass`, `OrderInterface`).
- Avoid abbreviations that are not industry standard. `cfg` is fine; `usrSrv` is not.

## Comments

Default to writing zero comments. Only add one when the WHY is non-obvious: a hidden constraint, a surprising invariant, a workaround for a specific bug, behavior that would surprise a reader. If removing the comment would not confuse a future reader, do not write it.

Never explain WHAT the code does, the names already do that. Never reference the current task, fix, or callers, those rot fast and belong in PR descriptions.

## Dead code

Delete it. Unused code rots silently and confuses readers. If you might need it later, that is what git is for. No `// removed for now` blocks. No commented-out functions kept around for reference.

## Defensive programming, in moderation

- Validate at system boundaries: HTTP input, file parsing, third-party responses, user input.
- Trust internal code and framework guarantees once past the boundary. Internal callers should not need to defend against each other.
- Do not add error handling for cases that cannot happen. If a function returns a non-null value by contract, do not check for null at the caller.
- Define errors out of existence where you can. A type that cannot represent an invalid state is better than runtime checks.

## File structure

- Co-locate things that change together. A controller and the service it uses live near each other.
- Split files when they have multiple distinct readers, not because they exceed N lines.
- The largest file in a module is usually the one carrying its primary responsibility, not a problem.

## Style

Style follows the project's formatter (Pint, Prettier, Ruff, gofmt). Do not argue with the formatter. Do not turn off rules to silence noise; fix the noise.

## Premature optimization

Skip it. Write the obvious version first. Optimize when a profiler or a real user complaint says to. Measured beats imagined every time.
