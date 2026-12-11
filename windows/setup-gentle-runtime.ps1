param(
    [string]$Target = (Join-Path $HOME "apps\bin")
)

$ErrorActionPreference = "Stop"

$source = Join-Path $PSScriptRoot "launchers"
$linuxSource = Join-Path $PSScriptRoot "wsl"

$configPath = Join-Path $Target "gentle-runtime.local.json"

if (-not (Test-Path $configPath)) {
    throw "Create the private runtime configuration from the example first."
}

$config = Get-Content $configPath -Raw | ConvertFrom-Json

if ($config.schema_version -ne 1) {
    throw "Unsupported runtime schema."
}

$distro = $config.linux.distribution

Write-Host "=== GENTLE RUNTIME RECOVERY ===" -ForegroundColor Cyan
Write-Host "PREVIEW ONLY"
Write-Host "Windows destination: $Target"
Write-Host "Distribution: $distro"

$windowsFiles = @(
    "engram-sync.ps1",
    "gentle-cli.ps1",
    "gentle-cli-wsl.ps1",
    "gentle-cli-linux.sh",
    "gentle-desktop-wsl.ps1",
    "gentle-desktop-wsl.cmd",
    "gentle-profile.ps1",
    "gentle-project-register.ps1",
    "gentle-runtime.example.json",
    "engram-sync.example.json",
    "gentle-shell.cmd",
    "gentle-shell-win.cmd",
    "gentle-update.ps1",
    "gentle-upgrade.ps1",
    "gentle-upgrade.cmd",
    "gentle-upgrade-backup.sh",
    "gentle-upgrade-install.sh"
)

$linuxFiles = @(
    "gentle-runtime",
    "gentle-desktop-start",
    "gentle-desktop-stop"
)

foreach ($name in $windowsFiles) {

    $file = Join-Path $source $name

    if (-not (Test-Path $file -PathType Leaf)) {
        throw "Missing source: $name"
    }

    if ($name.EndsWith(".ps1")) {

        $tokens = $null
        $errors = $null

        $null = [System.Management.Automation.Language.Parser]::ParseFile(
            $file,
            [ref]$tokens,
            [ref]$errors
        )

        if ($errors.Count -gt 0) {
            throw "Invalid PowerShell source: $name"
        }
    }

    Write-Host "[OK] Windows source: $name"
}

$linuxHome = wsl.exe -d $distro --exec printenv HOME

if ($LASTEXITCODE -ne 0 -or -not $linuxHome) {
    throw "Unable to resolve Linux home."
}

$linuxHome = ([string]$linuxHome).Trim()

function Resolve-LinuxPath {

    param([string]$Path)

    if ($Path.StartsWith("~/")) {
        return $linuxHome + $Path.Substring(1)
    }

    return $Path
}

$bashFiles = @(
    (Join-Path $source "gentle-cli-linux.sh")
    (Join-Path $source "gentle-upgrade-backup.sh")
    (Join-Path $source "gentle-upgrade-install.sh")
)

foreach ($name in $linuxFiles) {
    $bashFiles += Join-Path $linuxSource $name
}

foreach ($file in $bashFiles) {

    if (-not (Test-Path $file -PathType Leaf)) {
        throw "Missing Bash source: $file"
    }

    $path = wsl.exe -d $distro --exec wslpath -a -u `
        ($file.Replace("\", "/"))

    if ($LASTEXITCODE -ne 0 -or -not $path) {
        throw "Unable to resolve Bash source."
    }

    wsl.exe -d $distro --exec /bin/bash -n `
        (([string]$path).Trim())

    if ($LASTEXITCODE -ne 0) {
        throw "Invalid Bash source: $file"
    }

    Write-Host "[OK] Bash source: $(Split-Path $file -Leaf)"
}

foreach ($name in @("node", "gentle_shell", "engram")) {

    $file = [Environment]::ExpandEnvironmentVariables(
        $config.windows.$name
    )

    if (-not (Test-Path $file -PathType Leaf)) {
        throw "Missing Windows dependency: $name"
    }

    Write-Host "[OK] Windows dependency: $name"
}

$shell = Resolve-LinuxPath $config.linux.gentle_shell
$node = Resolve-LinuxPath $config.linux.node
$desktop = Resolve-LinuxPath $config.linux.desktop
$engram = Resolve-LinuxPath $config.linux.engram

$executables = @(
    "$shell/node_modules/.bin/gentle-shell",
    "$node/bin/node",
    "$desktop/gentle-shell-gpui",
    "$desktop/gentle-shell-server",
    $engram
)

foreach ($file in $executables) {

    wsl.exe -d $distro --exec test -x $file

    if ($LASTEXITCODE -ne 0) {
        throw "Missing Linux executable: $file"
    }

    Write-Host "[OK] Linux executable: $(Split-Path $file -Leaf)"
}

foreach ($command in @(
    "python3", "git", "pgrep", "setsid",
    "ss", "awk", "grep", "install", "cmp"
)) {

    wsl.exe -d $distro --exec /bin/bash -c `
        "command -v $command"

    if ($LASTEXITCODE -ne 0) {
        throw "Missing Linux dependency: $command"
    }
}

Write-Host ""
Write-Host "=== RECOVERY PLAN ===" -ForegroundColor Cyan
Write-Host "Windows scripts: $Target"
Write-Host "Linux scripts: $linuxHome/.local/bin"
Write-Host "Private runtime pointer: ~/.config/gentle-runtime/config-path"
Write-Host "Preserve local configuration and Engram databases."
Write-Host "Backup existing launchers before replacement."
Write-Host "No software downloads or upgrades."
Write-Host ""
Write-Host "[OK] Recovery preview completed." -ForegroundColor Green
Write-Host "No installation performed."
