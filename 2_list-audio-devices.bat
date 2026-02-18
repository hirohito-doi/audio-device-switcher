@echo off
echo 音声デバイス一覧を表示しています...
echo.
pwsh.exe -ExecutionPolicy Bypass -NoLogo -File "%~dp0list-audio-devices.ps1"
