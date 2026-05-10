#!/usr/bin/env bash
# Tests-on-stop hook. Stop event. Best-effort, non-blocking.

set +e

raw=$(cat)
cwd=""
if [ -n "$raw" ] && command -v jq >/dev/null 2>&1; then
  cwd=$(printf '%s' "$raw" | jq -r '.cwd // empty')
fi
[ -z "$cwd" ] && cwd=$(pwd)
[ ! -d "$cwd" ] && exit 0

find_root() {
  local d="$1"
  while [ "$d" != "/" ] && [ -n "$d" ]; do
    for m in composer.json package.json pyproject.toml Cargo.toml go.mod .git; do
      [ -e "$d/$m" ] && { printf '%s' "$d"; return 0; }
    done
    d=$(dirname "$d")
  done
  return 1
}

root=$(find_root "$cwd") || exit 0

if [ -f "$root/.dotclaude.project.yaml" ]; then
  if grep -qE '^\s*tests_on_stop:\s*false' "$root/.dotclaude.project.yaml"; then
    exit 0
  fi
fi

cd "$root" || exit 0

# Laravel
if [ -x "$root/vendor/bin/phpunit" ]; then
  out=$(./vendor/bin/phpunit --no-coverage 2>&1)
  line=$(printf '%s' "$out" | grep -E 'Tests:' | tail -1)
  [ -n "$line" ] && echo "[tests-on-stop] $line"
  exit 0
fi
if [ -x "$root/vendor/bin/pest" ]; then
  out=$(./vendor/bin/pest --no-coverage 2>&1)
  line=$(printf '%s' "$out" | grep -E 'Tests:' | tail -1)
  [ -n "$line" ] && echo "[tests-on-stop] $line"
  exit 0
fi

# Node
if [ -f "$root/package.json" ]; then
  if grep -q '"test"' "$root/package.json"; then
    npm test --silent >/dev/null 2>&1
    echo "[tests-on-stop] node test exit=$?"
  fi
  exit 0
fi

# Python
if [ -f "$root/pyproject.toml" ] && command -v pytest >/dev/null 2>&1; then
  out=$(pytest -q 2>&1)
  line=$(printf '%s' "$out" | tail -3 | tr '\n' ' ')
  echo "[tests-on-stop] $line"
  exit 0
fi

# Go
if [ -f "$root/go.mod" ]; then
  out=$(go test ./... 2>&1)
  count=$(printf '%s' "$out" | grep -cE '^(ok|FAIL)')
  echo "[tests-on-stop] go: $count packages tested, exit=$?"
  exit 0
fi

# Rust
if [ -f "$root/Cargo.toml" ]; then
  cargo test --quiet >/dev/null 2>&1
  echo "[tests-on-stop] cargo test exit=$?"
  exit 0
fi

exit 0
