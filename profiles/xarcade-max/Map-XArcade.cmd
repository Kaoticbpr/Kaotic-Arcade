@echo off
rem KaoticBPR X-Arcade mapper - Windows. Double-click to run once. Options: -DryRun  -Undo  -Only vpx,retroarch,mame,esde,steam
title X-Arcade mapper
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem -LiteralPath '%~dp0' -Recurse -File | Unblock-File"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0map-xarcade.ps1" %*
pause
