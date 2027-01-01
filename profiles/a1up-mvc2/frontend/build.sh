#!/usr/bin/env bash
# Builds the menu app into build/Frontend.apk. Nothing is installed.
#
# Needs a JDK (11 or newer) and the Android SDK with "build-tools" and "platforms;android-25"
# (or newer). Set ANDROID_HOME to the SDK folder. Works on Linux, macOS and Git Bash on Windows.
#
# Do not want to install anything? Push your change to your own fork on GitHub: the
# "Build menu app" action builds the APK for you. See CONTRIBUTING.md.
set -euo pipefail
cd "$(dirname "$0")"

die() { echo "ERROR: $*" >&2; exit 1; }

SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
ANDROID_JAR="${ANDROID_JAR:-}"
if [ -z "$ANDROID_JAR" ]; then
  [ -n "$SDK" ] || die "set ANDROID_HOME to your Android SDK folder"
  ANDROID_JAR="$(ls -d "$SDK"/platforms/android-*/android.jar 2>/dev/null | sort -V | tail -1)"
fi
BT="${BUILD_TOOLS:-}"
[ -n "$BT" ] || { [ -n "$SDK" ] && BT="$(ls -d "$SDK"/build-tools/* 2>/dev/null | sort -V | tail -1)"; }

tool() { # name -> path, looking in build-tools first, then PATH
  local n
  for n in "$BT/$1" "$BT/$1.exe" "$BT/$1.bat"; do [ -f "$n" ] && { echo "$n"; return; }; done
  command -v "$1" || die "cannot find $1 (install Android SDK build-tools)"
}
AAPT2="${AAPT2:-$(tool aapt2)}"

[ -f "$ANDROID_JAR" ] || die "android.jar not found"
command -v javac >/dev/null || die "javac not found (install a JDK)"

rm -rf build && mkdir -p build/classes build/dex

echo "== resources"
"$AAPT2" compile --dir res -o build/res.zip
"$AAPT2" link -I "$ANDROID_JAR" --manifest AndroidManifest.xml -o build/unsigned.apk build/res.zip

echo "== java"
javac --release 8 -nowarn -XDstringConcat=inline -cp "$ANDROID_JAR" -d build/classes \
  src/com/arcade/frontend/*.java

echo "== dex"
(cd build/classes && jar cf ../classes.jar .)
if [ -n "${R8_JAR:-}" ]; then
  java -cp "$R8_JAR" com.android.tools.r8.D8 --min-api 21 --lib "$ANDROID_JAR" \
       --output build/dex build/classes.jar
else
  "$(tool d8)" --min-api 21 --lib "$ANDROID_JAR" --output build/dex build/classes.jar
fi
jar uf build/unsigned.apk -C build/dex classes.dex

echo "== sign"
# A throwaway key unless you provide one. The installer copes with a changed key by removing
# the old menu app first; your games and pictures are not inside the app, so nothing is lost.
KS="${KEYSTORE:-debug.keystore}"
PASS="${KEYSTORE_PASS:-android}"
ALIAS="${KEY_ALIAS:-menu}"
[ -f "$KS" ] || keytool -genkeypair -keystore "$KS" -storepass "$PASS" -keypass "$PASS" \
  -alias "$ALIAS" -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Arcade Menu" >/dev/null 2>&1
if [ -n "${APKSIGNER_JAR:-}" ]; then
  SIGN=(java -jar "$APKSIGNER_JAR")
else
  SIGN=("$(tool apksigner)")
fi
"${SIGN[@]}" sign --ks "$KS" --ks-pass "pass:$PASS" --key-pass "pass:$PASS" \
  --ks-key-alias "$ALIAS" --out build/Frontend.apk build/unsigned.apk
rm -f build/unsigned.apk build/Frontend.apk.idsig
echo "built: $(pwd)/build/Frontend.apk"
