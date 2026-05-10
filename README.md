# dotclaude

Greg's portable Claude Code config: commands, skills, hooks, subagents, rules, and a settings baseline. Synced across machines via [gaal](https://getgaal.com).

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

## Setup on a fresh machine

1. Install gaal: https://getgaal.com
2. Add to `gaal.yaml` (Windows: `%AppData%\gaal\config.yaml`, Unix: `~/.config/gaal/config.yaml`):

   ```yaml
   schema: 1
   repositories:
     ~/.claude:
       url: https://github.com/gregqualls/dotclaude.git
       version: main
   skills:
     - source: gregqualls/dotclaude
       agents: ["claude-code"]
       global: true
   ```

3. `gaal sync --dry-run` and verify it will not wipe `~/.claude/plugins/`, `~/.claude/plans/`, or `~/.claude/projects/`. If it would, see "Fallback" below.
4. `gaal sync`
5. Authenticate gh CLI: `gh auth login` (needed for `/handoff`, `/pr`, `/merge`)
6. Open Claude Code in any repo. The 4 commands and all skills are now available.

## Fallback (if Phase 2 dry-run shows wipe)

Change the gaal repository destination to `~/Documents/projects/dotclaude` instead of `~/.claude`, then deploy with this PowerShell one-liner after every sync:

```powershell
Copy-Item ~/Documents/projects/dotclaude/* ~/.claude/ -Recurse -Force `
  -Exclude .git,plans,projects,shell-snapshots,sessions,backups,ide,telemetry,session-env,*.local.json,.credentials.json,mcp-needs-auth-cache.json,handoff.md
```

Bash equivalent:

```bash
rsync -a --exclude='.git' --exclude='plans' --exclude='projects' \
  --exclude='shell-snapshots' --exclude='sessions' --exclude='backups' \
  --exclude='ide' --exclude='telemetry' --exclude='session-env' \
  --exclude='*.local.json' --exclude='.credentials.json' \
  --exclude='mcp-needs-auth-cache.json' --exclude='handoff.md' \
  ~/Documents/projects/dotclaude/ ~/.claude/
```

## Authoring workflow

The main machine keeps a working copy at `~/Documents/projects/dotclaude`. Edit there, commit, push. Then `gaal sync` (on the same machine or any other) pulls into `~/.claude/`.

```
cd ~/Documents/projects/dotclaude
# edit files
git add -A
git commit -m "feat: ..."
git push
gaal sync
```

Other machines: just `gaal sync` after the push.

## Per-project overrides

Drop a `.dotclaude.project.yaml` in any project root to give the universal commands project-specific data:

```yaml
upsun_project_id: 2rozcvqjtjdta
milestones:
  phase-0: 1
  phase-a: 2
stack: laravel  # forces stack detection if monorepo is ambiguous
```

## Per-machine exclusions (work laptop)

Drop a `~/.dotclaude.local.yaml` (gitignored) to exclude personal-only skills:

```yaml
exclude_skills:
  - aibrain-*
```

In gaal config, mirror with `skills.select:` to filter at sync time.

## License

MIT.
