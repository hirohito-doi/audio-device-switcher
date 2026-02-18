# Install AudioDeviceCmdlets Module

Write-Host '=== AudioDeviceCmdlets Module Installation ===' -ForegroundColor Cyan
Write-Host ''

if (Get-Module -ListAvailable -Name AudioDeviceCmdlets) {
    Write-Host 'AudioDeviceCmdlets module is already installed.' -ForegroundColor Green
    Write-Host ''
    Write-Host 'Press Enter to exit...'
    Read-Host
    exit 0
}

Write-Host 'Installing AudioDeviceCmdlets module...' -ForegroundColor Yellow
Write-Host ''

try {
    Install-Module -Name AudioDeviceCmdlets -Scope CurrentUser -Force -AllowClobber
    Write-Host ''
    Write-Host '[OK] Installation successful!' -ForegroundColor Green
    Write-Host ''
} catch {
    Write-Host ''
    Write-Host '[ERROR] Installation failed:' $_ -ForegroundColor Red
    Write-Host ''
}

Write-Host 'Press Enter to exit...'
Read-Host