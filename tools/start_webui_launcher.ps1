<#
.SYNOPSIS
    启动 GPT-SoVITS WebUI（使用仓库内的 runtime\python.exe），并把 PID 与日志写到桌面。

USAGE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\start_webui_launcher.ps1 -Repo "F:\path\to\repo" -Version v2

#>

param(
    [string]$Repo = "",
    [string]$Version = "v2",
    [int]$ServerPort = 9874,
    [string]$PIDFile = "$env:USERPROFILE\Desktop\webui.pid",
    [string]$LogFile = "$env:USERPROFILE\Desktop\webui.log"
)

try {
    if (-not $Repo -or -not (Test-Path $Repo)) {
        # default to repo parent of this script (tools\..)
        $Repo = (Resolve-Path -Path (Join-Path $PSScriptRoot "..")).Path
    } else {
        $Repo = (Resolve-Path -Path $Repo).Path
    }
} catch {
    Write-Error "无法解析仓库路径: $_"
    exit 1
}

$Python = Join-Path $Repo "runtime\python.exe"
if (-not (Test-Path $Python)) {
    Write-Error "runtime python not found at $Python"
    exit 1
}

# ensure pid/log directories
$pidDir = Split-Path -Parent $PIDFile
if (-not (Test-Path $pidDir)) { New-Item -Path $pidDir -ItemType Directory -Force | Out-Null }
$logDir = Split-Path -Parent $LogFile
if (-not (Test-Path $logDir)) { New-Item -Path $logDir -ItemType Directory -Force | Out-Null }

Write-Host "Starting WebUI using: $Python" -ForegroundColor Green
Write-Host "Repo: $Repo" -ForegroundColor Green
Write-Host "Version: $Version" -ForegroundColor Green
Write-Host "PID file: $PIDFile" -ForegroundColor Green
Write-Host "Log file: $LogFile" -ForegroundColor Green

# Try to start python and redirect output (supports PS 6+). Avoid using the same file for stdout/stderr.
try {
    $errFile = "$($LogFile).err"
    $p = Start-Process -FilePath $Python -ArgumentList @('-u','webui.py',$Version) -WorkingDirectory $Repo -RedirectStandardOutput $LogFile -RedirectStandardError $errFile -PassThru
} catch {
    Write-Host "Start-Process with redirection failed, falling back to cmd.exe redirection" -ForegroundColor Yellow
    $cmd = "`"$Python`" -u webui.py $Version 1> `"$LogFile`" 2> `"$errFile`""
    $p = Start-Process -FilePath "cmd.exe" -ArgumentList "/c", $cmd -WorkingDirectory $Repo -PassThru
}

Start-Sleep -Milliseconds 500

# Try to find the actual process that is listening on the server port (may differ from $p.Id)
$pidToWrite = $null
$maxAttempts = 10
for ($i = 0; $i -lt $maxAttempts; $i++) {
    try {
        $lines = netstat -ano | Select-String -Pattern ":$ServerPort\b"
    } catch {
        $lines = @()
    }
    if ($lines -and $lines.Count -gt 0) {
        # prefer LISTENING entries
        $listen = $lines | Where-Object { $_.Line -match 'LISTENING' } | Select-Object -First 1
        if (-not $listen) { $listen = $lines | Select-Object -First 1 }
        if ($listen) {
            $parts = ($listen.Line -split '\s+') | Where-Object { $_ -ne '' }
            $pidCandidate = $parts[-1]
            if ($pidCandidate -and $pidCandidate -match '^[0-9]+$') {
                $pidToWrite = [int]$pidCandidate
                break
            }
        }
    }
    Start-Sleep -Milliseconds 300
}

if (-not $pidToWrite -and $p -ne $null) {
    $pidToWrite = $p.Id
}

try {
    if ($pidToWrite) {
        $pidToWrite | Out-File -FilePath $PIDFile -Encoding ascii
        Write-Host "Started (listening PID) $pidToWrite -> $PIDFile" -ForegroundColor Green
    } else {
        Write-Host "No listening PID found; falling back to process id $($p.Id)" -ForegroundColor Yellow
        $p.Id | Out-File -FilePath $PIDFile -Encoding ascii
    }
    Write-Host "Check logs: $LogFile" -ForegroundColor Green
} catch {
    Write-Error "Failed to write PID file: $_"
    exit 2
}

exit 0
