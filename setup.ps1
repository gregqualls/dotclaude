#!/usr/bin/env pwsh
# dotclaude setup
# Safely turns ~/.claude/ into a git working copy of github.com/gregqualls/dotclaude
# without wiping plugins/, plans/, projects/, settings.local.json, etc.
#
# Usage:
#   iwr https://raw.githubusercontent.com/gregqualls/dotclaude/main/setup.ps1 | iex
# Or, after cloning the repo:
#   ./setup.ps1

$ErrorActionPreference = 'Stop'

$repo = 'https://github.com/gregqualls/dotclaude.git'
$claude = Join-Path $HOME '.claude'
$ts = Get-Date -Format 'yyyyMMdd-HHmmss'
$backup = Join-Path $HOME ".claude-backup-$ts"

Write-Host "dotclaude setup" -ForegroundColor Cyan
Write-Host "  repo:    $repo"
Write-Host "  target:  $claude"
Write-Host "  backup:  $backup"
Write-Host ""

# Step 1: Verify we're not about to clobber an existing git working copy
if (Test-Path (Join-Path $claude '.git')) {
    Write-Host "~/.claude/ is already a git repository." -ForegroundColor Yellow
    $remote = (& git -C $claude remote get-url origin 2>$null)
    if ($remote -match 'gregqualls/dotclaude') {
        Write-Host "Already pointed at dotclaude. To update, run: cd ~/.claude && git pull" -ForegroundColor Green
        exit 0
    } else {
        Write-Host "Points at a different repo: $remote" -ForegroundColor Red
        Write-Host "Refusing to take over. Move it aside and re-run."
        exit 1
    }
}

# Step 2: Back up everything currently in ~/.claude/
if (Test-Path $claude) {
    Write-Host "Backing up existing ~/.claude/ to $backup"
    Copy-Item -Path $claude -Destination $backup -Recurse -Force
} else {
    New-Item -ItemType Directory -Path $claude | Out-Null
}

# Step 3: Initialize git, add remote, fetch
Write-Host "Initializing git in ~/.claude/"
& git -C $claude init -b main | Out-Null
& git -C $claude remote add origin $repo
& git -C $claude fetch origin main

# Step 4: Resolve the only known conflict (settings.json)
# The repo's settings.json is a superset of what Claude Code writes by default,
# so it's safe to let the checkout overwrite. Save the old one in the backup.
if (Test-Path (Join-Path $claude 'settings.json')) {
    Remove-Item (Join-Path $claude 'settings.json') -Force
}

# Step 5: Checkout main without touching untracked files
Write-Host "Checking out main into ~/.claude/"
& git -C $claude checkout -t origin/main

# Step 6: Verify critical untracked content survived
$ok = $true
foreach ($d in @('plugins','plans','projects','shell-snapshots','sessions')) {
    $p = Join-Path $claude $d
    if (-not (Test-Path $p)) {
        # Empty/missing dirs are fine; only flag dirs that exist in backup but not now
        $bp = Join-Path $backup $d
        if (Test-Path $bp) {
            $count = (Get-ChildItem $bp -ErrorAction SilentlyContinue | Measure-Object).Count
            if ($count -gt 0) {
                Write-Host "  WARN: $d/ had $count items in backup but is missing now" -ForegroundColor Yellow
                $ok = $false
            }
        }
    }
}

if ($ok) {
    Write-Host ""
    Write-Host "Setup complete." -ForegroundColor Green
    Write-Host "  ~/.claude/ is now a working copy of dotclaude."
    Write-Host "  To update later: cd ~/.claude && git pull"
    Write-Host "  Backup retained at: $backup"
    Write-Host "  Once you're confident everything works, you can delete the backup."
} else {
    Write-Host ""
    Write-Host "Setup completed with warnings. Review the backup at $backup before deleting it." -ForegroundColor Yellow
}
