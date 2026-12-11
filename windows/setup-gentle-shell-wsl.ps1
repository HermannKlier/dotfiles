param(
    [switch]$Apply
)

$ErrorActionPreference = "Stop"

$Distribution = "Ubuntu-24.04"
$WindowsTarget = Join-Path $HOME "apps\gentle-shell-wsl"
$LauncherSource = Join-Path $PSScriptRoot "launchers"
$LinuxSource = Join-Path $PSScriptRoot "wsl"

$WindowsFiles = @(
    "engram-sync.ps1",
    "engram-sync.example.json",
    "gentle-desktop-wsl.cmd"
)

$LinuxFiles = @(
    "gentle-desktop-start",
    "gentle-desktop-stop"
)

function Invoke-WSL {
    param([string[]]$Arguments)

    & wsl.exe -d $Distribution --exec @Arguments

    if ($LASTEXITCODE -ne 0) {
        throw "WSL command failed: $($Arguments -join ' ')"
    }
}

Write-Host "Gentle Shell WSL recovery installer"
Write-Host "Distribution: $Distribution"
Write-Host "Windows destination: $WindowsTarget"

if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
    throw "WSL is not installed."
}

Invoke-WSL @("/bin/true")

$LinuxHome = (
    Invoke-WSL @("/usr/bin/printenv", "HOME")
).Trim()

$LinuxTarget = "$LinuxHome/.local/bin"

foreach ($Name in $WindowsFiles) {
    if (-not (Test-Path (Join-Path $LauncherSource $Name))) {
        throw "Missing Windows source: $Name"
    }

    Write-Host "[OK] Windows source: $Name"
}

foreach ($Name in $LinuxFiles) {
    $Source = Join-Path $LinuxSource $Name

    if (-not (Test-Path $Source)) {
        throw "Missing Linux source: $Name"
    }

    $LinuxPath = (
        Invoke-WSL @(
            "wslpath", "-a", "-u",
            $Source.Replace("\", "/")
        )
    ).Trim()

    Invoke-WSL @("/bin/bash", "-n", $LinuxPath)

    Write-Host "[OK] Bash syntax: $Name"
}

$Tokens = $null
$Errors = $null

$null = [System.Management.Automation.Language.Parser]::ParseFile(
    (Join-Path $LauncherSource "engram-sync.ps1"),
    [ref]$Tokens,
    [ref]$Errors
)

if ($Errors.Count -gt 0) {
    throw "Engram PowerShell syntax validation failed."
}

Write-Host "[OK] Engram PowerShell syntax"

$WindowsEngram = Join-Path $HOME "apps\engram\engram.exe"

if (-not (Test-Path $WindowsEngram)) {
    throw "Windows Engram executable not found."
}

Write-Host "[OK] Windows Engram"

$RequiredLinuxFiles = @(
    "$LinuxHome/.local/bin/engram",
    "$LinuxHome/apps/gentle-shell-5.2.1/node_modules/.bin/gentle-shell",
    "$LinuxHome/apps/node/node-v24.23.0-linux-x64/bin/node",
    "$LinuxHome/apps/gentle-shell-gpui/gentle-shell-gpui-0.1.36/gentle-shell-gpui",
    "$LinuxHome/apps/gentle-shell-gpui/gentle-shell-gpui-0.1.36/gentle-shell-server"
)

foreach ($File in $RequiredLinuxFiles) {
    Invoke-WSL @("/usr/bin/test", "-x", $File)

    Write-Host "[OK] Linux executable: $File"
}

Invoke-WSL @(
    "/bin/bash", "-c",
    "command -v pgrep setsid ss awk grep install cmp >/dev/null"
)

Write-Host "[OK] Linux dependencies"

Write-Host ""
Write-Host "Installation plan:"
Write-Host "  Windows launchers: $WindowsTarget"
Write-Host "  Linux launchers: $LinuxTarget"
Write-Host "  Preserve existing private configuration"
Write-Host "  Backup changed launchers before replacement"
Write-Host "  No software downloads or upgrades"

if (-not $Apply) {
    Write-Host "[PREVIEW] No installation performed." `
        -ForegroundColor Green
    exit 0
}

$Processes = wsl.exe -d $Distribution --exec pgrep -af `
    "gentle-shell-server|gentle-shell-gpui|node .*gentle-shell.*--mode rpc"

$ProcessCode = $LASTEXITCODE

if ($ProcessCode -eq 0) {
    throw "Gentle Shell processes are still running."
}

if ($ProcessCode -ne 1) {
    throw "Unable to verify process state."
}

$Stamp = Get-Date -Format "yyyyMMdd-HHmmssfff"

New-Item -ItemType Directory -Force `
    -Path $WindowsTarget | Out-Null

foreach ($Name in $WindowsFiles) {
    $Source = Join-Path $LauncherSource $Name
    $Destination = Join-Path $WindowsTarget $Name

    if (Test-Path $Destination) {
        if ((Get-FileHash $Source).Hash -eq
            (Get-FileHash $Destination).Hash) {
            Write-Host "[UNCHANGED] $Name"
            continue
        }

        Copy-Item $Destination "$Destination.backup-$Stamp"
    }

    Copy-Item $Source $Destination -Force

    Write-Host "[INSTALLED] $Name"
}

Invoke-WSL @("/usr/bin/mkdir", "-p", $LinuxTarget)

foreach ($Name in $LinuxFiles) {
    $Source = Join-Path $LinuxSource $Name

    $LinuxPath = (
        Invoke-WSL @(
            "wslpath", "-a", "-u",
            $Source.Replace("\", "/")
        )
    ).Trim()

    $Destination = "$LinuxTarget/$Name"

    wsl.exe -d $Distribution --exec test -e $Destination

    if ($LASTEXITCODE -eq 0) {
        Invoke-WSL @(
            "/bin/cp", "-p",
            $Destination,
            "$Destination.backup-$Stamp"
        )
    }
    elseif ($LASTEXITCODE -ne 1) {
        throw "Unable to verify existing Linux launcher."
    }

    Invoke-WSL @(
        "/usr/bin/install", "-m", "700",
        $LinuxPath, $Destination
    )

    Invoke-WSL @("/bin/bash", "-n", $Destination)
    Invoke-WSL @("/usr/bin/cmp", $LinuxPath, $Destination)

    Write-Host "[INSTALLED] $Name"
}

Write-Host ""
Write-Host "Recovery launchers installed successfully."
Write-Host "Configure engram-sync.local.json before launching."
