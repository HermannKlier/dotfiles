#requires -Version 5.1
# Recovery proposal; -Apply not validated on a fresh PC. Requires IT approval.
[CmdletBinding()]
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$npm = (Get-Command npm.cmd -ErrorAction Stop).Source
$node = (Get-Command node.exe -ErrorAction Stop).Source
$prefix = (& $npm prefix -g).Trim()
if ($LASTEXITCODE -ne 0 -or -not $prefix) { throw 'Cannot determine npm prefix.' }
$prefix = [IO.Path]::GetFullPath($prefix)
if (-not $prefix.StartsWith([IO.Path]::GetFullPath($HOME).TrimEnd('\') + '\',[StringComparison]::OrdinalIgnoreCase)) { throw 'Prefix outside user profile.' }
if ((Split-Path $node -Parent) -ine $prefix) { throw 'Node and npm prefix differ; review manually.' }
$pkg = Join-Path $prefix 'node_modules\gentle-pi\package.json'
$entry = Join-Path $prefix 'node_modules\gentle-pi\bin\gentle-shell.mjs'
$bin = Join-Path $HOME 'apps\bin'
$launcher = Join-Path $bin 'gentle-shell.cmd'
$expected = @('@echo off','set "ENGRAM_URL=http://127.0.0.1:7437"','set "ENGRAM_BIN=%USERPROFILE%\apps\engram\engram.exe"','',('"' + $node + '" "' + $entry + '" --isolated %*')) -join [Environment]::NewLine
$installed = Test-Path -LiteralPath $pkg -PathType Leaf
if ($installed) {
  $v = (Get-Content -LiteralPath $pkg -Raw | ConvertFrom-Json).version
  if ($v -ne '5.1.0' -or -not (Test-Path -LiteralPath $entry -PathType Leaf)) { throw 'Different or incomplete package; review manually.' }
}
if (Test-Path -LiteralPath $launcher) {
  if ((Get-Content -LiteralPath $launcher -Raw).Trim() -ne $expected.Trim()) { throw 'Different launcher; no overwrite.' }
}
Write-Host "[PLAN] gentle-pi@5.1.0 at $prefix; launcher $launcher; isolated home .gentle-shell\agent."
Write-Host '[INFO] JS-only installation; native Gentle AI not provisioned. IT approval required; no security policy changes.'
if (-not $Apply) { Write-Host '[PREVIEW] No changes.'; return }
if (-not $installed) {
  & $npm install -g --ignore-scripts gentle-pi@5.1.0
  if ($LASTEXITCODE -ne 0) { throw 'npm install failed.' }
}
if (-not (Test-Path -LiteralPath $entry -PathType Leaf)) { throw 'Missing entry point.' }
if ((Get-Content -LiteralPath $pkg -Raw | ConvertFrom-Json).version -ne '5.1.0') { throw 'Unexpected version.' }
& $node $entry --isolated --version
if ($LASTEXITCODE -ne 0) { throw 'Version check failed.' }
if (-not (Test-Path -LiteralPath $bin)) { New-Item -ItemType Directory -Path $bin | Out-Null }
if (-not (Test-Path -LiteralPath $launcher)) { [IO.File]::WriteAllText($launcher,$expected + [Environment]::NewLine,[Text.Encoding]::ASCII) }
$p = [Environment]::GetEnvironmentVariable('Path','User')
if (@($p -split ';') -notcontains $bin) { [Environment]::SetEnvironmentVariable('Path',($bin + ';' + $p),'User') }
Write-Host '[NEXT] Before interactive use, verify the approved Engram server /compatibility; explicit URL/BIN bypass automatic detection guard. Authenticate locally; never publish auth or sessions.'
