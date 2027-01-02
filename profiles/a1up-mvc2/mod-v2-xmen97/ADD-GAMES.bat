@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"
title Add games and pictures to the cabinet
color 0B
echo(
echo  ==================================================================
echo    ADD GAMES AND PICTURES
echo  ==================================================================
echo(
echo   Copies to the cabinet:
echo     the  KaoticArcade  folder  (games, art, control screens, music)
echo     the  roms  folder          (arcade .zip, Dreamcast .chd/.cdi)
echo(
echo   Put your files in, connect the cable, then carry on.
echo   USB debugging must be on, as when you installed.
echo(
pause
echo(
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\get-files.ps1" -AdbOnly
if errorlevel 1 goto FAIL
set "ADB=%~dp0platform-tools\adb.exe"
"%ADB%" start-server >nul 2>&1
set "SERIAL="
for /f "usebackq skip=1 tokens=1,2" %%A in (`"%ADB%" devices`) do (
    if /I "%%B"=="device" set "SERIAL=%%A"
)
if not defined SERIAL (
    echo   No cabinet found. Check the data cable, and answer
    echo   "Allow USB debugging?" on the cabinet screen. Then try again.
    goto FAIL
)
call "%~dp0tools\copy-content.bat" !SERIAL!
if errorlevel 1 goto FAIL
echo(
echo   DONE. On the cabinet, open EXTRA GAMES.
echo(
pause
exit /b 0

:FAIL
echo(
pause
exit /b 1
