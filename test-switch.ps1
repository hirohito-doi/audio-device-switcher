# Audio Device Switcher Test (Debug Mode)

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$configPath = Join-Path $scriptDir "config.ps1"

if (-not (Test-Path $configPath)) {
    Write-Host "[ERROR] config.ps1 not found" -ForegroundColor Red
    Write-Host "Please copy config.example.ps1 to config.ps1 and edit it."
    Read-Host "Press Enter"
    exit 1
}

. $configPath

Write-Host "=== Audio Device Switcher Test ===" -ForegroundColor Cyan
Write-Host ""

if (-not (Get-Module -ListAvailable -Name AudioDeviceCmdlets)) {
    Write-Host "[ERROR] AudioDeviceCmdlets module not installed" -ForegroundColor Red
    Write-Host "Run install-module.ps1 first"
    Read-Host "Press Enter"
    exit 1
}

Import-Module AudioDeviceCmdlets

Write-Host "Configuration:"
Write-Host "  Device A: $DeviceA"
Write-Host "  Device B: $DeviceB"
Write-Host ""

Write-Host "[Before Switch]" -ForegroundColor Yellow
$current = Get-AudioDevice -Playback
Write-Host "  Current: $($current.Name)" -ForegroundColor Green
Write-Host ""

Write-Host "Switching..." -ForegroundColor Yellow

try {
    if ($current.Name -eq $DeviceA) {
        Write-Host "  A -> B"
        $target = Get-AudioDevice -List | Where-Object { $_.Name -eq $DeviceB } | Select-Object -First 1
    } elseif ($current.Name -eq $DeviceB) {
        Write-Host "  B -> A"
        $target = Get-AudioDevice -List | Where-Object { $_.Name -eq $DeviceA } | Select-Object -First 1
    } else {
        Write-Host "  Unknown -> A"
        $target = Get-AudioDevice -List | Where-Object { $_.Name -eq $DeviceA } | Select-Object -First 1
    }
    
    if ($null -eq $target) { throw "Device not found" }
    Set-AudioDevice -ID $target.ID
    
    Write-Host ""
    Write-Host "[OK] Switch successful!" -ForegroundColor Green
    Write-Host ""
    
    Start-Sleep -Milliseconds 500
    Write-Host "[After Switch]" -ForegroundColor Yellow
    $new = Get-AudioDevice -Playback
    Write-Host "  Current: $($new.Name)" -ForegroundColor Green
    
} catch {
    Write-Host ""
    Write-Host "[ERROR] Failed: $_" -ForegroundColor Red
}

Write-Host ""
Read-Host "Press Enter"
