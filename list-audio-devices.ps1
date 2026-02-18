# List Audio Output Devices

Write-Host '=== Audio Output Devices ===' -ForegroundColor Cyan
Write-Host ''

if (-not (Get-Module -ListAvailable -Name AudioDeviceCmdlets)) {
    Write-Host 'AudioDeviceCmdlets module is not installed.' -ForegroundColor Yellow
    Write-Host ''
    Write-Host 'Please run: install-module.ps1'
    Write-Host ''
    Write-Host 'Press Enter to exit...'
    Read-Host
    exit 1
}

Import-Module AudioDeviceCmdlets

$devices = Get-AudioDevice -List
$index = 1

foreach ($device in $devices) {
    Write-Host "Device #$index" -ForegroundColor Yellow
    Write-Host "  Name: $($device.Name)"
    Write-Host "  ID: $($device.ID)"
    Write-Host ''
    $index++
}

Write-Host '--- Current Default Playback Device ---' -ForegroundColor Green
$current = Get-AudioDevice -Playback
Write-Host "  Name: $($current.Name)"
Write-Host "  ID: $($current.ID)"
Write-Host ''

Write-Host 'Press Enter to exit...'
Read-Host