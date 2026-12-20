# OneDrive Watchdog for Windows - installer (also updates an existing install).
# No administrator rights needed. Installs for the current user only.
#
# One line (Win+R or PowerShell):
#   powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/ali-han/onedrive-watchdog/main/windows/install.ps1 | iex"
# From a downloaded copy of the repo: double-click windows\install.cmd

$ErrorActionPreference = 'Stop'
$Raw      = 'https://raw.githubusercontent.com/ali-han/onedrive-watchdog/main/windows'
$Dir      = Join-Path $env:LOCALAPPDATA 'OneDriveWatchdog'
$Script   = Join-Path $Dir 'watchdog.ps1'
$TaskName = 'OneDrive Watchdog'
$RunKey   = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$PsArgs   = "-NoProfile -NonInteractive -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$Script`""

New-Item -ItemType Directory -Force -Path $Dir | Out-Null

# Stop a running watchdog (update case).
Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue | Stop-ScheduledTask -ErrorAction SilentlyContinue
Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -like '*OneDriveWatchdog\watchdog.ps1*' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }

# Copy watchdog.ps1 from next to this file, or download it (irm | iex case).
$local = if ($PSScriptRoot) { Join-Path $PSScriptRoot 'watchdog.ps1' } else { $null }
if ($local -and (Test-Path $local)) {
    Copy-Item $local $Script -Force
} else {
    Write-Host 'Downloading watchdog.ps1...'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest "$Raw/watchdog.ps1" -OutFile $Script -UseBasicParsing
}
Unblock-File $Script -ErrorAction SilentlyContinue

# Start at every logon: Task Scheduler first, the per-user Run key as a fallback.
$user = "$env:USERDOMAIN\$env:USERNAME"
$how = $null
try {
    $action    = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $PsArgs
    $trigger   = New-ScheduledTaskTrigger -AtLogOn -User $user
    $principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Limited
    $settings  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
                   -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew `
                   -RestartCount 999 -RestartInterval (New-TimeSpan -Minutes 1)
    Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Principal $principal `
        -Settings $settings -Description 'Reopens OneDrive when it quits. https://github.com/ali-han/onedrive-watchdog' `
        -Force | Out-Null
    Remove-ItemProperty -Path $RunKey -Name $TaskName -ErrorAction SilentlyContinue
    Start-ScheduledTask -TaskName $TaskName
    $how = 'Task Scheduler task "OneDrive Watchdog"'
} catch {
    Set-ItemProperty -Path $RunKey -Name $TaskName -Value "powershell.exe $PsArgs"
    Start-Process powershell.exe -ArgumentList $PsArgs -WindowStyle Hidden
    $how = 'startup entry (HKCU Run)'
}

if (-not (Test-Path (Join-Path $env:LOCALAPPDATA 'Microsoft\OneDrive\OneDrive.exe')) -and
    -not (Test-Path (Join-Path $env:ProgramFiles 'Microsoft OneDrive\OneDrive.exe')) -and
    -not (Test-Path (Join-Path ${env:ProgramFiles(x86)} 'Microsoft OneDrive\OneDrive.exe'))) {
    Write-Host 'Note: OneDrive.exe was not found. The watchdog will start working once OneDrive is installed.'
}

Write-Host ''
Write-Host "OneDrive Watchdog installed ($how). It checks OneDrive every 60 seconds."
Write-Host "Log:       $Dir\watchdog.log"
Write-Host "Pause:     create the file $env:USERPROFILE\.onedrive-watchdog-pause (delete it to resume)"
Write-Host "Uninstall: powershell -ExecutionPolicy Bypass -c `"irm $Raw/uninstall.ps1 | iex`""
