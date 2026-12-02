#requires -Version 5.1
param([switch]$Apply)
if ($Apply) { throw 'Historical installer disabled. Use setup-gentle-shell-510.ps1.' }
Write-Host '[PREVIEW] Historical installer disabled; see gentle-shell-510-enterprise.md.'
