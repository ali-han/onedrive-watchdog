#!/bin/zsh
# OneDrive Watchdog for macOS - installer (also updates an existing install).
#
# From a downloaded copy of the repo:   zsh macos/install.sh
# One line, without downloading:        curl -fsSL https://raw.githubusercontent.com/ali-han/onedrive-watchdog/main/macos/install.sh | zsh
set -e

LABEL=com.local.onedrive-watchdog
RAW="https://raw.githubusercontent.com/ali-han/onedrive-watchdog/main/macos"
DEST="$HOME/Library/Application Support/OneDriveWatchdog"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

# Find the source files: next to this script, or download them (curl | zsh case).
SRC="${0:A:h}"
if [[ ! -f "$SRC/watchdog.sh" || ! -f "$SRC/$LABEL.plist.template" ]]; then
  SRC=$(mktemp -d)
  echo "Downloading files..."
  curl -fsSL "$RAW/watchdog.sh" -o "$SRC/watchdog.sh"
  curl -fsSL "$RAW/$LABEL.plist.template" -o "$SRC/$LABEL.plist.template"
fi

if [[ ! -d /Applications/OneDrive.app ]]; then
  echo "Note: /Applications/OneDrive.app was not found. The watchdog is installed anyway"
  echo "      and will start working as soon as OneDrive is installed."
fi

mkdir -p "$DEST" "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
cp "$SRC/watchdog.sh" "$DEST/watchdog.sh"; chmod +x "$DEST/watchdog.sh"
sed "s|__HOME__|$HOME|g" "$SRC/$LABEL.plist.template" > "$PLIST"
plutil -lint "$PLIST" >/dev/null
launchctl bootout gui/$(id -u)/$LABEL 2>/dev/null || true
launchctl bootstrap gui/$(id -u) "$PLIST"

echo "OneDrive Watchdog installed. It checks OneDrive every 60 seconds."
echo "Log:       ~/Library/Logs/OneDriveWatchdog.log"
echo "Pause:     touch ~/.onedrive-watchdog-pause   (resume: rm ~/.onedrive-watchdog-pause)"
echo "Uninstall: curl -fsSL $RAW/uninstall.sh | zsh"
