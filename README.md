# dotclaude

Greg's portable Claude Code config: commands, skills, hooks, subagents, rules, and a settings baseline.

## What's here

```
commands/   4 pipeline-gate slash commands (kickoff, handoff, pr, merge)
skills/     Reusable workflows Claude auto-triggers or you invoke with /name
hooks/      Token-free automation (format-on-save, tests-on-stop, secret-scan)
agents/     Custom subagents for Task tool delegation
rules/      Always-applied principles, referenced from CLAUDE.md
CLAUDE.md   Global preferences (loaded every session)
settings.json  Baseline settings: enabledPlugins + hook registrations
```

## How sync works

The architecture is plain git. `~/.claude/` on each machine is a git working copy of this repo. Updates are `git pull`. No special tooling required.

Why not gaal's `repositories:` feature? gaal v0.1.2 wipes untracked content on every sync (your `~/.claude/plans/`, `~/.claude/sessions/`, `~/.claude/shell-snapshots/`, even `settings.local.json`). That is destructive even though `.gitignore` correctly tells git to ignore those paths. So we do the sync with git directly. gaal is still useful for other things (skill discovery, MCPs); it just does not own `~/.claude/`.

## First-time setup on a machine

Run the setup script. It safely turns the existing `~/.claude/` into a git working copy of this repo without touching `plugins/`, `plans/`, `projects/`, etc.

**PowerShell (Windows / Mac / Linux pwsh):**

```powershell
iwr https://raw.githubusercontent.com/gregqualls/dotclaude/main/setup.ps1 | iex
```

**Bash (Mac / Linux / Git Bash):**

```bash
curl -fsSL https://raw.githubusercontent.com/gregqualls/dotclaude/main/setup.sh | bash
```

The script:
1. Backs up `~/.claude/` to `~/.claude-backup-<timestamp>/`
2. Initializes git in `~/.claude/`, points it at this repo
3. Fetches and checks out `main` (preserves untracked files like `plugins/`, `plans/`, `projects/`)
4. Removes the conflicting old `settings.json` if it differs (the repo's version takes over)

Then once per machine:

- `gh auth login` (needed for `/handoff`, `/pr`, `/merge`)

## Daily authoring workflow

Edit on the main machine in your normal `/Documents/projects/` flow:

```
cd ~/Documents/projects/dotclaude
# edit files
git add -A
git commit -m "feat: ..."
git push
```

Deploy on the same machine (or any other):

```
cd ~/.claude
git pull
```

That is the whole loop. No gaal involved.

## Per-project overrides

Drop a `.dotclaude.project.yaml` in any project root to give the universal commands project-specific data:

```yaml
upsun_project_id: 2rozcvqjtjdta
milestones:
  phase-0: 1
  phase-a: 2
stack: laravel  # forces stack detection if monorepo is ambiguous
priority_label: priority   # used by /kickoff
```

## Per-machine exclusions (work laptop)

Drop a `~/.dotclaude.local.yaml` to exclude personal-only skills. Hooks and commands respect it; gitignored.

```yaml
exclude_skills:
  - aibrain-*
```

(Wired into hooks and the playbook skill on a future pass; today this file is documentation only.)

## License

MIT.
