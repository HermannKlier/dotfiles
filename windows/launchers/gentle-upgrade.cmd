@echo off
setlocal
powershell.exe -NoProfile -File "%~dp0gentle-upgrade.ps1" %*
exit /b %errorlevel%
