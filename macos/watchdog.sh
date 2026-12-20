#!/bin/zsh
# OneDrive Watchdog for macOS: if OneDrive is not running, reopen it in the background.
# launchd runs this script at login and every 60 seconds.

APP="/Applications/OneDrive.app"
LOG="$HOME/Library/Logs/OneDriveWatchdog.log"
PAUSE="$HOME/.onedrive-watchdog-pause"
STATE="$HOME/Library/Application Support/OneDriveWatchdog/last_seen"

log() { print -r -- "$(date '+%Y-%m-%d %H:%M:%S')  $*" >> "$LOG"; }

# Keep the log small: past 1 MB, keep the last 500 lines.
if [[ -f "$LOG" && $(stat -f%z "$LOG") -gt 1048576 ]]; then
  tail -n 500 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
fi

[[ -d "$APP" ]] || exit 0
[[ -f "$PAUSE" ]] && exit 0     # the user stopped OneDrive on purpose

if pgrep -x OneDrive >/dev/null; then
  date +%s > "$STATE"
  exit 0
fi

last=$(cat "$STATE" 2>/dev/null)
ago=""
[[ -n "$last" ]] && ago=" (last seen running $(( $(date +%s) - last )) s ago)"
log "OneDrive is not running${ago} -> reopening"

# -g: do not bring to front, -j: launch hidden
open -g -j "$APP"
sleep 15
if pgrep -x OneDrive >/dev/null; then
  log "OneDrive reopened (pid $(pgrep -x OneDrive))"
  osascript -e 'display notification "OneDrive had quit and was reopened." with title "OneDrive Watchdog"' 2>/dev/null
else
  log "WARNING: OneDrive could not be reopened"
  osascript -e 'display notification "OneDrive could not be reopened. Please check it." with title "OneDrive Watchdog"' 2>/dev/null
fi
