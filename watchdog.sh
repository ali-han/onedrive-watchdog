#!/bin/zsh
# OneDrive watchdog: OneDrive kapanmissa arka planda yeniden acar.
# launchd tarafindan her 60 saniyede bir calistirilir.

APP="/Applications/OneDrive.app"
LOG="$HOME/Library/Logs/OneDriveWatchdog.log"
PAUSE="$HOME/.onedrive-watchdog-pause"
STATE="$HOME/Library/Application Support/OneDriveWatchdog/last_seen"

log() { print -r -- "$(date '+%Y-%m-%d %H:%M:%S')  $*" >> "$LOG"; }

# Log dosyasi 1 MB'i gecerse kirp
if [[ -f "$LOG" && $(stat -f%z "$LOG") -gt 1048576 ]]; then
  tail -n 500 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
fi

[[ -d "$APP" ]] || exit 0
[[ -f "$PAUSE" ]] && exit 0     # kullanici bilerek durdurmus

if pgrep -x OneDrive >/dev/null; then
  date +%s > "$STATE"
  exit 0
fi

last=$(cat "$STATE" 2>/dev/null)
ago=""
[[ -n "$last" ]] && ago=" (en son $(( $(date +%s) - last )) sn once calisiyordu)"
log "OneDrive calismiyor${ago} -> yeniden aciliyor"

# -g: one getirme, -j: gizli ac
open -g -j "$APP"
sleep 15
if pgrep -x OneDrive >/dev/null; then
  log "OneDrive yeniden acildi (pid $(pgrep -x OneDrive))"
  osascript -e 'display notification "OneDrive kapanmisti, yeniden acildi." with title "OneDrive Watchdog"' 2>/dev/null
else
  log "UYARI: OneDrive acilamadi"
  osascript -e 'display notification "OneDrive yeniden acilamadi, elle kontrol edin." with title "OneDrive Watchdog"' 2>/dev/null
fi
