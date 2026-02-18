@echo off
echo デスクトップショートカットを作成しています...
echo.
pwsh.exe -ExecutionPolicy Bypass -NoLogo -File "%~dp0create-desktop-shortcut.ps1"
