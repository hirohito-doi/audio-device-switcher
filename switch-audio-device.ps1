# Audio Device Switcher
# Configuration is loaded from config.ps1

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$configPath = Join-Path $scriptDir "config.ps1"

if (-not (Test-Path $configPath)) {
    Add-Type -AssemblyName System.Windows.Forms
    [System.Windows.Forms.MessageBox]::Show("config.ps1 not found. Please copy config.example.ps1 to config.ps1 and edit it.", "Error", 0, 16)
    exit 1
}

. $configPath

if (-not (Get-Module -ListAvailable -Name AudioDeviceCmdlets)) {
    Add-Type -AssemblyName System.Windows.Forms
    [System.Windows.Forms.MessageBox]::Show("AudioDeviceCmdlets module not installed. Run install-module.ps1", "Error", 0, 16)
    exit 1
}

Import-Module AudioDeviceCmdlets

try {
    $current = Get-AudioDevice -Playback
    
    if ($current.Name -eq $DeviceA) {
        $target = Get-AudioDevice -List | Where-Object { $_.Name -eq $DeviceB } | Select-Object -First 1
    } elseif ($current.Name -eq $DeviceB) {
        $target = Get-AudioDevice -List | Where-Object { $_.Name -eq $DeviceA } | Select-Object -First 1
    } else {
        $target = Get-AudioDevice -List | Where-Object { $_.Name -eq $DeviceA } | Select-Object -First 1
    }
    
    if ($null -eq $target) { throw "Device not found" }
    Set-AudioDevice -ID $target.ID
    exit 0
    
} catch {
    if ($ShowErrorNotification) {
        Add-Type -AssemblyName System.Windows.Forms
        [System.Windows.Forms.MessageBox]::Show("Failed to switch: $_", "Error", 0, 16)
    }
    exit 1
}
