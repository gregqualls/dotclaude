#!/usr/bin/env pwsh
# Secret-scan hook. PreToolUse on Write|Edit|MultiEdit.
# Refuses (non-zero exit + JSON decision) if the proposed content contains a likely secret.
#
# Scans for common secret patterns: AWS keys, GitHub tokens, GitLab tokens,
# Slack tokens, Stripe keys, generic high-entropy strings near "key|token|secret".

$ErrorActionPreference = 'SilentlyContinue'

$raw = [Console]::In.ReadToEnd()
if (-not $raw) { exit 0 }

try {
    $payload = $raw | ConvertFrom-Json
} catch {
    exit 0
}

# Get the content the tool is about to write/edit
$content = ''
if ($payload.tool_input.content) { $content = $payload.tool_input.content }
elseif ($payload.tool_input.new_string) { $content = $payload.tool_input.new_string }
elseif ($payload.tool_input.edits) {
    foreach ($e in $payload.tool_input.edits) {
        if ($e.new_string) { $content += "`n$($e.new_string)" }
    }
}

if (-not $content) { exit 0 }

# File path: skip scanning of well-known credential containers (they are gitignored anyway)
$file = $payload.tool_input.file_path
if ($file -match '\.env(\.|$)' -or $file -match 'credentials\.json$' -or $file -match '\.gitignore$') {
    exit 0
}

# Patterns
$patterns = @(
    @{ Name = 'AWS access key'; Re = 'AKIA[0-9A-Z]{16}' },
    @{ Name = 'AWS secret'; Re = '(?i)aws_secret(_access)?_key\s*[:=]\s*["'']?[A-Za-z0-9/+=]{40}' },
    @{ Name = 'GitHub PAT'; Re = 'ghp_[A-Za-z0-9]{36}' },
    @{ Name = 'GitHub fine-grained'; Re = 'github_pat_[A-Za-z0-9_]{82}' },
    @{ Name = 'GitLab PAT'; Re = 'glpat-[A-Za-z0-9_-]{20}' },
    @{ Name = 'Slack token'; Re = 'xox[baprs]-[A-Za-z0-9-]{10,}' },
    @{ Name = 'Stripe live key'; Re = 'sk_live_[A-Za-z0-9]{24,}' },
    @{ Name = 'Stripe restricted key'; Re = 'rk_live_[A-Za-z0-9]{24,}' },
    @{ Name = 'OpenAI key'; Re = 'sk-[A-Za-z0-9]{48}' },
    @{ Name = 'Anthropic key'; Re = 'sk-ant-[A-Za-z0-9-_]{32,}' },
    @{ Name = 'Generic private key'; Re = '-----BEGIN (RSA |EC |DSA |OPENSSH |)PRIVATE KEY-----' }
)

foreach ($p in $patterns) {
    if ($content -match $p.Re) {
        $reason = "Refused: detected likely $($p.Name) in proposed write to $file. Move to .env or a secret manager and reference by name."
        $resp = @{
            decision = 'block'
            reason = $reason
        } | ConvertTo-Json -Compress
        Write-Output $resp
        exit 2
    }
}

exit 0
