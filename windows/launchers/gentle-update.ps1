$ErrorActionPreference = "Stop"

$config = Get-Content `
    (Join-Path $PSScriptRoot "gentle-runtime.local.json") -Raw |
    ConvertFrom-Json

function Get-LatestRelease {
    param([string]$Repository)

    try {
        $release = Invoke-RestMethod `
            -Uri "https://api.github.com/repos/$Repository/releases/latest" `
            -Headers @{
                "User-Agent" = "Gentle-Runtime-Check"
            } `
            -TimeoutSec 15

        return $release.tag_name
    }
    catch {
        return "Unavailable"
    }
}

function Get-NpmVersion {
    param([string]$Package)

    try {
        $name = [Uri]::EscapeDataString($Package)

        $result = Invoke-RestMethod `
            -Uri "https://registry.npmjs.org/$name/latest" `
            -TimeoutSec 15

        return $result.version
    }
    catch {
        return "Unavailable"
    }
}

Write-Host "=== GENTLE UPDATE CHECK ===" -ForegroundColor Cyan
Write-Host "Read-only mode. No updates will be installed."
Write-Host ""

$shellLatest = Get-NpmVersion "gentle-pi"

$engramLatest = Get-LatestRelease `
    "Gentleman-Programming/engram"

$desktopLatest = Get-LatestRelease `
    "Gentleman-Programming/gentle-shell-gpui"

$aiLatest = Get-LatestRelease `
    "Gentleman-Programming/gentle-ai"

$results = @(
    [PSCustomObject]@{
        Component = "Gentle Shell Windows"
        Configured = $config.windows.gentle_shell_version
        Available = $shellLatest
    }

    [PSCustomObject]@{
        Component = "Gentle Shell Ubuntu"
        Configured = $config.linux.gentle_shell_version
        Available = $shellLatest
    }

    [PSCustomObject]@{
        Component = "Desktop Ubuntu"
        Configured = $config.linux.desktop_version
        Available = $desktopLatest
    }

    [PSCustomObject]@{
        Component = "Gentle AI Ubuntu"
        Configured = $config.linux.gentle_ai_version
        Available = $aiLatest
    }

    [PSCustomObject]@{
        Component = "Engram Windows"
        Configured = $config.windows.engram_version
        Available = $engramLatest
    }

    [PSCustomObject]@{
        Component = "Engram Ubuntu"
        Configured = $config.linux.engram_version
        Available = $engramLatest
    }
)

$results | Format-Table -AutoSize

Write-Host "=== PRIMARY UBUNTU CLI ===" -ForegroundColor Cyan

& (Join-Path $PSScriptRoot "gentle-shell.cmd") --version

if ($LASTEXITCODE -ne 0) {
    Write-Warning "Ubuntu CLI version check failed."
}

Write-Host "`n=== WINDOWS FALLBACK CLI ===" -ForegroundColor Cyan

& (Join-Path $PSScriptRoot "gentle-shell-win.cmd") --version

if ($LASTEXITCODE -ne 0) {
    Write-Warning "Windows fallback version check failed."
}

Write-Host ""
Write-Host "No software or configuration was modified."
Write-Host "Review compatibility before applying updates."
