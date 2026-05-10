#!/usr/bin/env bash
# Format-on-save hook. PostToolUse on Edit|Write|MultiEdit.
# Reads JSON from stdin, extracts tool_input.file_path, detects stack, formats.
# Silent on success or no-formatter.

set +e

raw=$(cat)
[ -z "$raw" ] && exit 0

# Extract file path from JSON without jq dependency. Prefer jq if available.
if command -v jq >/dev/null 2>&1; then
  file=$(printf '%s' "$raw" | jq -r '.tool_input.file_path // empty')
else
  # Naive fallback
  file=$(printf '%s' "$raw" | grep -oE '"file_path"\s*:\s*"[^"]+"' | head -1 | sed -E 's/.*"file_path"\s*:\s*"([^"]+)".*/\1/')
fi

[ -z "$file" ] && exit 0
[ ! -f "$file" ] && exit 0

# Walk up to find project root
find_root() {
  local d
  d=$(dirname "$1")
  while [ "$d" != "/" ] && [ -n "$d" ]; do
    for m in composer.json package.json pyproject.toml Cargo.toml go.mod .git; do
      if [ -e "$d/$m" ]; then
        printf '%s' "$d"
        return 0
      fi
    done
    d=$(dirname "$d")
  done
  return 1
}

root=$(find_root "$file") || exit 0

# Stack override
stack_override=""
if [ -f "$root/.dotclaude.project.yaml" ]; then
  stack_override=$(grep -E '^\s*stack:' "$root/.dotclaude.project.yaml" 2>/dev/null | sed -E 's/^\s*stack:\s*([^[:space:]]+).*/\1/')
fi

ext="${file##*.}"

# PHP -> Pint
if [ "$ext" = "php" ] && [ -z "$stack_override" -o "$stack_override" = "laravel" -o "$stack_override" = "php" ]; then
  if [ -x "$root/vendor/bin/pint" ]; then
    "$root/vendor/bin/pint" "$file" >/dev/null 2>&1
    exit 0
  fi
fi

# JS/TS/Vue/CSS/HTML/JSON/MD/YAML -> Prettier
case "$ext" in
  js|jsx|ts|tsx|vue|css|scss|html|json|md|yaml|yml)
    if [ -z "$stack_override" -o "$stack_override" = "node" -o "$stack_override" = "js" -o "$stack_override" = "ts" ]; then
      if [ -f "$root/package.json" ]; then
        (cd "$root" && npx --no-install prettier --write "$file" >/dev/null 2>&1)
        exit 0
      fi
    fi
    ;;
esac

# Python -> Ruff
if [ "$ext" = "py" ] || [ "$ext" = "pyi" ]; then
  if [ -z "$stack_override" -o "$stack_override" = "python" ]; then
    command -v ruff >/dev/null 2>&1 && ruff format "$file" >/dev/null 2>&1
    exit 0
  fi
fi

# Go -> gofmt
if [ "$ext" = "go" ]; then
  command -v gofmt >/dev/null 2>&1 && gofmt -w "$file" >/dev/null 2>&1
  exit 0
fi

# Rust -> cargo fmt (whole project)
if [ "$ext" = "rs" ]; then
  (cd "$root" && command -v cargo >/dev/null 2>&1 && cargo fmt >/dev/null 2>&1)
  exit 0
fi

exit 0
