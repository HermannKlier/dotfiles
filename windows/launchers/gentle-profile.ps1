function gentle-desktop {
    & "$HOME\apps\bin\gentle-desktop-wsl.cmd"
}

function gentle-runtime-config {
    Get-Content "$HOME\apps\bin\gentle-runtime.local.json" -Raw |
        ConvertFrom-Json
}

function gentle-status {

    $config = gentle-runtime-config
    $distro = $config.linux.distribution

    $linuxHome = (
        wsl.exe -d $distro -- printenv HOME
    )

    if ($LASTEXITCODE -ne 0 -or -not $linuxHome) {
        throw "Unable to resolve Linux home."
    }

    $linuxHome = ([string]$linuxHome).Trim()
    $desktop = $config.linux.desktop

    if ($desktop.StartsWith("~/")) {
        $desktop = $linuxHome + $desktop.Substring(1)
    }

    Write-Host "=== GENTLE DESKTOP ===" -ForegroundColor Cyan

    wsl.exe -d $distro -- "$desktop/gentle-shell-server" status

    Write-Host "`n=== ACTIVE VERSIONS ===" -ForegroundColor Cyan

    Write-Host "Gentle Shell Windows: $($config.windows.gentle_shell_version)"
    Write-Host "Gentle Shell Ubuntu:  $($config.linux.gentle_shell_version)"
    Write-Host "Desktop:             $($config.linux.desktop_version)"
    Write-Host "Gentle AI Ubuntu:    $($config.linux.gentle_ai_version)"
    Write-Host "Engram Windows:      $($config.windows.engram_version)"
    Write-Host "Engram Ubuntu:       $($config.linux.engram_version)"

    Write-Host "`n=== REGISTERED PROJECTS ===" -ForegroundColor Cyan

    (Get-Content "$HOME\apps\bin\engram-sync.local.json" -Raw |
        ConvertFrom-Json).projects
}

function gentle-stop {

    $config = gentle-runtime-config
    $distro = $config.linux.distribution

    $linuxHome = (
        wsl.exe -d $distro -- printenv HOME
    )

    if ($LASTEXITCODE -ne 0 -or -not $linuxHome) {
        throw "Unable to resolve Linux home."
    }

    $linuxHome = ([string]$linuxHome).Trim()

    wsl.exe -d $distro -- /bin/bash "$linuxHome/.local/bin/gentle-desktop-stop"

    if ($LASTEXITCODE -ne 0) {
        Write-Host "Shutdown cancelled. Synchronization not executed." -ForegroundColor Red
        return
    }

    Write-Host "Synchronizing Engram memories..." -ForegroundColor Cyan

    & powershell.exe -NoProfile -File "$HOME\apps\bin\engram-sync.ps1" -Mode Sync -Project All

    if ($LASTEXITCODE -ne 0) {
        Write-Host "Synchronization failed. Check logs." -ForegroundColor Red
        return
    }

    Write-Host "Gentle Shell shutdown and synchronization completed." -ForegroundColor Green
}


function gentle-update {
    & "$HOME\apps\bin\gentle-update.ps1"
}
