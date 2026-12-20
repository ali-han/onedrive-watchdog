# OneDrive Watchdog for Windows - uninstaller. Does not touch OneDrive or your files.
#   powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/ali-han/onedrive-watchdog/main/windows/uninstall.ps1 | iex"

$TaskName = 'OneDrive Watchdog'
$Dir      = Join-Path $env:LOCALAPPDATA 'OneDriveWatchdog'

Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue | Stop-ScheduledTask -ErrorAction SilentlyContinue
Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name $TaskName -ErrorAction SilentlyContinue
Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -like '*OneDriveWatchdog\watchdog.ps1*' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
Remove-Item (Join-Path $Dir 'watchdog.ps1') -Force -ErrorAction SilentlyContinue
Remove-Item (Join-Path $env:USERPROFILE '.onedrive-watchdog-pause') -Force -ErrorAction SilentlyContinue

Write-Host "OneDrive Watchdog removed. (The log was kept: $Dir\watchdog.log)"
