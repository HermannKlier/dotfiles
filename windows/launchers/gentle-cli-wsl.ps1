$ErrorActionPreference = "Stop"

$configPath = Join-Path $PSScriptRoot "gentle-runtime.local.json"

$config = Get-Content -LiteralPath $configPath -Raw |
    ConvertFrom-Json

if ($config.schema_version -ne 1) {
    throw "Unsupported runtime configuration."
}

$distro = $config.linux.distribution

$helper = Join-Path $PSScriptRoot "gentle-cli-linux.sh"

$linuxHelper = wsl.exe -d $distro --exec wslpath -a -u `
    ($helper.Replace("\", "/"))

if ($LASTEXITCODE -ne 0 -or -not $linuxHelper) {
    throw "Unable to resolve Linux helper."
}

$linuxHelper = ([string]$linuxHelper).Trim()

$linuxProject = wsl.exe -d $distro --exec wslpath -a -u `
    ((Get-Location).Path.Replace("\", "/"))

if ($LASTEXITCODE -ne 0 -or -not $linuxProject) {
    throw "Unable to resolve project path."
}

$linuxProject = ([string]$linuxProject).Trim()

# Informational and explicit argument-based commands
# retain their original behavior.

if ($args.Count -gt 0) {
    wsl.exe -d $distro --cd $linuxProject --exec /bin/bash $linuxHelper @args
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

wsl.exe -d $distro --cd $linuxProject --exec /bin/bash $linuxHelper @args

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
