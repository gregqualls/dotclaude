---
name: improve-codebase-architecture
description: Find deepening opportunities in a codebase, informed by the domain language in CONTEXT.md and the decisions in docs/adr/. Use when the user wants to improve architecture, find refactoring opportunities, consolidate tightly-coupled modules, or make a codebase more testable and AI-navigable.
model: opus
---

# Improve codebase architecture

Surface architectural friction and propose **deepening opportunities** — refactors that turn shallow modules into deep ones. Aim: testability and AI-navigability.

## Glossary

Use these terms exactly. Consistent language is the point. Full definitions in [LANGUAGE.md](LANGUAGE.md).

- **Module** — anything with an interface and an implementation (function, class, package, slice)
- **Interface** — everything a caller must know to use the module: types, invariants, error modes, ordering, config. Not just the type signature.
- **Implementation** — the code inside
- **Depth** — leverage at the interface: a lot of behaviour behind a small interface. **Deep** = high leverage. **Shallow** = interface nearly as complex as implementation.
- **Seam** — where an interface lives; a place behaviour can be altered without editing in place. Use this, not "boundary."
- **Adapter** — a concrete thing satisfying an interface at a seam
- **Leverage** — what callers get from depth
- **Locality** — what maintainers get from depth: change, bugs, knowledge concentrated in one place

Key principles (full list in [LANGUAGE.md](LANGUAGE.md)):

- **Deletion test**: imagine deleting the module. Does complexity vanish (pass-through) or reappear across N callers (earning its keep)?
- **The interface is the test surface.**
- **One adapter = hypothetical seam. Two adapters = real seam.**

This skill is *informed* by the project's domain model — `CONTEXT.md` and any `docs/adr/`. The domain language gives names to good seams; ADRs record decisions the skill should not re-litigate.

## Process

### 1. Explore

Read existing documentation first:

- `CONTEXT.md` (or `CONTEXT-MAP.md` + per-context `CONTEXT.md`)
- ADRs in `docs/adr/`

If they do not exist, proceed silently. Do not flag absence or suggest creating them upfront.

Then use `Agent(subagent_type=Explore)` to walk the codebase. Note where you experience friction:

- Where does understanding one concept require bouncing between many small modules?
- Where are modules **shallow** — interface nearly as complex as implementation?
- Where have pure functions been extracted just for testability, but real bugs hide in how they are called (no **locality**)?
- Where do tightly-coupled modules leak across their seams?
- Which parts are untested or hard to test through their current interface?

Apply the **deletion test** to anything you suspect is shallow.

### 2. Present candidates

Numbered list of deepening opportunities. For each:

- **Files** — what is involved
- **Problem** — why the current architecture causes friction
- **Solution** — plain English description
- **Benefits** — explained in terms of locality and leverage, and how tests would improve

**Use CONTEXT.md vocabulary for the domain, [LANGUAGE.md](LANGUAGE.md) vocabulary for the architecture.** If `CONTEXT.md` defines "Order," talk about "the Order intake module," not "the FooBarHandler" or "the Order service."

**ADR conflicts**: only surface candidates that contradict an existing ADR if the friction is real enough to warrant revisiting it. Mark clearly: *"contradicts ADR-0007, but worth reopening because..."*. Do not list every theoretical refactor an ADR forbids.

Do NOT propose interfaces yet. Ask: "Which of these would you like to explore?"

### 3. Grilling loop

Once a candidate is picked, drop into a grilling conversation. Walk the design tree — constraints, dependencies, the shape of the deepened module, what sits behind the seam, what tests survive.

Side effects happen inline as decisions crystallize:

- **Naming a deepened module after a concept not in `CONTEXT.md`?** Add the term to `CONTEXT.md`.
- **Sharpening a fuzzy term during the conversation?** Update `CONTEXT.md` right there.
- **User rejects the candidate with a load-bearing reason?** Offer an ADR, framed: *"Want me to record this so future architecture reviews don't re-suggest it?"* Only when the reason would actually be needed by a future explorer; skip ephemeral or self-evident reasons.
- **Want alternative interfaces?** See [INTERFACE-DESIGN.md](INTERFACE-DESIGN.md).
- **Choosing how to handle dependencies of the deepened module?** See [DEEPENING.md](DEEPENING.md).
