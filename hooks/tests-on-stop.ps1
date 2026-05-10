#!/usr/bin/env pwsh
# Tests-on-stop hook. Stop event.
# Runs the project's test suite, reports pass/fail/skipped counts as a notification.
# Non-blocking: never fails the session, just informational.
# Skips automatically if .dotclaude.project.yaml has tests_on_stop: false.
#
# Reads cwd from hook payload to anchor against the right project.

$ErrorActionPreference = 'SilentlyContinue'

$raw = [Console]::In.ReadToEnd()
$cwd = $null
if ($raw) {
    try {
        $payload = $raw | ConvertFrom-Json
        $cwd = $payload.cwd
    } catch {}
}
if (-not $cwd) { $cwd = Get-Location }
if (-not (Test-Path $cwd)) { exit 0 }

# Walk up to project root
function Find-ProjectRoot {
    param([string]$startPath)
    $dir = $startPath
    while ($dir -and (Test-Path $dir)) {
        foreach ($marker in @('composer.json', 'package.json', 'pyproject.toml', 'Cargo.toml', 'go.mod', '.git')) {
            if (Test-Path (Join-Path $dir $marker)) { return $dir }
        }
        $parent = Split-Path -Parent $dir
        if ($parent -eq $dir) { break }
        $dir = $parent
    }
    return $null
}

$root = Find-ProjectRoot -startPath $cwd
if (-not $root) { exit 0 }

# Honor opt-out
$projConfig = Join-Path $root '.dotclaude.project.yaml'
if (Test-Path $projConfig) {
    $optOut = Select-String -Path $projConfig -Pattern '^\s*tests_on_stop:\s*false' -Quiet
    if ($optOut) { exit 0 }
}

Push-Location $root
try {
    # Laravel
    if (Test-Path (Join-Path $root 'vendor/bin/phpunit')) {
        $output = & ./vendor/bin/phpunit --no-coverage 2>&1 | Out-String
        $line = ($output -split "`n" | Where-Object { $_ -match 'Tests:' } | Select-Object -Last 1)
        if ($line) { Write-Host "[tests-on-stop] $line" }
        return
    }
    if (Test-Path (Join-Path $root 'vendor/bin/pest')) {
        $output = & ./vendor/bin/pest --no-coverage 2>&1 | Out-String
        $line = ($output -split "`n" | Where-Object { $_ -match 'Tests:' } | Select-Object -Last 1)
        if ($line) { Write-Host "[tests-on-stop] $line" }
        return
    }

    # Node
    if (Test-Path (Join-Path $root 'package.json')) {
        $pkg = Get-Content (Join-Path $root 'package.json') -Raw | ConvertFrom-Json
        if ($pkg.scripts.test) {
            $output = npm test --silent 2>&1 | Out-String
            Write-Host "[tests-on-stop] node test exit=$LASTEXITCODE"
        }
        return
    }

    # Python
    if (Test-Path (Join-Path $root 'pyproject.toml')) {
        if (Get-Command pytest -ErrorAction SilentlyContinue) {
            $output = pytest -q 2>&1 | Out-String
            $line = ($output -split "`n" | Select-Object -Last 3) -join ' '
            Write-Host "[tests-on-stop] $line"
        }
        return
    }

    # Go
    if (Test-Path (Join-Path $root 'go.mod')) {
        $output = go test ./... 2>&1 | Out-String
        $count = ($output -split "`n" | Where-Object { $_ -match '^(ok|FAIL)' }).Count
        Write-Host "[tests-on-stop] go: $count packages tested, exit=$LASTEXITCODE"
        return
    }

    # Rust
    if (Test-Path (Join-Path $root 'Cargo.toml')) {
        $output = cargo test --quiet 2>&1 | Out-String
        Write-Host "[tests-on-stop] cargo test exit=$LASTEXITCODE"
        return
    }
} finally {
    Pop-Location
}

exit 0
