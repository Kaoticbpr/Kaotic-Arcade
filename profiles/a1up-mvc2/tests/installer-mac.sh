#!/bin/bash
# Runs the Mac installer from the packaged zip with the real downloads and a stand-in adb.
# No cabinet needed. Used by GitHub.
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)/cabinet test (1)"
mkdir -p "$WORK"
unzip -q "$ROOT/build/KaoticArcade-Cabinet.zip" -d "$WORK" || exit 1
MOD="$WORK/KaoticArcade-Cabinet/mod-v2-mvc2"
fail() { echo "::error::Mac installer: $1"; exit 1; }

[ -x "$MOD/mac/INSTALL.command" ] || fail "INSTALL.command lost its executable bit"
bash "$MOD/mac/get-files.sh" || fail "the downloads failed"
for F in mac/platform-tools/adb apk/RetroArch_aarch64.apk cores/fbneo_libretro_android.so cores/flycast_libretro_android.so; do
  [ -s "$MOD/$F" ] || fail "$F was not downloaded"
done

cat > "$MOD/mac/platform-tools/adb" <<'FAKE'
#!/bin/bash
echo "$*" >> "$ADBLOG"
case "$*" in
  *devices) printf 'List of devices attached\nFAKE123\tdevice\n' ;;
  *"pm list packages com.arcade"*) echo package:com.arcade ;;
  *install*) echo Success ;;
esac
FAKE
chmod +x "$MOD/mac/platform-tools/adb"
for F in "roms/pacman.zip" "roms/naomi.zip" "roms/Disc Game.chd" "KaoticArcade/art/pacman.png" "apk/Extra Thing.apk"; do
  echo test > "$MOD/$F"
done

want() { grep -qE -- "$1" "$ADBLOG" || fail "$2 (adb was never asked to)"; }

export ADBLOG="$WORK/install.log"
printf '\n\n\n\n\n\n' | bash "$MOD/mac/INSTALL.command" > "$WORK/install.out" 2>&1
cat "$WORK/install.out"
# The last lines, as one annotation, so a failure can be read on the run's front page.
tail_of() { grep -v '^ *$' "$1" | tail -25 | awk '{printf "%s%%0A", $0}'; }
grep -q INSTALLED "$WORK/install.out" || fail "INSTALL.command did not finish:%0A$(tail_of "$WORK/install.out")"
want 'install -r .*Frontend\.apk' "install the menu"
want 'install -r .*Extra Thing\.apk' "install an extra apk"
want 'pm grant com\.arcade\.frontend android\.permission\.READ_EXTERNAL_STORAGE' "let the menu read games"
want 'push .*fbneo_libretro_android\.so /data/local/tmp/cores/' "copy the cores"
want 'push --sync KaoticArcade /sdcard/' "copy the KaoticArcade folder"
want 'push --sync roms/pacman\.zip /sdcard/roms/' "copy a rom"
want 'push --sync roms/naomi\.zip /sdcard/RetroArch/system/' "copy naomi.zip to system"
want 'push --sync roms/Disc Game\.chd /sdcard/KaoticArcade/games/dreamcast/' "copy a disc"

export ADBLOG="$WORK/add.log"
printf '\n\n\n' | bash "$MOD/mac/ADD-GAMES.command" > "$WORK/add.out" 2>&1
cat "$WORK/add.out"
grep -q DONE "$WORK/add.out" || fail "ADD-GAMES.command did not finish"
want 'push --sync roms/pacman\.zip /sdcard/roms/' "ADD-GAMES copies a rom"
echo "Mac installer: all checks passed"
