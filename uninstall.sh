#!/bin/zsh
# OneDrive Watchdog'u kaldirir.
LABEL=com.local.onedrive-watchdog
launchctl bootout gui/$(id -u)/$LABEL 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
rm -rf "$HOME/Library/Application Support/OneDriveWatchdog"
rm -f "$HOME/.onedrive-watchdog-pause"
echo "Kaldirildi. (Log dosyasi korundu: ~/Library/Logs/OneDriveWatchdog.log)"
