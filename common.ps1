# Audio Device Switcher - Shared Library
#
# Dot-source this from any script in this folder:
#   . (Join-Path $PSScriptRoot 'common.ps1')
#
# Every function here THROWS on failure and prints nothing. Presentation is the
# caller's job: switch-audio-device.ps1 shows a MessageBox (it runs hidden),
# test-switch.ps1 and list-audio-devices.ps1 write to the console.

function Import-SwitcherConfig {
    <#
    .SYNOPSIS
        Loads config.ps1 and returns its settings as an object.
    .DESCRIPTION
        config.ps1 is dot-sourced inside this function, so $DeviceA / $DeviceB
        stay in function scope instead of leaking into the caller.
    #>
    param([Parameter(Mandatory)][string]$ScriptRoot)

    $configPath = Join-Path $ScriptRoot 'config.ps1'
    if (-not (Test-Path $configPath)) {
        throw 'config.ps1 not found. Copy config.example.ps1 to config.ps1 and edit it.'
    }

    . $configPath

    if ([string]::IsNullOrWhiteSpace($DeviceA) -or [string]::IsNullOrWhiteSpace($DeviceB)) {
        throw 'config.ps1 must set both $DeviceA and $DeviceB.'
    }

    [pscustomobject]@{
        DeviceA               = $DeviceA
        DeviceB               = $DeviceB
        # Default to showing errors when the setting is absent.
        ShowErrorNotification = if ($null -eq $ShowErrorNotification) { $true } else { [bool]$ShowErrorNotification }
    }
}

function Assert-AudioModule {
    <#
    .SYNOPSIS
        Imports AudioDeviceCmdlets, throwing a setup hint if it is missing.
    #>
    if (-not (Get-Module -ListAvailable -Name AudioDeviceCmdlets)) {
        throw 'AudioDeviceCmdlets module not installed. Run 1_install-module.bat first.'
    }
    Import-Module AudioDeviceCmdlets
}

function Find-PlaybackDevice {
    <#
    .SYNOPSIS
        Finds the first active playback device whose name matches a pattern.
    .DESCRIPTION
        Matching uses -like, so config.ps1 can use wildcards. This is what keeps
        the config working when Windows re-enumerates a device and prefixes an
        instance number: "Speakers (Headset)" becomes "Speakers (4- Headset)",
        and the pattern "Speakers (*Headset)" still matches both.

        Recording devices are excluded so a headset's microphone entry can never
        be picked as an output target.
    #>
    param([Parameter(Mandatory)][string]$Pattern)

    Get-AudioDevice -List |
        Where-Object { $_.Type -eq 'Playback' -and $_.Name -like $Pattern } |
        Select-Object -First 1
}

function Get-SwitchPlan {
    <#
    .SYNOPSIS
        Decides which device to switch to, without changing anything.
    .DESCRIPTION
        Current device matches A -> target B. Matches B (or neither) -> target A.
        Returned .Target is $null when nothing matches the chosen pattern;
        Invoke-SwitchPlan turns that into an error.
    #>
    param([Parameter(Mandatory)][psobject]$Config)

    $current = Get-AudioDevice -Playback

    if ($current.Name -like $Config.DeviceA) {
        $direction = 'A -> B'
        $pattern = $Config.DeviceB
    } elseif ($current.Name -like $Config.DeviceB) {
        $direction = 'B -> A'
        $pattern = $Config.DeviceA
    } else {
        $direction = 'Unknown -> A'
        $pattern = $Config.DeviceA
    }

    [pscustomobject]@{
        Current   = $current
        Direction = $direction
        Pattern   = $pattern
        Target    = Find-PlaybackDevice $pattern
    }
}

function Invoke-SwitchPlan {
    <#
    .SYNOPSIS
        Applies a plan from Get-SwitchPlan. Throws if its target was not found.
    #>
    param([Parameter(Mandatory)][psobject]$Plan)

    if ($null -eq $Plan.Target) {
        throw "No playback device matches: $($Plan.Pattern)"
    }
    Set-AudioDevice -ID $Plan.Target.ID | Out-Null
}
