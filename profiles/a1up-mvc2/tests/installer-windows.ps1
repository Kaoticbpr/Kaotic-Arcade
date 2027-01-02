# Runs the Windows installer from the packaged zip, as a player would, with the real downloads
# and a stand-in adb that records what it was asked to do. No cabinet needed. Used by GitHub.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
# Spaces and brackets on purpose: that is what a second download is called.
$work = Join-Path ([IO.Path]::GetTempPath()) 'cabinet test (1)'
if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
Expand-Archive -LiteralPath "$root\build\KaoticArcade-Cabinet.zip" -DestinationPath $work
$mod = "$work\KaoticArcade-Cabinet\mod-v2-mvc2"

function Fail($what) { Write-Host "::error::Windows installer: $what"; exit 1 }

& powershell -NoProfile -ExecutionPolicy Bypass -File "$mod\tools\get-files.ps1"
if ($LASTEXITCODE -ne 0) { Fail 'the downloads failed' }
foreach ($f in 'platform-tools\adb.exe', 'apk\RetroArch_aarch64.apk',
        'cores\fbneo_libretro_android.so', 'cores\flycast_libretro_android.so') {
    if (-not (Test-Path -LiteralPath "$mod\$f")) { Fail "$f was not downloaded" }
}
$sha = (Get-FileHash -LiteralPath "$mod\apk\RetroArch_aarch64.apk" -Algorithm SHA256).Hash
if ($sha -ne '7BD5D208DFE93CC8E2EA6C04608948CE1A045980F160A58CA2D0993AA20AD213') {
    Write-Host '::warning::RetroArch no longer matches the tested copy'
}

$fake = @'
using System; using System.IO;
class Adb { static int Main(string[] a) {
  var line = string.Join(" ", a);
  File.AppendAllText(Environment.GetEnvironmentVariable("ADBLOG"), line + "\r\n");
  if (line.EndsWith("devices")) { Console.WriteLine("List of devices attached\r\nFAKE123\tdevice"); return 0; }
  if (line.Contains("pm list packages com.arcade")) { Console.WriteLine("package:com.arcade"); return 0; }
  if (line.Contains("install")) { Console.WriteLine("Success"); }
  return 0; } }
'@
Remove-Item -LiteralPath "$mod\platform-tools\adb.exe" -Force
$exe = Join-Path ([IO.Path]::GetTempPath()) 'fake-adb.exe'
Add-Type -TypeDefinition $fake -OutputType ConsoleApplication -OutputAssembly $exe
Copy-Item $exe -Destination "$mod\platform-tools\adb.exe"

foreach ($f in 'roms\pacman.zip', 'roms\naomi.zip', 'roms\Disc Game.chd',
        'KaoticArcade\art\pacman.png', 'apk\Extra Thing.apk') {
    Set-Content -LiteralPath "$mod\$f" -Value 'test'
}

function Run($bat) {
    $env:ADBLOG = "$work\$bat.log"
    Set-Content -LiteralPath "$work\input.txt" -Value ("`r`n" * 20)
    Push-Location -LiteralPath $mod
    $out = cmd.exe /c ".\$bat < `"$work\input.txt`" 2>&1" | Out-String
    $code = $LASTEXITCODE
    Pop-Location
    Write-Host $out
    # The last lines, as one annotation, so a failure can be read on the run's front page.
    $tail = (($out -split "`n" | ForEach-Object { $_.TrimEnd() } | Where-Object { $_ }) |
        Select-Object -Last 25) -join '%0A'
    if ($code -ne 0) { Fail "$bat ended with code ${code}:%0A$tail" }
    return @{ out = $out; log = (Get-Content -LiteralPath $env:ADBLOG -Raw) }
}

function Want($run, $pattern, $what) {
    if ($run.log -notmatch $pattern) { Fail "$what (adb was never asked to)" }
}

$i = Run 'INSTALL.bat'
if ($i.out -notmatch 'INSTALLED') { Fail 'INSTALL.bat did not finish' }
Want $i 'install -r .*RetroArch_aarch64\.apk' 'install RetroArch'
Want $i 'install -r .*Frontend\.apk' 'install the menu'
Want $i 'install -r .*Extra Thing\.apk' 'install an extra apk'
Want $i 'pm grant com\.arcade\.frontend android\.permission\.READ_EXTERNAL_STORAGE' 'let the menu read games'
Want $i 'push .*fbneo_libretro_android\.so /data/local/tmp/cores/' 'copy the cores'
Want $i 'push .*Flycast\.opt' 'copy the emulator settings'
Want $i 'push --sync KaoticArcade /sdcard/' 'copy the KaoticArcade folder'
Want $i 'push --sync roms\\pacman\.zip /sdcard/roms/' 'copy a rom'
Want $i 'push --sync roms\\naomi\.zip /sdcard/RetroArch/system/' 'copy naomi.zip to system'
Want $i 'push --sync roms\\Disc Game\.chd /sdcard/KaoticArcade/games/dreamcast/' 'copy a disc'

$a = Run 'ADD-GAMES.bat'
if ($a.out -notmatch 'DONE') { Fail 'ADD-GAMES.bat did not finish' }
Want $a 'push --sync roms\\pacman\.zip /sdcard/roms/' 'ADD-GAMES copies a rom'
if ($a.log -match '(?m)^.* install ') { Fail 'ADD-GAMES must not install anything' }
Write-Host 'Windows installer: all checks passed'
