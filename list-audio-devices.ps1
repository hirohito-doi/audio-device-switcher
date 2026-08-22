# List Audio Devices
#
# Prints every device so you can copy a name into config.ps1.
# Only Playback devices are valid values for $DeviceA / $DeviceB.

. (Join-Path $PSScriptRoot 'common.ps1')

Write-Host '=== Audio Devices ===' -ForegroundColor Cyan
Write-Host ''

try {
    Assert-AudioModule
} catch {
    Write-Host "[ERROR] $_" -ForegroundColor Red
    Write-Host ''
    Read-Host 'Press Enter'
    exit 1
}

$devices = Get-AudioDevice -List

foreach ($type in 'Playback', 'Recording') {
    Write-Host "--- $type ---" -ForegroundColor Cyan

    foreach ($device in $devices | Where-Object { $_.Type -eq $type }) {
        if ($device.Default) {
            Write-Host "  $($device.Name)  [DEFAULT]" -ForegroundColor Green
        } else {
            Write-Host "  $($device.Name)"
        }
        Write-Host "      ID: $($device.ID)" -ForegroundColor DarkGray
    }

    Write-Host ''
}

Write-Host 'Copy a Playback device name into config.ps1.' -ForegroundColor Yellow
Write-Host ''
Write-Host 'Tip: names are matched with -like, so wildcards work. If a name carries' -ForegroundColor Yellow
Write-Host 'an instance prefix such as "4- " (Windows adds one after a USB device is' -ForegroundColor Yellow
Write-Host 'reconnected), replace it with * so the config survives the next rename:' -ForegroundColor Yellow
Write-Host ''
Write-Host '    "Speakers (4- My Headset)"  ->  "Speakers (*My Headset)"' -ForegroundColor Gray
Write-Host ''
Read-Host 'Press Enter'
