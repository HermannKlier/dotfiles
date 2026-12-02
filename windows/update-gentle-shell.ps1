#requires -Version 5.1
[CmdletBinding()]
param([string]$Version='latest',[switch]$Apply)
$ErrorActionPreference='Stop'
& npm.cmd list -g gentle-pi --depth=0
& npm.cmd view gentle-pi version
Write-Host "Requested version: $Version"
Write-Host 'Review compatibility, approved packages, and launcher before updating; see gentle-shell-510-enterprise.md.'
if ($Apply) { throw 'Automatic updates disabled pending validation of the new recovery procedure.' }
Write-Host '[PREVIEW] No changes.'
