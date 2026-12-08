#requires -Version 5.1
# Recovery proposal. Apply not validated on Windows. IT approval required.
[CmdletBinding()]
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$root = Join-Path $HOME 'apps'
$prefix = Join-Path $root 'gentle-shell-5.2.1'
$node = Join-Path $root 'node-v24.23.0-win-x64\node.exe'
$npm = Join-Path (Split-Path $node -Parent) 'npm.cmd'
$entry = Join-Path $prefix 'node_modules\gentle-pi\bin\gentle-shell.mjs'
$pkg = Join-Path $prefix 'node_modules\gentle-pi\package.json'
$provider = Join-Path $prefix 'node_modules\gentle-pi\runtime\provider-configs.mjs'
$bin = Join-Path $root 'bin'
$cli = Join-Path $bin 'gentle-shell.cmd'
$gui = Join-Path $bin 'gentle-desktop.cmd'
$desktop = Join-Path $root 'gentle-shell-gpui\0.1.35\gentle-shell-gpui.exe'
$cliText = (Get-Content -LiteralPath (Join-Path $PSScriptRoot 'launchers\gentle-shell.cmd.in') -Raw).Replace('@NODE@',$node).Replace('@ENTRY@',$entry)
$guiText = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'launchers\gentle-desktop.cmd') -Raw
function Normalize-Launcher([string]$Text) { return (($Text -replace '\r\n', "`n").Trim()) }
foreach ($pair in @(@{Path=$cli;Text=$cliText},@{Path=$gui;Text=$guiText})) {
    if ((Test-Path -LiteralPath $pair.Path) -and ((Normalize-Launcher (Get-Content -LiteralPath $pair.Path -Raw)) -cne (Normalize-Launcher $pair.Text))) {
        throw "Existing launcher differs; no overwrite: $($pair.Path)"
    }
}
Write-Host "[PLAN] gentle-pi 5.2.1 and Pi 1.8.0 under $prefix"
Write-Host '[PLAN] Generate CLI and Desktop launchers only if absent. No PATH or policy changes.'
Write-Host '[INFO] Native Gentle AI remains unprovisioned. Approved partial JS installation only.'
foreach ($path in @($node,$npm,$desktop,(Join-Path $root 'engram\engram.exe'))) {
    Write-Host "[CHECK] $(Test-Path -LiteralPath $path -PathType Leaf) $path"
}
if (-not $Apply) { Write-Host '[PREVIEW] No changes.'; return }
if (-not (Test-Path -LiteralPath $node -PathType Leaf) -or -not (Test-Path -LiteralPath $npm -PathType Leaf)) { throw 'Approved Node/npm required.' }
if (-not (Test-Path -LiteralPath $desktop -PathType Leaf)) { throw 'Approved Desktop installation required.' }
if (-not (Test-Path -LiteralPath (Join-Path $root 'engram\engram.exe') -PathType Leaf)) { throw 'Approved Engram installation required.' }
if ((& $node --version).Trim() -ne 'v24.23.0' -or $LASTEXITCODE -ne 0) { throw 'Unexpected Node version.' }
if (-not (Test-Path -LiteralPath $pkg -PathType Leaf)) {
    if ((Test-Path -LiteralPath $prefix) -and @(Get-ChildItem -LiteralPath $prefix -Force).Count -gt 0) { throw 'Nonempty installation directory; inspect manually.' }
    & $npm install --prefix "$prefix" --ignore-scripts --save-exact gentle-pi@5.2.1 @earendil-works/pi-coding-agent@1.8.0 @earendil-works/pi-ai@1.8.0 @earendil-works/pi-tui@1.8.0
    if ($LASTEXITCODE -ne 0) { throw 'npm install failed.' }
}
if (-not (Test-Path -LiteralPath $entry -PathType Leaf) -or -not (Test-Path -LiteralPath $provider -PathType Leaf)) { throw 'Incomplete package.' }
if ((Get-Content -LiteralPath $pkg -Raw | ConvertFrom-Json).version -ne '5.2.1') { throw 'Unexpected Shell version.' }
$reported = & $node $entry --isolated --version --json
if ($LASTEXITCODE -ne 0) { throw 'Version check failed.' }
$v = $reported | ConvertFrom-Json
if ($v.gentleShell -ne '5.2.1' -or $v.pi -ne '1.8.0') { throw 'Unexpected runtime versions.' }
if (-not (Test-Path -LiteralPath $bin)) { New-Item -ItemType Directory -Path $bin | Out-Null }
foreach ($pair in @(@{Path=$cli;Text=$cliText},@{Path=$gui;Text=$guiText})) {
    if (-not (Test-Path -LiteralPath $pair.Path)) {
        $bytes = [Text.Encoding]::ASCII.GetBytes((Normalize-Launcher $pair.Text).Replace("`n","`r`n") + "`r`n")
        $stream = [IO.File]::Open($pair.Path,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        try { $stream.Write($bytes,0,$bytes.Length) } finally { $stream.Dispose() }
    }
}
Write-Host '[NEXT] Verify PATH priority manually, approved Engram /compatibility, and all runtime tests. Authenticate locally.'
