# OneDrive Watchdog for Windows
# Runs hidden in the background (started at logon by install.ps1). Every 60 seconds it
# checks that OneDrive.exe is running in this user's session; if not, it reopens it
# with /background (no window), shows a notification and writes a log line.

$Interval = 60
$Dir      = Join-Path $env:LOCALAPPDATA 'OneDriveWatchdog'
$Log      = Join-Path $Dir 'watchdog.log'
$Pause    = Join-Path $env:USERPROFILE '.onedrive-watchdog-pause'

New-Item -ItemType Directory -Force -Path $Dir | Out-Null

# Only one watchdog per user session.
$created = $false
$mutex = New-Object System.Threading.Mutex($true, 'Local\OneDriveWatchdog', [ref]$created)
if (-not $created) { exit 0 }

function Write-Log([string]$msg) {
    if ((Test-Path $Log) -and ((Get-Item $Log).Length -gt 1MB)) {
        $tail = Get-Content $Log -Tail 500
        Set-Content -Path $Log -Value $tail
    }
    Add-Content -Path $Log -Value ("{0}  {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $msg)
}

function Find-OneDrive {
    $candidates = @(
        (Join-Path $env:LOCALAPPDATA 'Microsoft\OneDrive\OneDrive.exe'),
        (Join-Path $env:ProgramFiles 'Microsoft OneDrive\OneDrive.exe'),
        (Join-Path ${env:ProgramFiles(x86)} 'Microsoft OneDrive\OneDrive.exe')
    )
    foreach ($c in $candidates) { if ($c -and (Test-Path $c)) { return $c } }
    return $null
}

function Show-Notice([string]$text) {
    try {
        Add-Type -AssemblyName System.Windows.Forms, System.Drawing
        $n = New-Object System.Windows.Forms.NotifyIcon
        $n.Icon = [System.Drawing.SystemIcons]::Information
        $n.BalloonTipTitle = 'OneDrive Watchdog'
        $n.BalloonTipText = $text
        $n.Visible = $true
        $n.ShowBalloonTip(8000)
        Start-Sleep -Seconds 8
        $n.Dispose()
    } catch { }
}

$session = (Get-Process -Id $PID).SessionId

function Test-OneDriveRunning {
    $p = Get-Process -Name 'OneDrive' -ErrorAction SilentlyContinue |
         Where-Object { $_.SessionId -eq $session }
    return [bool]$p
}

function Test-Updating {
    # OneDrive restarts itself during updates; do not interfere.
    $p = Get-Process -Name 'OneDriveSetup', 'OneDriveStandaloneUpdater' -ErrorAction SilentlyContinue
    return [bool]$p
}

Write-Log "Watchdog started (pid $PID)"
$lastSeen = $null

while ($true) {
    # Sleep first: right after logon, give OneDrive time to start on its own.
    Start-Sleep -Seconds $Interval
    try {
        if (Test-Path $Pause) { continue }          # the user stopped OneDrive on purpose
        $exe = Find-OneDrive
        if (-not $exe) { continue }                 # OneDrive is not installed
        if (Test-OneDriveRunning) { $lastSeen = Get-Date; continue }
        if (Test-Updating) { continue }

        $ago = ''
        if ($lastSeen) { $ago = " (last seen running {0:N0} s ago)" -f ((Get-Date) - $lastSeen).TotalSeconds }
        Write-Log "OneDrive is not running$ago -> reopening"

        Start-Process -FilePath $exe -ArgumentList '/background'
        Start-Sleep -Seconds 15
        if (Test-OneDriveRunning) {
            Write-Log 'OneDrive reopened'
            Show-Notice 'OneDrive had quit and was reopened.'
        } else {
            Write-Log 'WARNING: OneDrive could not be reopened'
            Show-Notice 'OneDrive could not be reopened. Please check it.'
        }
    } catch {
        Write-Log "ERROR: $($_.Exception.Message)"
    }
}
