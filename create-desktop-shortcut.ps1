# Create Desktop Shortcut

Write-Host "=== Create Desktop Shortcut ===" -ForegroundColor Cyan
Write-Host ""

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$targetScript = Join-Path $scriptDir "switch-audio-device.ps1"
$desktop = [Environment]::GetFolderPath("Desktop")
$shortcutPath = Join-Path $desktop "Switch Audio.lnk"

if (-not (Test-Path $targetScript)) {
    Write-Host "[ERROR] switch-audio-device.ps1 not found" -ForegroundColor Red
    Read-Host "Press Enter"
    exit 1
}

$WshShell = New-Object -ComObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut($shortcutPath)
$Shortcut.TargetPath = "pwsh.exe"
$Shortcut.Arguments = "-ExecutionPolicy Bypass -WindowStyle Hidden -File `"$targetScript`""
$Shortcut.WorkingDirectory = $scriptDir
$Shortcut.Description = "Switch audio output device"
$Shortcut.WindowStyle = 7
$Shortcut.Save()

Write-Host "[OK] Shortcut created!" -ForegroundColor Green
Write-Host ""
Write-Host "Location: $shortcutPath"
Write-Host ""
Write-Host "Note: Edit device names in switch-audio-device.ps1 before first use"
Write-Host ""
Read-Host "Press Enter"
