<#
KaoticBPR X-Arcade mapper - Windows.  (Linux / SteamOS / Bazzite / macOS: map-xarcade.sh)
Same job and same payload as map_xarcade.py: Visual Pinball X, RetroArch (ES-DE games), MAME, ES-DE, Steam layouts.
Run once by double-clicking Map-XArcade.cmd. Safe to run again.

  Map-XArcade.cmd                      map everything that is installed
  Map-XArcade.cmd -DryRun              show what would change, change nothing
  Map-XArcade.cmd -Only vpx,retroarch  only these parts (vpx, retroarch, mame, esde, steam)
  Map-XArcade.cmd -Undo                put back the files from the last run
  Overrides: -VpxIni PATH  -VpxDevice UID  -RetroArchDir PATH  -MameDir PATH  -EsdeDir PATH  -SteamDir PATH

Run it again only after an X-Arcade firmware update, reinstalling VPX/RetroArch, or a newer kit.
Every file it changes is first copied to %USERPROFILE%\xarcade-map-backup\<date-time>\ .
#>
param([switch]$DryRun, [switch]$Undo, [string]$Only = 'vpx,retroarch,mame,esde,steam',
      [string]$VpxIni, [string]$VpxDevice, [string]$RetroArchDir, [string]$MameDir, [string]$EsdeDir, [string]$SteamDir)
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
    if (Get-Process -Name 'mame*' -ErrorAction SilentlyContinue) { $busy += 'MAME' }
    if ($busy) { throw "Close $($busy -join ', ') first (they rewrite their settings when they exit), then run this again." }
    Ok 'ES-DE, RetroArch, MAME and Visual Pinball are closed'
}
function Detect-Controller {
    $names = @($Map.controller.windows_pnp_names)
    $found = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object {
        $n = $_.FriendlyName; $n -and ($names | Where-Object { $n -like "*$_*" }) } | ForEach-Object FriendlyName | Sort-Object -Unique)
    if ($found) {
        Ok "controller found: $($found -join ', ')"
        if (-not ($found -match 'MAX')) { Warn 'this looks like the older Arcade2TV-XR. This kit is made for the Arcade2TV-XR MAX.' }
    }
    else { Warn 'no X-Arcade found. Plug it in (USB) and switch it to controller mode; continuing anyway.' }
    Info 'Rear right knob: 5 (VPX mode) for Visual Pinball, 3 (2-player XInput) for Steam, ES-DE and arcade games.'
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
function Get-VpxDevice($ini, [switch]$Quiet) {
    if ($VpxDevice) { return ($VpxDevice -replace '_[12]$', '') }
    $log = Join-Path (Split-Path $ini) 'vpinball.log'
    $uids = @(); if (Test-Path -LiteralPath $log) {
        $uids = @([regex]::Matches([IO.File]::ReadAllText($log), 'VPX UID: (SDLJoy_[0-9a-fA-F]+)_1') | ForEach-Object { $_.Groups[1].Value }) }
    $known = @($uids | Where-Object { $_ -match $Map.controller.vpx_uid_regex })
    if ($known) { return $known[-1] }
    if ($Quiet) { return $null }
    if ($uids) {
        Warn 'VPX has seen these controllers but none is a known X-Arcade id:'
        $uids | Sort-Object -Unique | ForEach-Object { Info $_ }
        Info 'Turn the rear right knob to 5, start a table once, quit, and run this again (or use -VpxDevice).'
    } else { Warn 'VPX has not seen the MAX in VPX mode yet: rear right knob on 5, start any table once, quit, then run this again.' }
    $null
}
function Do-Vpx {
    Say 'Visual Pinball X'
    $cands = if ($VpxIni) { @($VpxIni) } else { @((Join-Path $env:APPDATA 'VPinballX\10.9\VPinballX.ini'), (Join-Path $env:APPDATA 'VPinballX\10.8\VPinballX.ini'),
        (Join-Path $env:APPDATA 'VPinballX\VPinballX.ini'), 'C:\Pinball\ES-DE\Emulators\VPinballX\VPinballX.ini') }
    $inis = @($cands | Where-Object { Test-Path -LiteralPath $_ })
    if (-not $inis) { Warn 'VPinballX.ini not found (start VPX once first, or use -VpxIni) - skipped'; return }
    $dev = $null
    foreach ($i in $inis) { if (-not $dev) { $dev = Get-VpxDevice $i -Quiet } }   # whichever VPX version has seen the MAX
    if (-not $dev) { $dev = Get-VpxDevice $inis[0] }
    if (-not $dev) { Warn 'VPX skipped'; return }
    $nums = $Map.buttons.$OS
    $fill = { param($s) [regex]::Replace($s, '\{(\w+)\}', {
        param($m) $n = $m.Groups[1].Value
        if ($n -eq 'pad1') { "${dev}_1" } elseif ($n -eq 'pad2') { "${dev}_2" }
        elseif ($null -ne $nums.$n) { [string]$nums.$n } else { $m.Value } }) }
    foreach ($ini in $inis) {
        $lines = New-Object 'System.Collections.Generic.List[string]'
        [IO.File]::ReadAllText($ini) -split "`r?`n" | ForEach-Object { $lines.Add($_) }
        foreach ($kv in $Map.vpx.settings) { Ini-Set $lines $Map.vpx.section (& $fill $kv[0]) (& $fill $kv[1]) }
        $changed = Write-Changed $ini ($lines -join "`r`n")
        Ok "$(if ($changed) { 'mapped' } else { 'already mapped' }): $ini  (device $dev)"
    }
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

# ------------------------------------------------------------------ MAME
function Do-Mame {
    Say 'MAME'
    $root = First $(if ($MameDir) { @($MameDir) } else { @('C:\MAME', (Join-Path $env:USERPROFILE 'mame'),
        'C:\Pinball\ES-DE\Emulators\MAME', (Join-Path $env:USERPROFILE 'ES-DE\Emulators\MAME')) })
    if (-not $root) { Warn 'MAME not found (use -MameDir with the folder that holds mame.exe) - skipped'; return }
    $n = 0; $skipped = 0; $rx = New-Object regex '(?s)<input>.*?</input>'
    $files = @(Get-ChildItem -LiteralPath (Join-Path $Payload 'mame\cfg') -Filter *.cfg)
    foreach ($f in $files) {
        $text = [IO.File]::ReadAllText($f.FullName)
        # Only buttons 1-6 are numbered the same everywhere; the rest was measured on Linux.
        if ($text -match 'JOYCODE_\d_(?!BUTTON[1-6]\b)') { $skipped++; continue }
        $block = $rx.Match($text).Value; $dst = Join-Path $root "cfg\$($f.Name)"
        if (Test-Path -LiteralPath $dst) {   # keep the user's other settings, replace only the button map
            $old = [IO.File]::ReadAllText($dst); $m = $rx.Match($old); $e = $old.IndexOf('</system>')
            if ($m.Success) { $text = $old.Remove($m.Index, $m.Length).Insert($m.Index, $block) }
            elseif ($e -ge 0) { $text = $old.Insert($e, "    $block`n    ") }
        }
        if (Write-Changed $dst $text) { $n++ }
    }
    Ok "$n button map(s) updated in $root\cfg ($($files.Count - $skipped) in the kit for Windows)"
    if ($skipped) { Info "$skipped map(s) left out: their button numbers are only known on Linux." }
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
    $root = if ($SteamDir) { $SteamDir } else { (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath }
    $base = if ($root) { Join-Path ($root -replace '/', '\') 'controller_base' }
    if ($base -and (Test-Path -LiteralPath $base)) {
        $n = 0; foreach ($f in Get-ChildItem -LiteralPath (Join-Path $Payload 'steam\templates') -Filter *.vdf) {
            if (Copy-Changed $f.FullName (Join-Path $base "templates\$($f.Name)")) { $n++ } }
        Ok "$n layout template(s) added to $base\templates  (restart Steam to see them)"
    } else { Warn 'Steam not found (or use -SteamDir): layout template not added' }
    Info 'These games need the KaoticBPR layout. Pick it once per game (your current layouts are not touched):'
    Info 'Steam > the game > Controller icon > current layout > Templates > the name below > Apply.'
    foreach ($g in $games) {
        $where = if ($g.note) { $g.note } else { "app $($g.appid)" }
        Info "  - $($g.name)  ($where):  `"$($g.layout)`"" }
}

# ------------------------------------------------------------------ main
Write-Host "KaoticBPR X-Arcade mapper $($Map.kit_version) (windows)$(if ($DryRun) { '  -- DRY RUN, nothing will change' })"
if ($Undo) { Refuse-IfOpen; Do-Undo; return }
$parts = @($Only -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$bad = @($parts | Where-Object { $_ -notin 'vpx', 'retroarch', 'mame', 'esde', 'steam' })
if ($bad) { throw "unknown part(s): $($bad -join ', ')  (use vpx, retroarch, mame, esde, steam)" }
Say 'Checking this computer'
Refuse-IfOpen; Detect-Controller
foreach ($p in $parts) { switch ($p) { 'vpx' { Do-Vpx } 'retroarch' { Do-RetroArch } 'mame' { Do-Mame } 'esde' { Do-Esde } 'steam' { Do-Steam } } }
Finish
Say 'Finished'
Info "You don't need to run this again unless you update the X-Arcade firmware, reinstall VPX/RetroArch,"
Info 'or download a newer kit. To put everything back: Map-XArcade.cmd -Undo'
