@echo off
rem Copies the player's games and pictures to the cabinet. Used by INSTALL.bat and ADD-GAMES.bat.
rem   copy-content.bat SERIAL
cd /d "%~dp0.."
set ADBX="%CD%\platform-tools\adb.exe" -s %1
set "FAILED="

%ADBX% shell mkdir -p /sdcard/roms /sdcard/RetroArch/system >nul 2>&1
for %%D in (games/arcade games/naomi games/dreamcast games/mame art/home controls bios) do %ADBX% shell mkdir -p /sdcard/KaoticArcade/%%D >nul 2>&1

if not exist "KaoticArcade" goto ROMS
echo        your KaoticArcade folder (only new and changed files)...
%ADBX% push --sync "KaoticArcade" /sdcard/
if errorlevel 1 set "FAILED=1"

:ROMS
rem naomi.zip goes to BOTH places: Flycast looks for the NAOMI BIOS next to the games.
for %%F in (roms\*.zip roms\*.7z) do (
    echo        %%~nxF
    if /I "%%~nxF"=="naomi.zip" (
        %ADBX% push --sync "%%F" /sdcard/RetroArch/system/ >nul
        %ADBX% push --sync "%%F" /sdcard/roms/ >nul
    ) else if /I "%%~nxF"=="neogeo.zip" (
        %ADBX% push --sync "%%F" /sdcard/RetroArch/system/ >nul
        %ADBX% push --sync "%%F" /sdcard/roms/ >nul
    ) else (
        %ADBX% push --sync "%%F" /sdcard/roms/ >nul
    )
    if errorlevel 1 set "FAILED=1"
)
rem Dreamcast discs dropped in the roms folder go where the menu looks for them.
for %%F in (roms\*.chd roms\*.cdi) do (
    echo        %%~nxF
    %ADBX% push --sync "%%F" /sdcard/KaoticArcade/games/dreamcast/ >nul
    if errorlevel 1 set "FAILED=1"
)

if not defined FAILED exit /b 0
echo(
echo   SOME FILES DID NOT COPY. The usual reason is that the cabinet is
echo   full: it only has a few gigabytes free. Put large games on a
echo   microSD card instead - see ADD-YOUR-OWN-GAMES.
exit /b 1
