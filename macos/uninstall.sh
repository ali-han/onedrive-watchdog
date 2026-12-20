#!/bin/zsh
# OneDrive Watchdog for macOS - uninstaller. Does not touch OneDrive or your files.
LABEL=com.local.onedrive-watchdog
launchctl bootout gui/$(id -u)/$LABEL 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
rm -rf "$HOME/Library/Application Support/OneDriveWatchdog"
rm -f "$HOME/.onedrive-watchdog-pause"
echo "OneDrive Watchdog removed. (The log was kept: ~/Library/Logs/OneDriveWatchdog.log)"
