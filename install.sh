#!/bin/zsh
# OneDrive Watchdog'u kurar (veya gunceller).
set -e
cd "${0:A:h}"
LABEL=com.local.onedrive-watchdog
DEST="$HOME/Library/Application Support/OneDriveWatchdog"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
mkdir -p "$DEST" "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
cp watchdog.sh "$DEST/watchdog.sh"; chmod +x "$DEST/watchdog.sh"
sed "s|__HOME__|$HOME|g" $LABEL.plist.template > "$PLIST"
plutil -lint "$PLIST" >/dev/null
launchctl bootout gui/$(id -u)/$LABEL 2>/dev/null || true
launchctl bootstrap gui/$(id -u) "$PLIST"
echo "Kuruldu. Log: ~/Library/Logs/OneDriveWatchdog.log"
