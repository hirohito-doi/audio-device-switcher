# Audio Device Switcher - Configuration Example
# Copy this file to config.ps1 and edit the device names
#
# To find your device names:
# 1. Run: 2_list-audio-devices.bat
# 2. Copy the device names from the output
# 3. Paste them below
#
# Names are matched with PowerShell's -like operator, so "*" wildcards work.
# Recommended for USB devices: Windows prepends an instance number such as
# "4- " after a reconnect or driver reinstall, which breaks an exact name.
# Writing "Speakers (*USB Headset)" keeps matching across those renames.

# Device A name (example: "Speakers (*Realtek Audio)" or "HDMI Output")
$DeviceA = "YOUR_DEVICE_A_NAME_HERE"

# Device B name (example: "Headphones (*USB Audio)" or "Monitor Speakers")
$DeviceB = "YOUR_DEVICE_B_NAME_HERE"

# Show error notifications when device switch fails (true/false)
$ShowErrorNotification = $true
