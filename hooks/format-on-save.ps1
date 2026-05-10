#!/usr/bin/env pwsh
# Format-on-save hook. Called as PostToolUse on Edit|Write|MultiEdit.
# Reads the edited file path from Claude Code hook input, detects the project stack,
# runs the right formatter. Silent on success, silent if no formatter found.
#
# Hook input arrives as JSON on stdin. We extract tool_input.file_path.

$ErrorActionPreference = 'SilentlyContinue'

# Read the JSON payload from stdin
$raw = [Console]::In.ReadToEnd()
if (-not $raw) { exit 0 }

try {
    $payload = $raw | ConvertFrom-Json
} catch {
    exit 0
}

$file = $payload.tool_input.file_path
if (-not $file) { exit 0 }
if (-not (Test-Path $file)) { exit 0 }

# Walk up from the file's dir to find a project root marker
function Find-ProjectRoot {
    param([string]$startPath)
    $dir = (Get-Item $startPath).PSIsContainer ? $startPath : (Split-Path -Parent $startPath)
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

$root = Find-ProjectRoot -startPath $file
if (-not $root) { exit 0 }

# Read .dotclaude.project.yaml stack override if present
$stackOverride = $null
$projConfig = Join-Path $root '.dotclaude.project.yaml'
if (Test-Path $projConfig) {
    $line = (Select-String -Path $projConfig -Pattern '^\s*stack:\s*(\S+)' -List).Matches[0].Groups[1].Value
    if ($line) { $stackOverride = $line.Trim() }
}

$ext = [System.IO.Path]::GetExtension($file).ToLowerInvariant()

# Stack detection: project file -> formatter
function Try-Pint {
    param([string]$root, [string]$file)
    $pint = Join-Path $root 'vendor/bin/pint'
    if (Test-Path $pint) {
        & $pint $file 2>$null | Out-Null
        return $true
    }
    return $false
}

function Try-Prettier {
    param([string]$root, [string]$file)
    if (Test-Path (Join-Path $root 'package.json')) {
        Push-Location $root
        try { npx --no-install prettier --write $file 2>$null | Out-Null } catch {}
        Pop-Location
        return $true
    }
    return $false
}

function Try-Ruff {
    param([string]$file)
    & ruff format $file 2>$null | Out-Null
    return $LASTEXITCODE -eq 0
}

function Try-Gofmt {
    param([string]$file)
    & gofmt -w $file 2>$null | Out-Null
    return $LASTEXITCODE -eq 0
}

function Try-CargoFmt {
    param([string]$root)
    Push-Location $root
    try { & cargo fmt 2>$null | Out-Null } catch {}
    Pop-Location
    return $true
}

# PHP files -> Pint (Laravel)
if ($ext -eq '.php' -and ($stackOverride -in @($null, 'laravel', 'php'))) {
    if (Try-Pint -root $root -file $file) { exit 0 }
}

# JS/TS/Vue/JSX/TSX/CSS/HTML/JSON/MD -> Prettier (Node)
if ($ext -in @('.js', '.jsx', '.ts', '.tsx', '.vue', '.css', '.scss', '.html', '.json', '.md', '.yaml', '.yml') -and ($stackOverride -in @($null, 'node', 'js', 'ts'))) {
    if (Try-Prettier -root $root -file $file) { exit 0 }
}

# Python -> Ruff
if ($ext -in @('.py', '.pyi') -and ($stackOverride -in @($null, 'python'))) {
    if (Try-Ruff -file $file) { exit 0 }
}

# Go -> gofmt
if ($ext -eq '.go' -and ($stackOverride -in @($null, 'go'))) {
    Try-Gofmt -file $file | Out-Null
    exit 0
}

# Rust -> cargo fmt (formats whole project, not single file)
if ($ext -eq '.rs' -and ($stackOverride -in @($null, 'rust'))) {
    Try-CargoFmt -root $root | Out-Null
    exit 0
}

exit 0
