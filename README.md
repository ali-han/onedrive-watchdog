<p align="center">
  <img src="docs/assets/logo.svg" width="84" alt="">
</p>

<h1 align="center">OneDrive Watchdog</h1>

<p align="center">
  <strong>OneDrive keeps closing by itself and silently stops syncing? This reopens it automatically.</strong><br>
  macOS &amp; Windows · no admin rights · never touches your files · MIT
</p>

<p align="center">
  <a href="https://ali-han.github.io/onedrive-watchdog/"><b>Step-by-step fix (website)</b></a> ·
  <a href="#install">Install</a> ·
  <a href="#reset-onedrive-official">Reset OneDrive</a> ·
  <a href="CONTRIBUTING.md">Contribute</a>
</p>

<p align="center">
  <a href="https://github.com/ali-han/onedrive-watchdog/actions/workflows/ci.yml"><img src="https://github.com/ali-han/onedrive-watchdog/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/platform-macOS%20%7C%20Windows-0a66d6" alt="Platforms">
  <img src="https://img.shields.io/badge/license-MIT-30a46c" alt="MIT license">
</p>

---

## The problem

The OneDrive sync client sometimes quits on its own, on both Mac and Windows. There is no error and no crash dialog: the cloud icon simply disappears and **your files stop syncing until you notice**, often days later. People report it during large syncs, while moving files, when a Mac goes to sleep and after updates ([examples](https://ali-han.github.io/onedrive-watchdog/#voices)).

Microsoft has not named a single root cause, and **nothing restarts OneDrive after it exits**. It only starts when you log in.

## The fix

OneDrive Watchdog checks every 60 seconds whether OneDrive is running and, if it is not, reopens it in the background, shows a notification and writes a log line.

<p align="center"><img src="docs/assets/screenshot-wizard.png" width="760" alt="The step-by-step fix on the website"></p>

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

Not sure which steps you need? The [website](https://ali-han.github.io/onedrive-watchdog/#fix) walks you through it.

## Everyday use

| | macOS | Windows |
|---|---|---|
| Keep OneDrive closed on purpose | `touch ~/.onedrive-watchdog-pause` | `ni $HOME\.onedrive-watchdog-pause` |
| Resume | `rm ~/.onedrive-watchdog-pause` | `del $HOME\.onedrive-watchdog-pause` |
| Log | `~/Library/Logs/OneDriveWatchdog.log` | `%LOCALAPPDATA%\OneDriveWatchdog\watchdog.log` |
| Uninstall | `curl -fsSL https://raw.githubusercontent.com/ali-han/onedrive-watchdog/main/macos/uninstall.sh \| zsh` | `windows\uninstall.cmd`, or the `uninstall.ps1` one-liner |

## How it works

| | macOS | Windows |
|---|---|---|
| Script | [`macos/watchdog.sh`](macos/watchdog.sh) (zsh) | [`windows/watchdog.ps1`](windows/watchdog.ps1) (Windows PowerShell 5.1+) |
| Started by | launchd LaunchAgent `com.local.onedrive-watchdog`, at login + every 60 s | Per-user Task Scheduler task *OneDrive Watchdog* at sign-in (fallback: `HKCU\…\Run`), loops every 60 s |
| Check | `pgrep -x OneDrive` | `OneDrive.exe` in the user's session |
| Restart | `open -g -j /Applications/OneDrive.app` | `OneDrive.exe /background`, skipped while OneDrive is updating |
| Files | `~/Library/Application Support/OneDriveWatchdog` | `%LOCALAPPDATA%\OneDriveWatchdog` |

Logs are trimmed automatically past 1 MB. Nothing is sent over the network after installation.

**Limits:** it catches OneDrive *quitting*, not OneDrive hanging while open. It treats the symptom; if you can find the trigger (often one specific file or folder), fix that too.

## Reset OneDrive (official)

Rebuilds OneDrive's local sync state. Microsoft says no files are lost, but a full re-sync follows.

- **Windows**: Win+R → `%localappdata%\Microsoft\OneDrive\onedrive.exe /reset`
  (or `"C:\Program Files\Microsoft OneDrive\onedrive.exe" /reset`, or the `Program Files (x86)` path)
- **macOS**: quit OneDrive, then run
  `"/Applications/OneDrive.app/Contents/Resources/ResetOneDriveAppStandalone.command"`
  (App Store version: `ResetOneDriveApp.command`)

Source: [Microsoft Support: Reset OneDrive](https://support.microsoft.com/en-us/office/reset-onedrive-34701e00-bf7b-42db-b960-84905399050c)

## Repository layout

```
macos/      zsh watchdog, launchd plist template, install/uninstall
windows/    PowerShell watchdog, install/uninstall (.ps1 + double-click .cmd)
docs/       the GitHub Pages website (plain HTML/CSS/JS, no build step)
.github/    CI (syntax checks + a real install/uninstall on Windows), issue templates
```

## Contributing

Bug reports, test results on new macOS/Windows versions, translations of the website and new features (Linux, Dropbox, Google Drive…) are all welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Support

If OneDrive Watchdog saved your files (or your afternoon), you can fuel the next fix:

<a href="https://buymeacoffee.com/alihan"><img src="docs/assets/cappuccino.svg" width="120" alt="A cappuccino"></a>

**[☕ Buy me a coffee](https://buymeacoffee.com/alihan)**

## Author

Made by **Ali Han** · [github.com/ali-han](https://github.com/ali-han). Questions or ideas? [Open an issue](https://github.com/ali-han/onedrive-watchdog/issues/new/choose).

## License

[MIT](LICENSE). Independent project, not affiliated with or endorsed by Microsoft. OneDrive is a trademark of Microsoft Corporation.
