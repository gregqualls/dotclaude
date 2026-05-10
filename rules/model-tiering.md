# Model tiering

Use the smallest capable model for the work. Tokens are not free; latency is real; and Opus on a tab-completion task is just slower expensive Sonnet.

## Default tiers

| Tier | Model | Use when |
|---|---|---|
| Heavy thinking | Opus (4.7) | Architecture, planning, multi-step reasoning across many files, novel problems. Whenever the answer requires holding a lot in memory at once. |
| Default work | Sonnet (4.6) | Most coding, refactors, test writing, code review. The bread and butter. |
| Mechanical | Haiku (4.5) | Formatting decisions, applying fixes the diagnostics already named, summarizing diffs, simple explainers, anything that is mostly transcription. |

## Practical rules

- **Plan with Opus, execute with Sonnet.** When a task has a meaningful planning phase (pick approach, identify risks, design data flow), do that with Opus, then drop to Sonnet for the editing.
- **Hooks and scripts run zero tokens.** Anything deterministic (run prettier, run tests, scan for secrets) belongs in a hook, not a model invocation.
- **If a subagent does focused work**, set its `model:` to the cheapest model that can do the job. A code-reviewer that reads diffs and flags patterns can be Sonnet. A security-reviewer chasing subtle auth bugs benefits from Opus.
- **Skill frontmatter `model:` is the lever.** Set it explicitly when the right tier is non-obvious. If the harness ignores `model:`, this rule still guides which skill to invoke when.

## When to escalate

Move up a tier when:

- The task spans more than ~5 files at once and they interact.
- You are designing a contract or interface, not implementing one.
- A previous turn at a lower tier produced shallow or wrong output and the issue is reasoning depth, not missing context.

## When to drop down

Move down a tier when:

- The user has told you exactly what to do, including filenames and the diff shape.
- The task is a mechanical refactor (rename, reformat, extract).
- You are summarizing or restating, not synthesizing.

## Cost discipline

Cheap models per-token, repeated needlessly, still cost more than one well-chosen Opus turn. The goal is not "always Haiku." The goal is "the right model for the work, the first time."
