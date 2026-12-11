@echo off
setlocal
powershell.exe -NoProfile -File "%~dp0gentle-desktop-wsl.ps1"
if errorlevel 1 (
    echo Gentle Desktop failed. Review the output above.
    pause
    exit /b 1
)
exit /b 0
