#!/bin/bash
# Copies the KaoticArcade and roms folders to the cabinet, without reinstalling anything.
cd "$(dirname "$0")" || exit 1
done_() { echo; read -r -p "Press RETURN to close. "; exit "$1"; }
echo
echo "  ADD GAMES AND PICTURES"
echo "  Copies the KaoticArcade folder and the roms folder to the cabinet."
echo "  Put your files in, connect the cable, then carry on."
echo
read -r -p "Press RETURN to begin. "
bash "$(pwd)/get-files.sh" adb || done_ 1
ADB="$(pwd)/platform-tools/adb"; chmod +x "$ADB"
"$ADB" start-server >/dev/null 2>&1
SERIAL=$("$ADB" devices | awk '$2=="device"{print $1; exit}')
if [ -z "$SERIAL" ]; then
  echo "  No cabinet found. Check the data cable, and answer 'Allow USB debugging?'"
  echo "  on the cabinet screen. Then try again."
  done_ 1
fi
bash "$(pwd)/copy-content.sh" "$SERIAL" || done_ 1
echo
echo "  DONE. On the cabinet, open EXTRA GAMES."
done_ 0
