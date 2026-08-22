# Audio Device Switcher Test (Debug Mode)
#
# Runs exactly the same switching logic as switch-audio-device.ps1, but prints
# every step -- including which device each config pattern actually matched.

. (Join-Path $PSScriptRoot 'common.ps1')

Write-Host '=== Audio Device Switcher Test ===' -ForegroundColor Cyan
Write-Host ''

try {
    $config = Import-SwitcherConfig -ScriptRoot $PSScriptRoot
    Assert-AudioModule

    Write-Host '[Config Patterns]' -ForegroundColor Yellow
    foreach ($slot in 'A', 'B') {
        $pattern = $config."Device$slot"
        $match = Find-PlaybackDevice $pattern
        if ($match) {
            Write-Host "  $slot  $pattern" -ForegroundColor Gray
            Write-Host "     -> $($match.Name)" -ForegroundColor Green
        } else {
            Write-Host "  $slot  $pattern" -ForegroundColor Gray
            Write-Host '     -> (no match)' -ForegroundColor Red
            Write-Host '        Run 2_list-audio-devices.bat and update config.ps1.' -ForegroundColor Red
        }
    }
    Write-Host ''

    $plan = Get-SwitchPlan $config

    Write-Host '[Before Switch]' -ForegroundColor Yellow
    Write-Host "  Current: $($plan.Current.Name)" -ForegroundColor Green
    Write-Host ''

    Write-Host "Switching ($($plan.Direction))..." -ForegroundColor Yellow
    Invoke-SwitchPlan $plan
    Start-Sleep -Milliseconds 500

    Write-Host ''
    Write-Host '[After Switch]' -ForegroundColor Yellow
    Write-Host "  Current: $((Get-AudioDevice -Playback).Name)" -ForegroundColor Green
    Write-Host ''
    Write-Host '[OK] Switch successful!' -ForegroundColor Green

} catch {
    Write-Host ''
    Write-Host "[ERROR] $_" -ForegroundColor Red
}

Write-Host ''
Read-Host 'Press Enter'
