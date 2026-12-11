param(
    [switch]$Preview,
    [switch]$Apply,
    [switch]$Activate,
    [switch]$Rollback,
    [string]$Version
)

$ErrorActionPreference = "Stop"

$configPath = Join-Path $PSScriptRoot "gentle-runtime.local.json"

$config = Get-Content $configPath -Raw |
    ConvertFrom-Json

if ($config.schema_version -ne 1) {
    throw "Unsupported runtime configuration."
}

$modes = @($Preview, $Apply, $Activate, $Rollback) |
    Where-Object { $_ }

if (@($modes).Count -gt 1) {
    throw "Select only one upgrade mode."
}

$distro = $config.linux.distribution
$current = $config.linux.gentle_shell_version

$linuxHome = wsl.exe -d $distro --exec printenv HOME

if ($LASTEXITCODE -ne 0 -or -not $linuxHome) {
    throw "Unable to resolve Linux home."
}

$linuxHome = ([string]$linuxHome).Trim()

$node = $config.linux.node

if ($node.StartsWith("~/")) {
    $node = $linuxHome + $node.Substring(1)
}

$npm = "$node/lib/node_modules/npm/bin/npm-cli.js"

if ($Activate -or $Rollback) {

    $rollbackPath = Join-Path $PSScriptRoot `
        "gentle-runtime.rollback.local.json"

    wsl.exe -d $distro --exec pgrep -f `
        '[/]gentle-shell-server|[/]gentle-shell-gpui|node .*[/]gentle-shell'

    if ($LASTEXITCODE -ne 1) {
        throw "Close Gentle Shell and Desktop first."
    }

    $next = Get-Content $configPath -Raw | ConvertFrom-Json

    if ($Rollback) {

        if (-not (Test-Path $rollbackPath)) {
            throw "Rollback configuration not found."
        }

        $previous = Get-Content $rollbackPath -Raw |
            ConvertFrom-Json

        if ($previous.schema_version -ne 1 -or
            $previous.linux.distribution -ne $distro) {
            throw "Invalid rollback configuration."
        }

        $next.linux.gentle_shell = $previous.linux.gentle_shell
        $next.linux.gentle_shell_version = $previous.linux.gentle_shell_version
        $next.linux.gentle_ai_version = $previous.linux.gentle_ai_version

    } else {

        if ($Version -notmatch '^\d+\.\d+\.\d+$') {
            throw "Specify a valid target version."
        }

        if ([version]$Version -le [version]$current) {
            throw "Target must be newer than current version."
        }

        $next.linux.gentle_shell = "~/apps/gentle-shell-$Version"
        $next.linux.gentle_shell_version = $Version
    }

    $candidate = $next.linux.gentle_shell

    if ($candidate.StartsWith("~/")) {
        $candidate = $linuxHome + $candidate.Substring(1)
    }

    $cli = "$candidate/node_modules/.bin/gentle-shell"

    $output = wsl.exe -d $distro --exec env `
        "PATH=$node/bin:/usr/bin:/bin" `
        GENTLE_SHELL_NO_AUTO_SETUP=1 `
        $cli --version

    if ($LASTEXITCODE -ne 0) {
        throw "Target CLI validation failed."
    }

    $output | Write-Host

    $expected = [regex]::Escape(
        $next.linux.gentle_shell_version
    )

    if (($output -join "`n") -notmatch
        "(?m)^gentle-shell $expected\s*$") {
        throw "Target CLI version mismatch."
    }

    $aiFiles = @(
        wsl.exe -d $distro --exec find `
            "$candidate/node_modules/gentle-pi/.gentle-ai" `
            -type f -name gentle-ai
    )

    if ($LASTEXITCODE -ne 0 -or $aiFiles.Count -ne 1) {
        throw "Unable to identify bundled Gentle AI."
    }

    $aiVersion = wsl.exe -d $distro --exec `
        ($aiFiles[0].Trim()) --version

    if ($LASTEXITCODE -ne 0 -or
        ([string]$aiVersion) -notmatch '^gentle-ai (\d+\.\d+\.\d+)$') {
        throw "Gentle AI validation failed."
    }

    $next.linux.gentle_ai_version = $Matches[1]

    Write-Host $aiVersion
    Write-Host ""
    Write-Host "Current: $current"
    Write-Host "Target:  $($next.linux.gentle_shell_version)"
    Write-Host "Windows fallback will remain unchanged."

    $answer = Read-Host "Authorize runtime switch? [y/N]"

    if ($answer -ne "y") {
        Write-Host "Cancelled."
        return
    }

    $stamp = Get-Date -Format "yyyyMMdd-HHmmssfff"

    if (-not $Rollback) {

        if (Test-Path $rollbackPath) {
            Copy-Item $rollbackPath "$rollbackPath.backup-$stamp"
        }

        Copy-Item $configPath $rollbackPath -Force
    }

    $temp = "$configPath.tmp"
    $encoding = New-Object System.Text.UTF8Encoding($false)

    [IO.File]::WriteAllText(
        $temp,
        ($next | ConvertTo-Json -Depth 10) + "`n",
        $encoding
    )

    $null = Get-Content $temp -Raw | ConvertFrom-Json

    [IO.File]::Replace(
        $temp,
        $configPath,
        "$configPath.backup-$stamp"
    )

    Write-Host "[OK] Runtime configuration switched." `
        -ForegroundColor Green

    Write-Host "Active version: $($next.linux.gentle_shell_version)"
    Write-Host "Windows fallback unchanged."
    return
}

Write-Host "=== GENTLE UPGRADE ===" -ForegroundColor Cyan
if ($Apply) { Write-Host "Mode: Apply (stage only)" } else { Write-Host "Mode: Preview" }
Write-Host "Environment: Ubuntu WSL"
Write-Host "Windows fallback: Protected"
Write-Host ""

if (-not $Version) {

    $release = Invoke-RestMethod `
        -Uri "https://registry.npmjs.org/gentle-pi/latest" `
        -TimeoutSec 20

    $Version = $release.version
}

if ($Version -notmatch '^\d+\.\d+\.\d+$') {
    throw "Unsupported release version."
}

$destination = "$linuxHome/apps/gentle-shell-$Version"

Write-Host "Current version: $current"
Write-Host "Target version:  $Version"
Write-Host "Destination:     $destination"

if ([version]$Version -le [version]$current) {
    Write-Host "No newer release selected."
    return
}

Write-Host "`n=== NODE VERSION ===" -ForegroundColor Cyan

wsl.exe -d $distro --exec "$node/bin/node" --version

if ($LASTEXITCODE -ne 0) {
    throw "Node validation failed."
}

Write-Host "`n=== PACKAGE METADATA ===" -ForegroundColor Cyan

wsl.exe -d $distro --exec "$node/bin/node" $npm `
    view "gentle-pi@$Version" `
    version engines dependencies scripts dist.integrity --json

if ($LASTEXITCODE -ne 0) {
    throw "Package metadata check failed."
}

Write-Host "`n=== DESTINATION CHECK ===" -ForegroundColor Cyan

wsl.exe -d $distro --exec test -e $destination

$destinationCode = $LASTEXITCODE

if ($destinationCode -eq 0) {
    Write-Warning "Destination already exists. Review before upgrading."
}
elseif ($destinationCode -eq 1) {
    Write-Host "[OK] New installation directory available."
}
else {
    throw "Unable to verify destination."
}

Write-Host "`n=== UPGRADE PLAN ===" -ForegroundColor Cyan

Write-Host "1. Close all Gentle Shell sessions."
Write-Host "2. Backup runtime and shared agent configuration."
Write-Host "3. Install the selected release separately."
Write-Host "4. Validate package and bundled dependencies."
Write-Host "5. Preserve existing user preferences."
Write-Host "6. Switch runtime configuration after validation."
Write-Host "7. Preserve previous installation for rollback."

if ($Apply) {

    if ($destinationCode -ne 1) {
        throw "Destination must not exist."
    }

    Write-Host ""
    Write-Host "Install candidate version $Version in Ubuntu." -ForegroundColor Yellow
    Write-Host "The active runtime will remain unchanged."

    $answer = Read-Host "Authorize candidate installation? [y/N]"

    if ($answer -ne "y") {
        Write-Host "Installation cancelled."
        return
    }

    foreach ($name in @(
        "gentle-upgrade-backup.sh",
        "gentle-upgrade-install.sh"
    )) {

        $file = Join-Path $PSScriptRoot $name

        $linuxFile = wsl.exe -d $distro --exec `
            wslpath -a -u ($file.Replace("\", "/"))

        if ($LASTEXITCODE -ne 0 -or -not $linuxFile) {
            throw "Unable to resolve helper: $name"
        }

        $linuxFile = ([string]$linuxFile).Trim()

        wsl.exe -d $distro --exec /bin/bash -n $linuxFile

        if ($LASTEXITCODE -ne 0) {
            throw "Invalid Bash helper: $name"
        }

        if ($name -eq "gentle-upgrade-install.sh") {

            wsl.exe -d $distro --exec `
                /bin/bash $linuxFile $Version

        } else {

            wsl.exe -d $distro --exec `
                /bin/bash $linuxFile
        }

        if ($LASTEXITCODE -ne 0) {
            throw "Upgrade stage failed: $name"
        }
    }

    Write-Host "[OK] Candidate staged successfully." -ForegroundColor Green
    Write-Host "Activation requires separate validation."
    return
}

Write-Host "`n[OK] Upgrade preview completed." -ForegroundColor Green

Write-Host "No software was installed."
Write-Host "No runtime configuration was changed."
