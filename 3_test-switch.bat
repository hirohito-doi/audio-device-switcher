@echo off
echo 音声デバイス切り替えをテストしています...
echo.
pwsh.exe -ExecutionPolicy Bypass -NoLogo -File "%~dp0test-switch.ps1"
