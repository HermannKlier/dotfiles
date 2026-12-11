param(
    [ValidateSet("Check", "Sync", "Fast")]
    [string]$Mode,

    [string]$Project = "All",

    [string]$ConfigPath = (
        Join-Path $PSScriptRoot "engram-sync.local.json"
    )
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $ConfigPath)) {
    throw "Local configuration file not found."
}

$Settings = Get-Content -LiteralPath $ConfigPath -Raw |
    ConvertFrom-Json

if ($Settings.schema_version -ne 1) {
    throw "Unsupported configuration schema."
}

if (-not $Mode) {
    $Mode = [string]$Settings.default_mode
}

if ($Mode -notin @("Check", "Sync", "Fast")) {
    throw "Invalid synchronization mode."
}

$RuntimePath = Join-Path $PSScriptRoot "gentle-runtime.local.json"

if (
    [IO.Path]::GetFullPath($ConfigPath) -eq
    [IO.Path]::GetFullPath(
        (Join-Path $PSScriptRoot "engram-sync.local.json")
    ) -and
    (Test-Path -LiteralPath $RuntimePath)
) {

    $Runtime = Get-Content -LiteralPath $RuntimePath -Raw |
        ConvertFrom-Json

    if ($Runtime.schema_version -ne 1) {
        throw "Unsupported runtime configuration."
    }

    $Settings.distribution = $Runtime.linux.distribution
    $Settings.windows_engram = $Runtime.windows.engram
    $Settings.linux_engram = $Runtime.linux.engram
}

$Distribution = [string]$Settings.distribution

if ($Distribution -notmatch '^[A-Za-z0-9._-]+$') {
    throw "Invalid WSL distribution."
}

$WindowsEngram = [Environment]::ExpandEnvironmentVariables(
    [string]$Settings.windows_engram
)

$SyncRoot = [Environment]::ExpandEnvironmentVariables(
    [string]$Settings.sync_root
)

$LinuxHome = (
    wsl.exe -d $Distribution -- printenv HOME
)

if ($LASTEXITCODE -ne 0 -or -not $LinuxHome) {
    throw "Unable to resolve Linux home."
}

$LinuxHome = ([string]$LinuxHome).Trim()

$LinuxEngram = [string]$Settings.linux_engram

if ($LinuxEngram.StartsWith("~/")) {
    $LinuxEngram = $LinuxHome + $LinuxEngram.Substring(1)
}

$LinuxRoot = (
    wsl.exe -d $Distribution -- wslpath -a -u ($SyncRoot.Replace("\", "/"))
)

if ($LASTEXITCODE -ne 0 -or -not $LinuxRoot) {
    throw "Unable to resolve Linux synchronization path."
}

$LinuxRoot = ([string]$LinuxRoot).Trim()

if ($LinuxRoot -notmatch '^/[A-Za-z0-9_./-]+$' -or
    $LinuxEngram -notmatch '^/[A-Za-z0-9_./-]+$') {
    throw "Unsupported Linux path."
}

$ConfiguredProjects = @($Settings.projects)

if ($ConfiguredProjects.Count -eq 0) {
    throw "No projects configured."
}

foreach ($Item in $ConfiguredProjects) {
    if ($Item -notmatch '^[A-Za-z0-9][A-Za-z0-9_-]*$' -or
        $Item -eq "All") {
        throw "Invalid project name."
    }
}

if ($Project -eq "All") {
    $Projects = $ConfiguredProjects
}
elseif ($Project -in $ConfiguredProjects) {
    $Projects = @($Project)
}
else {
    throw "Project not configured."
}

$LogRoot = Join-Path $SyncRoot "logs"
$LogFile = Join-Path $LogRoot (
    "sync-" + (Get-Date -Format "yyyyMMdd-HHmmss-fff") + ".log"
)

function Write-Log {
    param([string]$Message)

    $Line = "[{0}] {1}" -f (
        Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    ), $Message

    Write-Host $Line
    [System.IO.File]::AppendAllText($LogFile, $Line + [Environment]::NewLine, [System.Text.Encoding]::UTF8)
}

function Invoke-Engram {
    param(
        [string]$Platform,
        [string]$Name,
        [string[]]$Arguments
    )

    Write-Log "$Platform | $Name | $($Arguments -join ' ')"

    $Info = New-Object System.Diagnostics.ProcessStartInfo
    $Info.UseShellExecute = $false
    $Info.RedirectStandardOutput = $true
    $Info.RedirectStandardError = $true
    $Info.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    $Info.StandardErrorEncoding = [System.Text.Encoding]::UTF8
    $Info.CreateNoWindow = $true
    $Info.EnvironmentVariables["ENGRAM_NO_UPDATE_CHECK"] = "1"

    if ($Platform -eq "Windows") {
        $Info.FileName = $WindowsEngram
        $Info.WorkingDirectory = Join-Path $SyncRoot $Name
        $Info.Arguments = $Arguments -join " "
    }
    else {
        $Directory = "$LinuxRoot/$Name"
        $Info.FileName = (Get-Command wsl.exe -ErrorAction Stop).Source
        $Info.Arguments = "-d $Distribution --cd $Directory -- /usr/bin/env ENGRAM_NO_UPDATE_CHECK=1 $LinuxEngram " + ($Arguments -join " ")
    }

    $Process = New-Object System.Diagnostics.Process
    $Process.StartInfo = $Info

    try {
        if (-not $Process.Start()) {
            throw "Unable to start Engram"
        }

        $OutTask = $Process.StandardOutput.ReadToEndAsync()
        $ErrTask = $Process.StandardError.ReadToEndAsync()

        $Process.WaitForExit()

        $StdOut = $OutTask.GetAwaiter().GetResult()
        $StdErr = $ErrTask.GetAwaiter().GetResult()
        $Code = $Process.ExitCode

        foreach ($Line in ($StdOut -split '\r?\n')) {
            if ($Line) {
                Write-Log $Line
            }
        }

        foreach ($Line in ($StdErr -split '\r?\n')) {
            if ($Line) {
                Write-Log "[stderr] $Line"
            }
        }

        if ($Code -ne 0) {
            throw "$Platform / $Name failed: exit code $Code"
        }

        if ($Arguments -contains "--status") {
            $Pending = [regex]::Match(
                $StdOut,
                '(?m)^\s*Pending import:\s*(\d+)\s*$'
            )

            if (-not $Pending.Success) {
                throw "$Platform / ${Name}: pending imports could not be verified"
            }

            if ([int]$Pending.Groups[1].Value -ne 0) {
                throw "$Platform / ${Name}: pending imports detected"
            }
        }
    }
    finally {
        $Process.Dispose()
    }
}

$Lock = $null
$Result = 0

try {
    $LockPath = Join-Path $SyncRoot "sync.lock"

    $Lock = [System.IO.File]::Open(
        $LockPath,
        [System.IO.FileMode]::OpenOrCreate,
        [System.IO.FileAccess]::ReadWrite,
        [System.IO.FileShare]::None
    )

    New-Item -ItemType Directory -Path $LogRoot -Force |
        Out-Null

    Write-Log "Starting Engram synchronization"
    Write-Log "Mode: $Mode"

    if (-not (Test-Path $WindowsEngram)) {
        throw "Windows Engram executable not found"
    }

    foreach ($Name in $Projects) {
        $Id = $Name.ToLowerInvariant()
        $Directory = Join-Path $SyncRoot $Name

        if (-not (Test-Path "$Directory\.engram\config.json")) {
            throw "Missing project configuration: $Name"
        }

        $Config = Get-Content "$Directory\.engram\config.json" -Raw |
            ConvertFrom-Json

        if ($Config.project_name -ne $Id) {
            throw "Unexpected project configuration: $Name"
        }

        Write-Log "Processing project: $Name"

        if ($Mode -in @("Sync", "Fast")) {
            Invoke-Engram "Windows" $Name @(
                "sync", "--import", "--project", $Id
            )

            Invoke-Engram "Ubuntu" $Name @(
                "sync", "--import", "--project", $Id
            )

            Invoke-Engram "Windows" $Name @(
                "sync", "--project", $Id
            )

            Invoke-Engram "Ubuntu" $Name @(
                "sync", "--import", "--project", $Id
            )

            Invoke-Engram "Ubuntu" $Name @(
                "sync", "--project", $Id
            )

            Invoke-Engram "Windows" $Name @(
                "sync", "--import", "--project", $Id
            )
        }

        foreach ($Platform in @("Windows", "Ubuntu")) {
            Invoke-Engram $Platform $Name @(
                "sync", "--status", "--project", $Id
            )

            if ($Mode -ne "Fast") {
                Invoke-Engram $Platform $Name @(
                    "stats", "--project", $Id
                )

                Invoke-Engram $Platform $Name @(
                    "doctor", "--project", $Id
                )
            }
        }
    }

    Write-Log "Completed successfully"
}
catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red

    if (Test-Path $LogRoot) {
        Add-Content -LiteralPath $LogFile `
            -Value "ERROR: $($_.Exception.Message)"
    }

    $Result = 1
}
finally {
    if ($null -ne $Lock) {
        $Lock.Dispose()
    }
}

exit $Result