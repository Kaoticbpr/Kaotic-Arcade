<#
KaoticBPR X-Arcade mapper - Windows.  (Linux / SteamOS / Bazzite / macOS: map-xarcade.sh)
Same job and same payload as map_xarcade.py: Visual Pinball X, RetroArch (ES-DE games), ES-DE, Steam layouts.
Run once by double-clicking Map-XArcade.cmd. Safe to run again.

  Map-XArcade.cmd                      map everything that is installed
  Map-XArcade.cmd -DryRun              show what would change, change nothing
  Map-XArcade.cmd -Only vpx,retroarch  only these parts (vpx, retroarch, esde, steam)
  Map-XArcade.cmd -Undo                put back the files from the last run
  Overrides: -VpxIni PATH  -VpxDevice UID  -RetroArchDir PATH  -EsdeDir PATH

Run it again only after an X-Arcade firmware update, reinstalling VPX/RetroArch, or a newer kit.
Every file it changes is first copied to %USERPROFILE%\xarcade-map-backup\<date-time>\ .
#>
param([switch]$DryRun, [switch]$Undo, [string]$Only = 'vpx,retroarch,esde,steam',
      [string]$VpxIni, [string]$VpxDevice, [string]$RetroArchDir, [string]$EsdeDir)
$ErrorActionPreference = 'Stop'
$Kit = $PSScriptRoot; $Payload = Join-Path $Kit 'payload'; $OS = 'windows'
$Backups = Join-Path $env:USERPROFILE 'xarcade-map-backup'
$Utf8 = New-Object System.Text.UTF8Encoding($false)
$Map = Get-Content -LiteralPath (Join-Path $Payload 'mapping.json') -Raw | ConvertFrom-Json

function Say($m)  { Write-Host "`n== $m" -ForegroundColor Cyan }
function Ok($m)   { Write-Host "   OK $m" -ForegroundColor Green }
function Warn($m) { Write-Host "   !  $m" -ForegroundColor Yellow }
function Info($m) { Write-Host "      $m" }
function First($paths) { foreach ($p in $paths) { if ($p -and (Test-Path -LiteralPath $p)) { return $p } }; $null }

# ------------------------------------------------------------------ backup / undo
$Script:Files = [ordered]@{}
$Script:RunDir = Join-Path $Backups (Get-Date -Format 'yyyy-MM-dd_HHmmss')
function BackupName($path) { Join-Path (Join-Path $Script:RunDir 'files') ($path -replace ':', '') }
function Keep($path) {
    if ($Script:Files.Contains($path)) { return }
    $exists = Test-Path -LiteralPath $path; $Script:Files[$path] = $exists
    if ($exists -and -not $DryRun) {
        $dst = BackupName $path; New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
        Copy-Item -LiteralPath $path $dst -Force
    }
}
function Write-Changed($path, [string]$text) {
    if ((Test-Path -LiteralPath $path) -and ([IO.File]::ReadAllText($path) -ceq $text)) { return $false }
    Keep $path
    if (-not $DryRun) { New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null; [IO.File]::WriteAllText($path, $text, $Utf8) }
    $true
}
function Copy-Changed($src, $dst) {
    if ((Test-Path -LiteralPath $dst) -and ((Get-FileHash $src).Hash -eq (Get-FileHash $dst).Hash)) { return $false }
    Keep $dst
    if (-not $DryRun) { New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null; Copy-Item -LiteralPath $src $dst -Force }
    $true
}
function Finish {
    if ($DryRun -or $Script:Files.Count -eq 0) { return }
    New-Item -ItemType Directory -Force $Script:RunDir | Out-Null
    $man = [ordered]@{ kit_version = $Map.kit_version; os = $OS; files = $Script:Files }
    [IO.File]::WriteAllText((Join-Path $Script:RunDir 'manifest.json'), ($man | ConvertTo-Json -Depth 4), $Utf8)
    Ok "backup of the original files: $($Script:RunDir)"
}
function Do-Undo {
    $runs = @(Get-ChildItem -LiteralPath $Backups -Directory -ErrorAction SilentlyContinue |
              Where-Object { $_.Name -notlike '*.undone' -and (Test-Path (Join-Path $_.FullName 'manifest.json')) } | Sort-Object Name)
    if ($runs.Count -eq 0) { throw 'Nothing to undo (no backups in xarcade-map-backup).' }
    $run = $runs[-1]; $Script:RunDir = $run.FullName
    $man = Get-Content (Join-Path $run.FullName 'manifest.json') -Raw | ConvertFrom-Json
    Say "Undoing the run from $($run.Name)"
    foreach ($p in $man.files.PSObject.Properties) {
        $path = $p.Name; $bk = BackupName $path
        if ($p.Value -and (Test-Path -LiteralPath $bk)) { Info "restore $path"; if (-not $DryRun) { Copy-Item -LiteralPath $bk $path -Force } }
        elseif (-not $p.Value -and (Test-Path -LiteralPath $path)) { Info "remove  $path (was added by the mapper)"; if (-not $DryRun) { Remove-Item -LiteralPath $path } }
    }
    if (-not $DryRun) { Rename-Item -LiteralPath $run.FullName ($run.Name + '.undone') }
    Ok 'done'
}

# ------------------------------------------------------------------ checks
function Refuse-IfOpen {
    $busy = @()
    if (Get-Process -Name 'ES-DE', 'EmulationStation' -ErrorAction SilentlyContinue) { $busy += 'ES-DE' }
    if (Get-Process -Name 'retroarch' -ErrorAction SilentlyContinue) { $busy += 'RetroArch' }
    if (Get-Process -Name 'VPinballX*' -ErrorAction SilentlyContinue) { $busy += 'Visual Pinball' }
    if ($busy) { throw "Close $($busy -join ', ') first (they rewrite their settings when they exit), then run this again." }
    Ok 'ES-DE, RetroArch and Visual Pinball are closed'
}
function Detect-Controller {
    $names = @($Map.controller.windows_pnp_names)
    $found = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object {
        $n = $_.FriendlyName; $n -and ($names | Where-Object { $n -like "*$_*" }) } | ForEach-Object FriendlyName | Sort-Object -Unique)
    if ($found) { Ok "controller found: $($found -join ', ')" }
    else { Warn 'no X-Arcade found. Plug it in (USB) and switch it to controller mode; continuing anyway.' }
    Info 'For pinball (VPX) put it in PURPLE mode (1-player pinball); GREEN mode is 2-player arcade.'
}

# ------------------------------------------------------------------ Visual Pinball X
function Ini-Set([System.Collections.Generic.List[string]]$lines, $section, $key, $value) {
    $cur = $null; $start = -1; $end = $lines.Count
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^\[(.+)\]\s*$') {
            if ($cur -eq $section) { $end = $i; break }
            $cur = $Matches[1]; if ($cur -eq $section) { $start = $i }
        }
    }
    if ($start -lt 0) { $lines.Add(''); $lines.Add("[$section]"); $lines.Add("$key = $value"); return }
    for ($i = $start + 1; $i -lt $end; $i++) {
        if ($lines[$i] -match ('^' + [regex]::Escape($key) + '\s*=')) { $lines[$i] = "$key = $value"; return }
    }
    $lines.Insert($end, "$key = $value")
}
function Get-VpxDevice($ini) {
    if ($VpxDevice) { return ($VpxDevice -replace '_[12]$', '') }
    $log = Join-Path (Split-Path $ini) 'vpinball.log'
    $uids = @(); if (Test-Path -LiteralPath $log) {
        $uids = @([regex]::Matches([IO.File]::ReadAllText($log), 'VPX UID: (SDLJoy_[0-9a-fA-F]+)_1') | ForEach-Object { $_.Groups[1].Value }) }
    $prefixes = @($Map.controller.vpx_uid_prefixes.$OS)
    $match = @($uids | Where-Object { $u = $_; $prefixes | Where-Object { $u.StartsWith($_) } })
    if ($match) { return $match[-1] }
    if ($uids) {
        Warn 'VPX has seen these controllers but none is a known X-Arcade id:'
        $uids | Sort-Object -Unique | ForEach-Object { Info $_ }
        Info 'Run again with  -VpxDevice <the X-Arcade one>  (unplug other pads, start a table, check vpinball.log).'
    } else { Warn 'VPX has not seen the X-Arcade yet: plug it in, start any table once, quit, then run this again.' }
    $null
}
function Do-Vpx {
    Say 'Visual Pinball X'
    $cands = if ($VpxIni) { @($VpxIni) } else { @((Join-Path $env:APPDATA 'VPinballX\10.8\VPinballX.ini'),
        (Join-Path $env:APPDATA 'VPinballX\VPinballX.ini'), 'C:\Pinball\ES-DE\Emulators\VPinballX\VPinballX.ini') }
    $ini = First $cands
    if (-not $ini) { Warn 'VPinballX.ini not found (start VPX once first, or use -VpxIni) - skipped'; return }
    $dev = Get-VpxDevice $ini
    if (-not $dev) { Warn 'VPX skipped'; return }
    $nums = $Map.buttons.$OS
    $fill = { param($s) [regex]::Replace($s, '\{(\w+)\}', {
        param($m) $n = $m.Groups[1].Value
        if ($n -eq 'pad1') { "${dev}_1" } elseif ($n -eq 'pad2') { "${dev}_2" }
        elseif ($null -ne $nums.$n) { [string]$nums.$n } else { $m.Value } }) }
    $lines = New-Object 'System.Collections.Generic.List[string]'
    [IO.File]::ReadAllText($ini) -split "`r?`n" | ForEach-Object { $lines.Add($_) }
    foreach ($kv in $Map.vpx.settings) { Ini-Set $lines $Map.vpx.section (& $fill $kv[0]) (& $fill $kv[1]) }
    $changed = Write-Changed $ini ($lines -join "`r`n")
    Ok "$(if ($changed) { 'mapped' } else { 'already mapped' }): $ini  (device $dev)"
    Warn 'Windows button numbers are not verified yet - test flippers, plunger and nudge on one table'
}

# ------------------------------------------------------------------ RetroArch
function Read-Pairs($path) {
    $h = [ordered]@{}; if (-not (Test-Path -LiteralPath $path)) { return $h }
    foreach ($l in Get-Content -LiteralPath $path) { if ($l -match '^\s*([\w.]+)\s*=\s*"?(.*?)"?\s*$') { $h[$Matches[1]] = $Matches[2] } }
    $h
}
function Do-RetroArch {
    Say 'RetroArch (arcade and console games in ES-DE)'
    $cands = if ($RetroArchDir) { @($RetroArchDir) } else { @((Join-Path $env:APPDATA 'RetroArch'), 'C:\RetroArch-Win64',
        'C:\Pinball\ES-DE\Emulators\RetroArch', (Join-Path $env:USERPROFILE 'ES-DE\Emulators\RetroArch-Win64'),
        (Join-Path $env:USERPROFILE 'EmuDeck\EmulationStation-DE\Emulators\RetroArch')) }
    $ra = $cands | Where-Object { Test-Path (Join-Path $_ 'retroarch.cfg') } | Select-Object -First 1
    if (-not $ra) { Warn 'RetroArch not found (start it once first, or use -RetroArchDir) - skipped'; return }
    $src = Join-Path $Payload 'retroarch\files'
    $files = @(Get-ChildItem -LiteralPath $src -Recurse -File -ErrorAction SilentlyContinue)
    $n = 0
    foreach ($f in $files) { if (Copy-Changed $f.FullName (Join-Path $ra $f.FullName.Substring($src.Length + 1))) { $n++ } }
    $hot = Read-Pairs (Join-Path $Payload "retroarch\retroarch.cfg.$OS.merge")
    if ($hot.Count) {
        $cfg = Join-Path $ra 'retroarch.cfg'; $lines = [IO.File]::ReadAllText($cfg) -split "`r?`n"
        foreach ($k in $hot.Keys) {
            $new = "$k = `"$($hot[$k])`""; $hit = $false
            for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match ('^\s*' + [regex]::Escape($k) + '\s*=')) { $lines[$i] = $new; $hit = $true; break } }
            if (-not $hit) { $lines += $new }
        }
        if (Write-Changed $cfg ($lines -join "`n")) { $n++ }
    }
    if (-not $files -and -not $hot.Count) { Warn 'this kit has no RetroArch files yet - skipped'; return }
    Ok "$n file(s) updated in $ra ($($files.Count) remaps/configs, $($hot.Count) hotkey settings)"
}

# ------------------------------------------------------------------ ES-DE
function Do-Esde {
    Say 'ES-DE menus'
    $root = First $(if ($EsdeDir) { @($EsdeDir) } else { @((Join-Path $env:USERPROFILE 'ES-DE'), 'C:\Pinball\ES-DE\ES-DE') })
    if (-not $root) { Warn 'ES-DE not found (start it once first, or use -EsdeDir) - skipped'; return }
    $src = Join-Path $Payload 'esde'
    $files = @(Get-ChildItem -LiteralPath $src -Recurse -File -ErrorAction SilentlyContinue | Where-Object Name -ne 'README.txt')
    if (-not $files) { Ok 'nothing to change: ES-DE recognises the X-Arcade as an Xbox 360 pad by itself'; return }
    $n = 0; foreach ($f in $files) { if (Copy-Changed $f.FullName (Join-Path $root ('settings\' + $f.FullName.Substring($src.Length + 1)))) { $n++ } }
    Ok "$n file(s) updated in $root\settings"
}

# ------------------------------------------------------------------ Steam
function Do-Steam {
    Say 'Steam games'
    $lay = Join-Path $Payload 'steam\layouts.json'
    $games = if (Test-Path $lay) { @((Get-Content $lay -Raw | ConvertFrom-Json).games) } else { @() }
    Info 'Most Steam games read the X-Arcade as an Xbox 360 pad with no setup.'
    if (-not $games) { Info '(No custom Steam layouts are in this kit yet.)'; return }
    Info 'These games need the KaoticBPR community layout. Steam keeps layouts per account, so pick it once per game:'
    Info 'Steam > the game > Controller icon > current layout > Community > search the name below > Apply.'
    foreach ($g in $games) { Info "  - $($g.name)  (app $($g.appid)):  `"$($g.layout)`"" }
}

# ------------------------------------------------------------------ main
Write-Host "KaoticBPR X-Arcade mapper $($Map.kit_version) (windows)$(if ($DryRun) { '  -- DRY RUN, nothing will change' })"
if ($Undo) { Refuse-IfOpen; Do-Undo; return }
$parts = @($Only -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$bad = @($parts | Where-Object { $_ -notin 'vpx', 'retroarch', 'esde', 'steam' })
if ($bad) { throw "unknown part(s): $($bad -join ', ')  (use vpx, retroarch, esde, steam)" }
Say 'Checking this computer'
Refuse-IfOpen; Detect-Controller
foreach ($p in $parts) { switch ($p) { 'vpx' { Do-Vpx } 'retroarch' { Do-RetroArch } 'esde' { Do-Esde } 'steam' { Do-Steam } } }
Finish
Say 'Finished'
Info "You don't need to run this again unless you update the X-Arcade firmware, reinstall VPX/RetroArch,"
Info 'or download a newer kit. To put everything back: Map-XArcade.cmd -Undo'
