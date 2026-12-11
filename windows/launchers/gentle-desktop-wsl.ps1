$ErrorActionPreference = "Stop"

$config = Get-Content `
    (Join-Path $PSScriptRoot "gentle-runtime.local.json") -Raw |
    ConvertFrom-Json

if ($config.schema_version -ne 1) {
    throw "Unsupported runtime configuration."
}

$distro = $config.linux.distribution

$linuxHome = wsl.exe -d $distro --exec printenv HOME

if ($LASTEXITCODE -ne 0 -or -not $linuxHome) {
    throw "Unable to resolve Linux home."
}

$linuxHome = ([string]$linuxHome).Trim()

$register = Join-Path $PSScriptRoot "gentle-project-register.ps1"
$sync = Join-Path $PSScriptRoot "engram-sync.ps1"

if ($config.settings.auto_register_projects) {
    & $register
}

if ($config.settings.sync_on_start) {

    Write-Host "Synchronizing Engram memories..." -ForegroundColor Cyan

    & powershell.exe -NoProfile -File $sync `
        -Mode Fast -Project All

    if ($LASTEXITCODE -ne 0) {
        throw "Initial synchronization failed."
    }
}

Write-Host "Starting Gentle Shell Desktop WSL..." -ForegroundColor Cyan

wsl.exe -d $distro --cd $linuxHome --exec `
    /bin/bash "$linuxHome/.local/bin/gentle-desktop-start"

if ($LASTEXITCODE -ne 0) {
    throw "Desktop startup or execution failed."
}

Write-Host "Checking Desktop shutdown..." -ForegroundColor Cyan

wsl.exe -d $distro --exec `
    /bin/bash "$linuxHome/.local/bin/gentle-desktop-stop"

if ($LASTEXITCODE -ne 0) {
    throw "Shutdown not verified. Final synchronization cancelled."
}

if ($config.settings.sync_on_exit) {

    Write-Host "Synchronizing final Engram memories..." -ForegroundColor Cyan

    & powershell.exe -NoProfile -File $sync `
        -Mode Fast -Project All

    if ($LASTEXITCODE -ne 0) {
        throw "Final synchronization failed."
    }

    Write-Host "Engram memories synchronized." -ForegroundColor Green
}

Write-Host "Gentle Shell Desktop closed successfully." -ForegroundColor Green
