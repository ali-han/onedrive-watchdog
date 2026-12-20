# Contributing to OneDrive Watchdog

Thanks for helping! This project is deliberately small: a few readable scripts and a one-page website. Contributions that keep it that way are the easiest to merge.

## Ways to help

- **Report whether it works for you.** Open an issue with your OS version, OneDrive version and what happened. "Works on Windows 11 24H2" is a useful report too.
- **Report a bug.** Use the bug template and include the last lines of the log:
  - macOS: `tail -n 30 ~/Library/Logs/OneDriveWatchdog.log`
  - Windows: `Get-Content $env:LOCALAPPDATA\OneDriveWatchdog\watchdog.log -Tail 30`
- **Improve the website** in `docs/` (plain HTML, CSS and JavaScript, no build step).
- **Add a platform or app** (Linux, Dropbox, Google Drive…). Please open an issue first so we can agree on the shape.

## Ground rules for code

1. **No dependencies.** macOS uses zsh and built-in tools; Windows uses Windows PowerShell 5.1 (preinstalled on Windows 10/11).
2. **No admin rights.** Everything installs per user.
3. **Never touch the user's files** and never send anything over the network after installation.
4. **Keep the scripts readable.** People are asked to read them before running them.
5. **ASCII only in `.ps1` files** (Windows PowerShell 5.1 misreads UTF-8 without BOM).
6. Keep the install one-liners in `README.md`, `docs/index.html` and `docs/llms.txt` in sync when you change paths.

## Testing your change

**macOS**

```sh
zsh -n macos/*.sh                     # syntax check
zsh macos/install.sh                  # install from your checkout
osascript -e 'quit app "OneDrive"'    # simulate a quit
sleep 75; pgrep -x OneDrive && tail -n 3 ~/Library/Logs/OneDriveWatchdog.log
zsh macos/uninstall.sh
```

**Windows** (PowerShell)

```powershell
.\windows\install.ps1
Stop-Process -Name OneDrive           # simulate a quit
Start-Sleep 90; Get-Process OneDrive; Get-Content $env:LOCALAPPDATA\OneDriveWatchdog\watchdog.log -Tail 3
.\windows\uninstall.ps1
```

**Website**

```sh
cd docs && python3 -m http.server 8000   # then open http://localhost:8000
```

CI runs syntax checks, PSScriptAnalyzer, and a real install/uninstall on a Windows runner for every pull request.

## Pull requests

- One topic per pull request, with a short description of what you tested and on which OS.
- Be kind. See the [Code of Conduct](CODE_OF_CONDUCT.md).
