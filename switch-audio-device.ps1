# Audio Device Switcher
#
# Toggles the default playback device between the two devices in config.ps1.
# Runs silently: nothing is shown unless the switch fails.

. (Join-Path $PSScriptRoot 'common.ps1')

# Assume errors are worth showing until config.ps1 says otherwise -- a failure
# while loading the config itself must still be visible.
$notify = $true

try {
    $config = Import-SwitcherConfig -ScriptRoot $PSScriptRoot
    $notify = $config.ShowErrorNotification

    Assert-AudioModule
    Invoke-SwitchPlan (Get-SwitchPlan $config)
    exit 0

} catch {
    if ($notify) {
        Add-Type -AssemblyName System.Windows.Forms
        [System.Windows.Forms.MessageBox]::Show("Failed to switch:`n`n$_", 'Audio Device Switcher', 0, 16) | Out-Null
    }
    exit 1
}
