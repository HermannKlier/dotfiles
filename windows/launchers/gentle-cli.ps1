$ErrorActionPreference = "Stop"

$configPath = Join-Path $PSScriptRoot "gentle-runtime.local.json"

$config = Get-Content -LiteralPath $configPath -Raw |
    ConvertFrom-Json

if ($config.schema_version -ne 1) {
    throw "Unsupported runtime configuration."
}

$node = [Environment]::ExpandEnvironmentVariables(
    $config.windows.node
)

$shell = [Environment]::ExpandEnvironmentVariables(
    $config.windows.gentle_shell
)

$engram = [Environment]::ExpandEnvironmentVariables(
    $config.windows.engram
)

foreach ($file in @($node, $shell, $engram)) {
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        throw "Runtime component not found: $file"
    }
}

$env:ENGRAM_URL = $config.settings.engram_url
$env:ENGRAM_BIN = $engram

# Informational and explicit argument-based commands
# retain their original behavior.

if ($args.Count -gt 0) {
    & $node $shell --isolated @args
    exit $LASTEXITCODE
}

$register = Join-Path $PSScriptRoot "gentle-project-register.ps1"
$sync = Join-Path $PSScriptRoot "engram-sync.ps1"

& $register

$root = git rev-parse --show-toplevel 2>$null
$project = $null

if ($LASTEXITCODE -eq 0 -and $root) {

    $root = [IO.Path]::GetFullPath(
        ([string]$root).Trim().Replace("/", "\")
    )

    $apps = Join-Path $HOME "apps"

    $parent = Split-Path $root -Parent

    $item = Get-Item -LiteralPath $root -Force

    if ($parent -eq $apps -and
        -not ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {

        $name = Split-Path $root -Leaf

        $registered = Get-Content `
            (Join-Path $PSScriptRoot "engram-sync.local.json") -Raw |
            ConvertFrom-Json

        if ($name -in $registered.projects) {
            $project = $name
        }
    }
}

if ($project -and $config.settings.sync_on_start) {

    Write-Host "Synchronizing $project..." -ForegroundColor Cyan

    & powershell.exe -NoProfile -File $sync `
        -Mode Fast -Project $project

    if ($LASTEXITCODE -ne 0) {
        throw "Initial synchronization failed."
    }
}

& $node $shell --isolated @args

$sessionCode = $LASTEXITCODE

if ($sessionCode -eq 0 -and
    $project -and $config.settings.sync_on_exit) {

    Write-Host "Synchronizing final memories..." -ForegroundColor Cyan

    & powershell.exe -NoProfile -File $sync `
        -Mode Fast -Project $project

    if ($LASTEXITCODE -ne 0) {
        throw "Final synchronization failed."
    }
}

exit $sessionCode
