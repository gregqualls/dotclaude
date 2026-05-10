# Commit and PR style

## Conventional commits

Every commit message starts with a type and a colon:

```
feat: short imperative summary
```

Types:
- `feat` new user-facing capability
- `fix` bug fix
- `chore` maintenance (config, deps, tooling)
- `refactor` behavior unchanged, structure improved
- `docs` documentation only
- `test` test changes only
- `perf` performance improvement
- `ci` CI/build changes

The first line stays under 72 characters and uses imperative voice ("add X" not "added X").

A blank line, then a body if needed: explain *why*, not *what*. The diff already says what.

## PR titles

Same shape as the squash-merge commit: `feat: short imperative summary`. Reference the issue in the body, not the title.

```
feat: shopping list module
```

Not:

```
Issue 65 - Shopping list feature (mostly done, needs review)
```

## Squash, not merge

Default to squash merges. One PR becomes one commit on main. Keeps history readable, makes reverts trivial, makes blame meaningful.

## Body

Use the project's PR template if it has one. Otherwise:

```
## Summary
Three to five bullets on what changed and why.

## Test plan
- [ ] Step 1
- [ ] Step 2
```

Do not pad. The PR is read by humans (and by future you). Get to the point.

## What does not belong

- Emoji in commit messages or PR titles.
- Em dashes anywhere in prose.
- "Co-authored-by" lines unless a real human pair-programmed.
- "Fixes #X" on its own; pair with `Closes #X` so the issue auto-closes on merge.
- Diffs in the PR body. Reviewers look at the diff in the diff tab.

## When the change is for a coding agent

If Claude wrote the change, mark it. The coding agent line goes at the bottom of the body, not in the title:

```
Co-Authored-By: Claude Sonnet 4.6 <noreply@anthropic.com>
```

## Tagging

Version bumps go on a separate commit ("chore: bump version to v1.9.0"), tagged after the merge by `/merge`, never amended into a feature commit.
