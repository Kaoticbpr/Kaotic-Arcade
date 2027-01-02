# Downloads the files this installer needs but is not allowed to ship, each from its official
# source. Anything already in place is left alone, so it is safe to run again.
param([switch]$AdbOnly)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.IO.Compression.FileSystem

$root = Split-Path -Parent $PSScriptRoot
$cores = 'https://buildbot.libretro.com/nightly/android/latest/arm64-v8a'
$retroArch = 'https://buildbot.libretro.com/stable/1.22.2/android/RetroArch_aarch64.apk'
# The copy of RetroArch this mod was tested with.
$retroArchSha = '7BD5D208DFE93CC8E2EA6C04608948CE1A045980F160A58CA2D0993AA20AD213'

function Get-File($url, $dest) {
    Write-Host "       downloading $url"
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
    Invoke-WebRequest -Uri $url -OutFile "$dest.part" -UseBasicParsing
    Move-Item -Force "$dest.part" $dest
}

# Downloads a zip to a temporary folder and unpacks it there.
function Get-Unzipped($url) {
    $dir = Join-Path ([IO.Path]::GetTempPath()) ([Guid]::NewGuid().ToString())
    New-Item -ItemType Directory -Path $dir | Out-Null
    Get-File $url "$dir.zip"
    [IO.Compression.ZipFile]::ExtractToDirectory("$dir.zip", $dir)
    Remove-Item "$dir.zip"
    return $dir
}

try {
    if (-not (Test-Path "$root\platform-tools\adb.exe")) {
        $d = Get-Unzipped 'https://dl.google.com/android/repository/platform-tools-latest-windows.zip'
        New-Item -ItemType Directory -Force -Path "$root\platform-tools" | Out-Null
        Copy-Item -Recurse -Force "$d\platform-tools\*" "$root\platform-tools"
        Remove-Item -Recurse -Force $d
    }

    if ($AdbOnly) { exit 0 }

    $apk = "$root\apk\RetroArch_aarch64.apk"
    if (-not (Test-Path $apk)) {
        Write-Host '       RetroArch is about 180 MB, this takes a while.'
        Get-File $retroArch $apk
        if ((Get-FileHash $apk -Algorithm SHA256).Hash -ne $retroArchSha) {
            Write-Host '       NOTE: this RetroArch differs from the tested copy. Continuing.'
        }
    }

    foreach ($name in 'fbneo', 'flycast') {
        $so = "${name}_libretro_android.so"
        if (-not (Test-Path "$root\cores\$so")) {
            $d = Get-Unzipped "$cores/$so.zip"
            New-Item -ItemType Directory -Force -Path "$root\cores" | Out-Null
            Move-Item -Force "$d\$so" "$root\cores\$so"
            Remove-Item -Recurse -Force $d
        }
    }

    if (-not (Test-Path "$root\apk\Frontend.apk")) {
        Write-Host ''
        Write-Host '  apk\Frontend.apk (the menu) is missing. Download the install zip from'
        Write-Host '  https://github.com/Kaoticbpr/Kaotic-Arcade/releases'
        exit 1
    }
    exit 0
} catch {
    Write-Host ''
    Write-Host "  Download failed: $($_.Exception.Message)"
    Write-Host '  Check the internet connection and run INSTALL.bat again.'
    exit 1
}
