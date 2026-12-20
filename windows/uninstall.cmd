@echo off
rem Double-click to remove OneDrive Watchdog.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0uninstall.ps1"
echo.
pause
