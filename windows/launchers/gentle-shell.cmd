@echo off
setlocal
powershell.exe -NoProfile -File "%~dp0gentle-cli-wsl.ps1" %*
exit /b %errorlevel%
