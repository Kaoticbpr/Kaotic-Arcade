#!/usr/bin/env bash
# Golden Tee on Linux (optional kit). Sets up GTee Clubhouse 0.4 so it runs without Windows.
#   bash install.sh [path to GTee-Clubhouse-0.4-Beta-Setup.exe]
# Contains no Clubhouse files and no games: you bring both. No password needed, nothing outside your home folder.
set -euo pipefail
kit="$(dirname "$(readlink -f "$0")")"; . "$kit/files/common.sh"
SETUP_SHA=a20ab7b1ca4c7485279f63a6204ccdd16d5618de78aee3c91641a4a96920221d     # 0.4 Beta, from its release page
SETUP_NAME=GTee-Clubhouse-0.4-Beta-Setup.exe
SETUP_PAGE=https://github.com/GTeeClubhouse/gtee-clubhouse-releases/releases/tag/v0.4.0-beta
GE_URL=https://github.com/GloriousEggroll/proton-ge-custom/releases/download/GE-Proton11-11/GE-Proton11-11-x86_64.tar.gz
GE_SHA=aa85986cada5709aa8bbfa8add7f3bfb925cbe15710c98995898d308ff2ca3c1

[[ $EUID -ne 0 ]] || die "Run this as your normal user, without sudo."
[[ $(uname -m) == x86_64 ]] || die "This needs a normal 64-bit Intel/AMD PC."
for c in python3 curl tar sha256sum; do command -v $c >/dev/null || die "$c is missing."; done
if [[ -e "$ROOT" ]]; then
    clubhouse_running && die "A Golden Tee game is running. Close it first."
    say "Clubhouse is already installed. Updating the kit's own files only."
else
    setup="${1:-$HOME/Downloads/$SETUP_NAME}"
    [[ -f "$setup" ]] || die "Download $SETUP_NAME (2.1 GB) from
   $SETUP_PAGE
   into your Downloads folder, then run this again."
    mkdir -p "$GT"
    free=$(df -Pk "$GT" | awk 'NR==2{print int($4/1048576)}')
    (( free >= 20 )) || die "Only $free GB free. Setup needs 20 GB (it uses about 7 GB when finished), plus room for your games."
    say "Checking the Clubhouse download"
    [[ $(sha256sum "$setup" | cut -d' ' -f1) == "$SETUP_SHA" ]] || die "This is not the 0.4 Beta installer, or the download is damaged.
   Other versions have not been tested on Linux. Get $SETUP_NAME from
   $SETUP_PAGE"
fi

if ! find_wine; then
    say "Downloading $PROTON_NAME (565 MB), the program that runs Windows software"
    mkdir -p "$GT"
    curl -L --fail --retry 3 --progress-bar -o "$GT/proton.tar.gz" "$GE_URL" || die "Download failed. Check the internet connection and run this again."
    [[ $(sha256sum "$GT/proton.tar.gz" | cut -d' ' -f1) == "$GE_SHA" ]] || die "The download is damaged. Run this again."
    tar -xzf "$GT/proton.tar.gz" -C "$GT"; rm -f "$GT/proton.tar.gz"
    find_wine || die "$PROTON_NAME did not unpack as expected."
fi
note "Using $PROTON"

# Two parts Proton normally adds by itself: ICU (languages, for .NET) and DXVK (graphics; the games don't open without it).
windows_parts() {
    local part
    for part in icu dxvk; do
        cp -f "$PROTON/files/lib/wine/$part/x86_64-windows/"*.dll "$PFX/drive_c/windows/system32/"
        cp -f "$PROTON/files/lib/wine/$part/i386-windows/"*.dll "$PFX/drive_c/windows/syswow64/"
    done
}

hidden_screen
if [[ ! -e "$ROOT" ]]; then
    say "Installing Clubhouse (about 5 minutes, nothing appears on the screen)"
    rm -rf "$PFX"; mkdir -p "$PFX"
    run_wine wineboot -u >/dev/null 2>&1 || die "Wine did not start."
    windows_parts
    if ! run_wine "$setup" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- '/DIR=C:\GTeeClubhouse' '/LOG=C:\clubhouse-setup.log' >/dev/null 2>&1 \
       || [[ ! -f "$CLI/gtee-headless.exe" ]]; then
        cp "$PFX/drive_c/clubhouse-setup.log" "$GT/clubhouse-setup.log" 2>/dev/null || true
        rm -rf "$PFX"; die "Clubhouse's installer did not finish. Details: $GT/clubhouse-setup.log"
    fi
fi

say "Adding the Linux fixes"
windows_parts
py="$ROOT/App/.tools/python-embed"
[[ -f "$py/python314._pth" ]] || die "This Clubhouse is put together differently than 0.4."
cp "$kit/files/sitecustomize.py" "$py/"
sed -i 's/^#import site/import site/' "$py/python314._pth"
mkdir -p "$GT/bin"
cp "$kit/files/common.sh" "$kit/files/golden-tee-launch.sh" "$kit/files/add-game.py" "$GT/bin/"
chmod +x "$GT/bin/golden-tee-launch.sh"
( cd "$CLI" && run_wine gtee-headless.exe config init --json ) >/dev/null 2>&1 || die "Clubhouse could not write its settings."
( cd "$CLI" && run_wine gtee-headless.exe list --json ) 2>/dev/null > "$GT/games.json" || true
python3 -c 'import json,sys; json.loads(open(sys.argv[1],encoding="utf-8-sig").read())["data"]["editions"]' "$GT/games.json" \
    || die "Clubhouse did not answer. Run this again."

say "Done"
note "Now add a game you own:   bash \"$kit/add-game.sh\" \"/path/to/the game folder\""
