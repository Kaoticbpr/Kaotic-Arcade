#!/bin/bash
# Copies the player's games and pictures to the cabinet. Used by INSTALL and ADD-GAMES.
#   copy-content.sh SERIAL
cd "$(dirname "$0")/.." || exit 1
A=("$(pwd)/mac/platform-tools/adb" -s "$1")
FAILED=0

"${A[@]}" shell mkdir -p /sdcard/roms /sdcard/RetroArch/system >/dev/null 2>&1
for D in games/arcade games/naomi games/dreamcast games/mame art/home controls bios; do
  "${A[@]}" shell mkdir -p "/sdcard/KaoticArcade/$D" >/dev/null 2>&1
done

if [ -d KaoticArcade ]; then
  echo "        your KaoticArcade folder (only new and changed files)..."
  "${A[@]}" push --sync KaoticArcade /sdcard/ || FAILED=1
fi

put() { "${A[@]}" push --sync "$1" "$2" >/dev/null || FAILED=1; }
for F in roms/*.zip roms/*.7z; do
  [ -f "$F" ] || continue
  B="$(basename "$F")"; echo "        $B"
  case "$B" in
    # Flycast looks for the NAOMI BIOS next to the games as well as in system/.
    naomi.zip|neogeo.zip) put "$F" /sdcard/RetroArch/system/; put "$F" /sdcard/roms/ ;;
    *) put "$F" /sdcard/roms/ ;;
  esac
done
for F in roms/*.chd roms/*.cdi; do
  [ -f "$F" ] || continue
  echo "        $(basename "$F")"; put "$F" /sdcard/KaoticArcade/games/dreamcast/
done

if [ "$FAILED" != 0 ]; then
  echo
  echo "  SOME FILES DID NOT COPY. The usual reason is that the cabinet is full."
  echo "  Put large games on a microSD card instead - see ADD-YOUR-OWN-GAMES."
fi
exit "$FAILED"
