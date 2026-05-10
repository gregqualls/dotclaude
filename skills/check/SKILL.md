---
name: check
description: Run the project's quality gates — lint, typecheck, tests, build — for the detected stack. Use when user wants to verify code quality, run checks, run a quality gate, or asks "is this ready". Also runs as the gate inside /pr.
model: haiku
---

Run the quality gate for the current project. Detect the stack, run the right tools, present a results table.

## Stack detection

Read `.dotclaude.project.yaml` for `stack:` override. Otherwise inspect the project root in priority order:

1. `composer.json` → Laravel/PHP. Tools: Pint (`./vendor/bin/pint --test`), PHPStan/Larastan (`./vendor/bin/phpstan analyse --memory-limit=512M`) if `phpstan.neon`/`phpstan.neon.dist` exists, PHPUnit/Pest (`./vendor/bin/phpunit` or `./vendor/bin/pest`).
2. `package.json` → Node/JS/TS. Tools: read scripts; prefer `lint`, `typecheck`, `test`, `build`. Fallback: `npx prettier --check .`, `npx eslint .`, `npx tsc --noEmit` if `tsconfig.json`, `npm test --silent`.
3. `pyproject.toml` → Python. Tools: `ruff format --check`, `ruff check`, `mypy .` if `[tool.mypy]` section exists, `pytest -q`.
4. `Cargo.toml` → Rust. Tools: `cargo fmt --check`, `cargo clippy -- -D warnings`, `cargo test`.
5. `go.mod` → Go. Tools: `gofmt -d .`, `go vet ./...`, `go test ./...`.

Mixed: detect all that apply. Run all. A monorepo with both `composer.json` and `package.json` runs both pipelines.

## Project-provided override

If a `scripts/check.sh` exists at the repo root, run it directly and present its output verbatim. The project owns its own gate.

## Presentation

```
## Quality gate

| Check        | Result | Notes                                |
|--------------|--------|--------------------------------------|
| Pint format  | PASS   |                                      |
| PHPStan      | PASS   | level 8, 0 errors                    |
| PHPUnit      | PASS   | 142 tests, 412 assertions            |
| ESLint       | FAIL   | 3 errors in resources/js/views/...   |
| Prettier     | PASS   |                                      |

Result: 1 check failed. Run /fix or fix manually before /pr.
```

## Rules

- Do NOT fix anything. That is /fix's job.
- Do NOT interpret tool output. Show it as-is when relevant; pass/fail summary in the table.
- If a tool is not installed for the detected stack, mark it `SKIP` with a note (e.g., "PHPStan not configured"). Do not fail the gate on missing tools.
- Exit with a clear PASS / FAIL verdict at the end.
- The /pr command runs this skill; refuses to create a PR on FAIL.
