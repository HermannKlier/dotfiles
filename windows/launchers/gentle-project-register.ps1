param(
    [string]$ProjectPath = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

$configPath = Join-Path $PSScriptRoot "engram-sync.local.json"
$runtimePath = Join-Path $PSScriptRoot "gentle-runtime.local.json"

$runtime = Get-Content $runtimePath -Raw | ConvertFrom-Json

if (-not $runtime.settings.auto_register_projects) {
    return
}

$previousErrorPreference = $ErrorActionPreference

try {
    $ErrorActionPreference = "Continue"

    $root = git -C $ProjectPath rev-parse --show-toplevel 2>$null

    $gitResult = $LASTEXITCODE
}
finally {
    $ErrorActionPreference = $previousErrorPreference
}

if ($gitResult -ne 0 -or -not $root) {
    Write-Host "[INFO] No Git project detected. Registration skipped."
    return
}

if ($LASTEXITCODE -ne 0 -or -not $root) {
    Write-Host "No Git project detected. Registration skipped."
    return
}

$root = [IO.Path]::GetFullPath(
    ([string]$root).Trim().Replace("/", "\")
)

$apps = [IO.Path]::GetFullPath(
    (Join-Path $HOME "apps")
).TrimEnd("\")

if (-not $root.StartsWith(
    "$apps\",
    [StringComparison]::OrdinalIgnoreCase
)) {
    Write-Host "Project outside apps. Registration skipped."
    return
}

$parent = Split-Path $root -Parent

if (-not $parent.Equals(
    $apps,
    [StringComparison]::OrdinalIgnoreCase
)) {
    Write-Host "Nested Git root. Registration skipped."
    return
}

$item = Get-Item -LiteralPath $root -Force

if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
    Write-Host "Linked project directory. Registration skipped."
    return
}

$name = Split-Path $root -Leaf
$id = $name.ToLowerInvariant()

if ($name -notmatch '^[A-Za-z0-9][A-Za-z0-9_-]*$' -or
    $name -eq "All") {
    Write-Host "Unsupported project name. Registration skipped."
    return
}

$config = Get-Content $configPath -Raw | ConvertFrom-Json

if ($name -in $config.projects) {
    Write-Host "[OK] Project already registered: $name"
    return
}

Write-Host ""
Write-Host "New project detected: $name" -ForegroundColor Cyan
Write-Host "Project folder: $root"
Write-Host "Synchronization: local Windows-WSL only."
Write-Host "Prompts are excluded."
Write-Host "No cloud or GitHub transfer."

$answer = Read-Host "Authorize local memory synchronization? [y/N]"

if ($answer -notin @("y", "yes", "s", "si")) {
    Write-Host "Registration skipped."
    return
}

$syncRoot = [Environment]::ExpandEnvironmentVariables(
    $config.sync_root
)

$lockPath = Join-Path $syncRoot "sync.lock"
$lock = $null

try {
    $lock = [IO.File]::Open(
        $lockPath,
        [IO.FileMode]::OpenOrCreate,
        [IO.FileAccess]::ReadWrite,
        [IO.FileShare]::None
    )

    $config = Get-Content $configPath -Raw |
        ConvertFrom-Json

    if ($name -in $config.projects) {
        Write-Host "[OK] Project already registered."
        return
    }

    $directory = Join-Path $syncRoot $name

    if (Test-Path $directory) {
        throw "Existing sync directory requires manual review."
    }

    $utf8 = New-Object System.Text.UTF8Encoding($false)

    New-Item -ItemType Directory -Path $directory |
        Out-Null

    git -C $directory init -q -b main

    if ($LASTEXITCODE -ne 0) {
        throw "Unable to initialize local sync repository."
    }

    New-Item -ItemType Directory `
        -Path "$directory\.engram" | Out-Null

    $projectConfig = @{
        project_name = $id
    }

    [IO.File]::WriteAllText(
        "$directory\.engram\config.json",
        ($projectConfig | ConvertTo-Json) + "`n",
        $utf8
    )

    $stamp = Get-Date -Format "yyyyMMdd-HHmmssfff"

    Copy-Item $configPath "$configPath.backup-$stamp"

    $config.projects = @($config.projects) + @($name)

    $temp = "$configPath.tmp"

    [IO.File]::WriteAllText(
        $temp,
        ($config | ConvertTo-Json -Depth 6) + "`n",
        $utf8
    )

    [IO.File]::Replace($temp, $configPath, "$configPath.replace-backup-$stamp")

    Write-Host "[OK] Project registered: $name" `
        -ForegroundColor Green
}
finally {
    if ($null -ne $lock) {
        $lock.Dispose()
    }
}
