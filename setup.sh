#!/usr/bin/env bash
# dotclaude setup
# Safely turns ~/.claude/ into a git working copy of github.com/gregqualls/dotclaude
# without wiping plugins/, plans/, projects/, settings.local.json, etc.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/gregqualls/dotclaude/main/setup.sh | bash
# Or, after cloning the repo:
#   ./setup.sh

set -euo pipefail

repo='https://github.com/gregqualls/dotclaude.git'
claude="$HOME/.claude"
ts=$(date +%Y%m%d-%H%M%S)
backup="$HOME/.claude-backup-$ts"

echo "dotclaude setup"
echo "  repo:    $repo"
echo "  target:  $claude"
echo "  backup:  $backup"
echo

# Step 1: Verify we're not about to clobber an existing git working copy
if [ -d "$claude/.git" ]; then
    echo "~/.claude/ is already a git repository."
    if remote=$(git -C "$claude" remote get-url origin 2>/dev/null); then
        if echo "$remote" | grep -q 'gregqualls/dotclaude'; then
            echo "Already pointed at dotclaude. To update, run: cd ~/.claude && git pull"
            exit 0
        else
            echo "Points at a different repo: $remote"
            echo "Refusing to take over. Move it aside and re-run."
            exit 1
        fi
    fi
fi

# Step 2: Back up
if [ -d "$claude" ]; then
    echo "Backing up existing ~/.claude/ to $backup"
    cp -a "$claude" "$backup"
else
    mkdir -p "$claude"
fi

# Step 3: Initialize git, add remote, fetch
echo "Initializing git in ~/.claude/"
git -C "$claude" init -b main >/dev/null
git -C "$claude" remote add origin "$repo"
git -C "$claude" fetch origin main

# Step 4: Resolve known conflict
if [ -f "$claude/settings.json" ]; then
    rm "$claude/settings.json"
fi

# Step 5: Checkout main, preserve untracked
echo "Checking out main into ~/.claude/"
git -C "$claude" checkout -t origin/main

# Step 6: Verify
ok=true
for d in plugins plans projects shell-snapshots sessions; do
    if [ ! -d "$claude/$d" ] && [ -d "$backup/$d" ]; then
        count=$(find "$backup/$d" -mindepth 1 -maxdepth 1 | wc -l)
        if [ "$count" -gt 0 ]; then
            echo "  WARN: $d/ had $count items in backup but is missing now"
            ok=false
        fi
    fi
done

echo
if $ok; then
    echo "Setup complete."
    echo "  ~/.claude/ is now a working copy of dotclaude."
    echo "  To update later: cd ~/.claude && git pull"
    echo "  Backup retained at: $backup"
    echo "  Once you're confident everything works, you can delete the backup."
else
    echo "Setup completed with warnings. Review the backup at $backup before deleting it."
fi
