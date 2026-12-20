# OneDrive Watchdog: auto-restart OneDrive when it quits (macOS & Windows)

**OneDrive keeps closing by itself and stops syncing?** The OneDrive sync client sometimes quits with no error: the cloud icon disappears and your files silently stop syncing until you notice. Nothing restarts it. OneDrive Watchdog is a tiny, free, open-source script that checks every 60 seconds and reopens OneDrive in the background.

**Full write-up (causes, reset commands, FAQ): https://ali-han.github.io/onedrive-watchdog/**

- No admin rights, no installer package, nothing to configure
- Never reads your files and never contacts the internet after installation
- Notification + log line every time it reopens OneDrive
- Pause it any time with a single file

## Install

**macOS**: open Terminal and paste:

```sh
curl -fsSL https://raw.githubusercontent.com/ali-han/onedrive-watchdog/main/macos/install.sh | zsh
```

**Windows 10/11**: open PowerShell (Start → type *PowerShell*) and paste:

```powershell
powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/ali-han/onedrive-watchdog/main/windows/install.ps1 | iex"
```

Or [download the ZIP](https://github.com/ali-han/onedrive-watchdog/archive/refs/heads/main.zip), extract it and double-click `windows\install.cmd` (macOS: `zsh macos/install.sh`).

## Use

| | macOS | Windows |
|---|---|---|
| Keep OneDrive closed on purpose | `touch ~/.onedrive-watchdog-pause` | `ni $HOME\.onedrive-watchdog-pause` |
| Resume | `rm ~/.onedrive-watchdog-pause` | `del $HOME\.onedrive-watchdog-pause` |
| Log | `~/Library/Logs/OneDriveWatchdog.log` | `%LOCALAPPDATA%\OneDriveWatchdog\watchdog.log` |
| Uninstall | `curl -fsSL https://raw.githubusercontent.com/ali-han/onedrive-watchdog/main/macos/uninstall.sh \| zsh` | `powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/ali-han/onedrive-watchdog/main/windows/uninstall.ps1 \| iex"` or `windows\uninstall.cmd` |

## How it works

- **macOS**: `macos/watchdog.sh`, run by a launchd LaunchAgent (`com.local.onedrive-watchdog`) at login and every 60 s. If `pgrep -x OneDrive` finds nothing it runs `open -g -j /Applications/OneDrive.app` (hidden, not brought to front), checks again 15 s later and shows a notification.
- **Windows**: `windows/watchdog.ps1`, started hidden at sign-in by a per-user Task Scheduler task named *OneDrive Watchdog* (falls back to the `HKCU\...\Run` key if the task cannot be created). Every 60 s it looks for `OneDrive.exe` in the user's session and starts it with `/background` if it is missing. It skips the check while OneDrive is updating itself.
- Logs are trimmed automatically past 1 MB.

## Limits

- It catches OneDrive **quitting**, not OneDrive hanging while open. For a stuck or frequently quitting client, reset it (below).
- It treats the symptom. If you can find the trigger (often a specific file or folder), fix that too.

## Reset OneDrive (official)

Rebuilds OneDrive's local sync state. Microsoft says no files are lost, but a full re-sync follows.

- **Windows**: Win+R → `%localappdata%\Microsoft\OneDrive\onedrive.exe /reset`
  (or `"C:\Program Files\Microsoft OneDrive\onedrive.exe" /reset`, or the `Program Files (x86)` path)
- **macOS**: quit OneDrive, then run
  `"/Applications/OneDrive.app/Contents/Resources/ResetOneDriveAppStandalone.command"`
  (App Store version: `ResetOneDriveApp.command`)

Source: [Microsoft Support: Reset OneDrive](https://support.microsoft.com/en-us/office/reset-onedrive-34701e00-bf7b-42db-b960-84905399050c)

## Türkçe

OneDrive, Mac'te ve Windows'ta hata göstermeden kapanabiliyor. Kapandıktan sonra eşitleme sessizce duruyor, çünkü onu yeniden başlatan bir şey yok. Bu araç OneDrive'ı her 60 saniyede bir kontrol eder ve kapanmışsa arka planda yeniden açar. Yukarıdaki kurulum satırını Mac'te Terminal'e, Windows'ta PowerShell'e yapıştırmanız yeterli. Ayrıntılı Türkçe özet için: https://ali-han.github.io/onedrive-watchdog/#tr

## License

MIT. Independent project, not affiliated with or endorsed by Microsoft. OneDrive is a trademark of Microsoft Corporation.
