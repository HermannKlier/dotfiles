@echo off
setlocal

powershell.exe -NoProfile -File "%~dp0gentle-cli.ps1" %*

exit /b %errorlevel%
