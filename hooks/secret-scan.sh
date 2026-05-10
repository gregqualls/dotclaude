#!/usr/bin/env bash
# Secret-scan hook. PreToolUse on Write|Edit|MultiEdit.
# Blocks the write if a likely secret is detected.

set +e

raw=$(cat)
[ -z "$raw" ] && exit 0

if command -v jq >/dev/null 2>&1; then
  content=$(printf '%s' "$raw" | jq -r '
    (.tool_input.content // "")
    + "\n"
    + (.tool_input.new_string // "")
    + "\n"
    + ([.tool_input.edits[]?.new_string] | join("\n"))
  ' 2>/dev/null)
  file=$(printf '%s' "$raw" | jq -r '.tool_input.file_path // empty')
else
  content="$raw"
  file=""
fi

[ -z "$content" ] && exit 0

# Skip well-known credential containers
case "$file" in
  *.env|*.env.*|*credentials.json|*.gitignore) exit 0 ;;
esac

# Patterns
declare -a patterns=(
  'AKIA[0-9A-Z]{16}|AWS access key'
  'aws_secret(_access)?_key[[:space:]]*[:=][[:space:]]*"?[A-Za-z0-9/+=]{40}|AWS secret'
  'ghp_[A-Za-z0-9]{36}|GitHub PAT'
  'github_pat_[A-Za-z0-9_]{82}|GitHub fine-grained PAT'
  'glpat-[A-Za-z0-9_-]{20}|GitLab PAT'
  'xox[baprs]-[A-Za-z0-9-]{10,}|Slack token'
  'sk_live_[A-Za-z0-9]{24,}|Stripe live key'
  'rk_live_[A-Za-z0-9]{24,}|Stripe restricted key'
  'sk-[A-Za-z0-9]{48}|OpenAI key'
  'sk-ant-[A-Za-z0-9_-]{32,}|Anthropic key'
  '-----BEGIN (RSA |EC |DSA |OPENSSH |)PRIVATE KEY-----|Private key'
)

for p in "${patterns[@]}"; do
  re="${p%%|*}"
  name="${p##*|}"
  if printf '%s' "$content" | grep -qE "$re"; then
    reason="Refused: detected likely $name in proposed write to $file. Move to .env or a secret manager and reference by name."
    printf '{"decision":"block","reason":%s}\n' "$(printf '%s' "$reason" | jq -Rs .)"
    exit 2
  fi
done

exit 0
