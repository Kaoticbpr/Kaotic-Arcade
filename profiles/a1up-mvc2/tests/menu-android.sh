#!/usr/bin/env bash
# Drives the menu app on an Android 7.1 emulator that has an SD card, using the same keys the
# cabinet's panel sends. Takes screenshots into build/screens. Used by GitHub.
cd "$(dirname "$0")/.." || exit 1
APK="${1:?path to Frontend.apk}"
SHOTS=build/screens
mkdir -p "$SHOTS" build/card
FAILED=0
bad() { echo "::error::Menu on Android: $*"; FAILED=1; }

adb root >/dev/null; adb wait-for-device; sleep 3
adb install -r "$APK" || { bad "the app does not install"; exit 1; }
adb shell pm grant com.arcade.frontend android.permission.READ_EXTERNAL_STORAGE
adb shell pm grant com.arcade.frontend android.permission.WRITE_EXTERNAL_STORAGE
adb shell wm size 1280x960
adb shell wm density 160

VOL=""
for i in $(seq 1 30); do
  VOL="$(adb shell ls /storage | tr -d '\r' | grep -E '^[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}$' | head -1)"
  [ -n "$VOL" ] && break
  sleep 2
done
[ -n "$VOL" ] || { bad "the emulator has no SD card"; adb shell ls /storage; exit 1; }
echo "SD card at /storage/$VOL"

# A made-up card: the files only need the right names.
C=build/card/KaoticArcade
mkdir -p "$C/games/arcade" "$C/games/dreamcast/Test Disc" "$C/art"
echo x > "$C/games/arcade/sfa.zip"
echo x > "$C/games/arcade/pacman.zip"
echo x > "$C/games/dreamcast/Test Disc/disc.gdi"
cp frontend/res/drawable-nodpi/kaotic_logo.png "$C/art/pacman.png"
adb push "$C" "/storage/$VOL/" >/dev/null || bad "could not write the SD card"

shot() { sleep 2; adb exec-out screencap -p > "$SHOTS/$1.png"; }
screen() { adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb shell cat /sdcard/ui.xml; }
has() { screen | grep -qF "$1" || bad "$2: expected '$1' on the screen"; }
key() { adb shell input keyevent "$1"; sleep 2; }

adb logcat -c
adb shell am start -n com.arcade.frontend/.MainActivity >/dev/null
sleep 8
shot 1-home
has "EXTRA" "home screen"

key 96                                   # a panel button: open EXTRA GAMES
shot 2-games
has "Street Fighter Alpha" "games from the SD card"
has "Test Disc" "disc folder game"
has "ADD GAMES" "add games item"

key 96                                   # the first game: its control screen
shot 3-controls
key 96                                   # try to start it; there is no RetroArch here
shot 4-no-retroarch
key 104                                  # 2P Start: back to the games
has "ADD GAMES" "back from the control screen"

key 22; key 22; key 22                   # stick right, to ADD GAMES
key 96
shot 5-add-games
has "Games found: 3" "add games screen"
key 96                                   # COPY CARD TO CABINET is selected
sleep 4
shot 6-copied
has "Copied" "copy to cabinet"

adb shell rm -rf "/storage/$VOL/KaoticArcade"   # the card comes out
key 104
shot 7-card-removed
has "Street Fighter Alpha" "games copied to the cabinet"
has "Test Disc" "disc game copied to the cabinet"

adb logcat -d > build/logcat.txt
if grep -q "FATAL EXCEPTION" build/logcat.txt; then
  bad "the app crashed: $(grep -A4 'FATAL EXCEPTION' build/logcat.txt | tail -3 | tr '\n' ' ')"
fi
[ "$FAILED" = 0 ] && echo "Menu on Android: all checks passed"
exit "$FAILED"
