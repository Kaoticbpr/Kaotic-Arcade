#!/bin/bash
# ES-DE Visual Pinball launcher: starts every table on ~/Applications/VPinballX (VPX 10.9).
# Want to keep one table on an older VPX? Put that build in ~/Applications/VPinballX-old and list the table
# (file name without .vpx, one per line) in ~/Emulation/tools/vpx-old-tables.txt.
table="${@: -1}"
name=$(basename "$table" .vpx)
unset SDL_GAMECONTROLLERCONFIG   # an ES-DE-only gamepad mapping (X-Arcade MAX); VPX uses the raw joystick numbers in VPinballX.ini
unset LD_PRELOAD                 # Steam's overlay, not needed inside a table
# optional: your own per-table TV volume script
V="$HOME/Emulation/tools/scripts/vpx-volume.sh"
[ -x "$V" ] && setsid "$V" "$name" $$ >/dev/null 2>&1 < /dev/null &
cd "$(dirname "$table")" || exit 1
OLD="$HOME/Applications/VPinballX-old/VPinballX_BGFX"
if [ -x "$OLD" ] && grep -qxF "$name" "$HOME/Emulation/tools/vpx-old-tables.txt" 2>/dev/null; then exec "$OLD" "$@"; fi
exec "$HOME/Applications/VPinballX/VPinballX_BGFX" "$@"
