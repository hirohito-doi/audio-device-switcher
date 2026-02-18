@echo off
echo AudioDeviceCmdlets モジュールをインストールしています...
echo.
pwsh.exe -ExecutionPolicy Bypass -NoLogo -File "%~dp0install-module.ps1"
