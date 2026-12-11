@echo off
setlocal

echo Synchronizing Engram memories...

powershell.exe -NoProfile -File "%~dp0engram-sync.ps1" -Mode Fast -Project All

if errorlevel 1 (
    echo Engram synchronization failed.
    pause
    exit /b 1
)

echo Starting Gentle Shell Desktop WSL...

wsl.exe -d Ubuntu-24.04 --cd ~ -- /bin/bash -c "exec ~/.local/bin/gentle-desktop-start"

if errorlevel 1 (
    echo Desktop startup or execution failed.
    pause
    exit /b 1
)

echo.
echo Checking Desktop shutdown...

wsl.exe -d Ubuntu-24.04 -- /bin/bash -c "exec ~/.local/bin/gentle-desktop-stop"

if errorlevel 1 (
    echo.
    echo Automatic shutdown cancelled.
    echo Active sessions or residual processes may exist.
    echo Review sessions before running gentle-stop.
    pause
    exit /b 1
)

echo.
echo Synchronizing final Engram memories...

powershell.exe -NoProfile -File "%~dp0engram-sync.ps1" -Mode Fast -Project All

if errorlevel 1 (
    echo Final synchronization failed.
    echo Check logs and run gentle-stop again.
    pause
    exit /b 1
)

echo.
echo Gentle Shell Desktop closed successfully.
echo Engram memories synchronized.

endlocal
exit /b 0