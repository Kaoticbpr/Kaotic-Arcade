#!/usr/bin/env bash
# Puts together the zip people download: both installers with the menu app inside, the card
# folder and the guide. Build the app first: frontend/build.sh
set -euo pipefail
cd "$(dirname "$0")"
APK=frontend/build/Frontend.apk
[ -f "$APK" ] || { echo "ERROR: run frontend/build.sh first" >&2; exit 1; }

OUT=build/KaoticArcade-Cabinet
rm -rf build && mkdir -p "$OUT"
for M in mod-v2-mvc2 mod-v2-xmen97; do
  mkdir -p "$OUT/$M"
  # Repository files only: anything .gitignore covers (ROMs, APKs, cores) is never packed.
  git ls-files --cached --others --exclude-standard "$M" | while IFS= read -r f; do
    mkdir -p "$OUT/$(dirname "$f")" && cp "$f" "$OUT/$f"
  done
  mkdir -p "$OUT/$M/apk" "$OUT/$M/cores" "$OUT/$M/roms"
  # The folder people put their games and art in, next to INSTALL.bat.
  cp -r sd-card/KaoticArcade "$OUT/$M/KaoticArcade"
  printf '%s\r\n' "Arcade .zip sets (and Dreamcast .chd/.cdi) dropped here are copied by INSTALL.bat and ADD-GAMES.bat." \
    "Include neogeo.zip / naomi.zip here if your games need them." > "$OUT/$M/roms/PUT-YOUR-ROMS-HERE.txt"
  printf '%s\r\n' "Optional: BigBlue.apk and YogaFlame.apk from cabinets you own." \
    "Any other .apk here is installed as well." > "$OUT/$M/apk/PUT-APKS-HERE.txt"
  cp "$APK" "$OUT/$M/apk/Frontend.apk"
  cp ADD-YOUR-OWN-GAMES.md "$OUT/$M/ADD-YOUR-OWN-GAMES.txt"
done
git ls-files --cached --others --exclude-standard crt-filter | while IFS= read -r f; do
  mkdir -p "$OUT/$(dirname "$f")" && cp "$f" "$OUT/$f"
done
cp START-HERE.txt "$OUT/START-HERE.txt"
chmod +x "$OUT"/*/mac/*.command "$OUT"/*/mac/*.sh
cp ADD-YOUR-OWN-GAMES.md "$OUT/ADD-YOUR-OWN-GAMES.txt"

if command -v zip >/dev/null; then
  (cd build && zip -qr KaoticArcade-Cabinet.zip KaoticArcade-Cabinet)
else
  (cd build && jar cMf KaoticArcade-Cabinet.zip KaoticArcade-Cabinet)
fi
echo "built: $(pwd)/build/KaoticArcade-Cabinet.zip"
