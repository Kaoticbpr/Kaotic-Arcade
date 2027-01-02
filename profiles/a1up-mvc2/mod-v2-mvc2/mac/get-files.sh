#!/bin/bash
# Downloads the files this installer needs but is not allowed to ship, each from its official
# source. Anything already in place is left alone, so it is safe to run again.
cd "$(dirname "$0")" || exit 1
MAC="$(pwd)"
ROOT="$(cd .. && pwd)"
CORES="https://buildbot.libretro.com/nightly/android/latest/arm64-v8a"
RETROARCH="https://buildbot.libretro.com/stable/1.22.2/android/RetroArch_aarch64.apk"
# The copy of RetroArch this mod was tested with.
RETROARCH_SHA="7bd5d208dfe93cc8e2ea6c04608948ce1a045980f160a58ca2d0993aa20ad213"

get() { # url destination
  echo "       downloading $1"
  mkdir -p "$(dirname "$2")"
  curl -fL --progress-bar -o "$2.part" "$1" || { echo "  Download failed. Check the internet connection and try again."; exit 1; }
  mv -f "$2.part" "$2"
}
unzipped() { # url -> $TMP holds the contents
  TMP="$(mktemp -d)"
  get "$1" "$TMP.zip"
  unzip -q "$TMP.zip" -d "$TMP" || exit 1
  rm -f "$TMP.zip"
}

if [ ! -f "$MAC/platform-tools/adb" ]; then
  unzipped https://dl.google.com/android/repository/platform-tools-latest-darwin.zip
  mkdir -p "$MAC/platform-tools"
  cp -R "$TMP/platform-tools/." "$MAC/platform-tools/"
  rm -rf "$TMP"
fi

[ "$1" = adb ] && exit 0

APK="$ROOT/apk/RetroArch_aarch64.apk"
if [ ! -f "$APK" ]; then
  echo "       RetroArch is about 180 MB, this takes a while."
  get "$RETROARCH" "$APK"
  [ "$(shasum -a 256 "$APK" | awk '{print $1}')" = "$RETROARCH_SHA" ] ||
    echo "       NOTE: this RetroArch differs from the tested copy. Continuing."
fi

for NAME in fbneo flycast; do
  SO="${NAME}_libretro_android.so"
  if [ ! -f "$ROOT/cores/$SO" ]; then
    unzipped "$CORES/$SO.zip"
    mkdir -p "$ROOT/cores"
    mv -f "$TMP/$SO" "$ROOT/cores/$SO"
    rm -rf "$TMP"
  fi
done

if [ ! -f "$ROOT/apk/Frontend.apk" ]; then
  echo
  echo "  apk/Frontend.apk (the menu) is missing. Download the install zip from"
  echo "  https://github.com/Kaoticbpr/Kaotic-Arcade/releases"
  exit 1
fi
