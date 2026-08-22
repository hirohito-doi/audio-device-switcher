# Create Desktop Shortcut

Write-Host "=== Create Desktop Shortcut ===" -ForegroundColor Cyan
Write-Host ""

$scriptDir = $PSScriptRoot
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

if (-not (Test-Path (Join-Path $scriptDir "config.ps1"))) {
    Write-Host "Note: config.ps1 does not exist yet." -ForegroundColor Yellow
    Write-Host "      Copy config.example.ps1 to config.ps1 and set your device names" -ForegroundColor Yellow
    Write-Host "      before using the shortcut." -ForegroundColor Yellow
    Write-Host ""
}
Read-Host "Press Enter"
