#!/bin/bash
# Add one Visual Pinball table.
#   ./add-table.sh "<folder with everything you downloaded for ONE table>" "Title (Maker Year)"
# e.g.  ./add-table.sh ~/Downloads/afm "Attack from Mars (Bally 1995)"
#
# Put the table (.vpx or its zip), backglass (.directb2s), ROM zip and any extras (wheel image, PuP pack, music,
# Serum colors) in the folder - loose or zipped. vpx-add.py sorts them into place, reads the ROM name, applies the
# known Linux script fixes, sizes the backglass + DMD next to the table WITHOUT changing its camera, makes ES-DE
# artwork and adds the table to ES-DE's pinball list. Your download folder is left as it is.
set -e
[ $# -lt 2 ] && { sed -n '2,10p' "$0"; exit 1; }
[ -d "$1" ] || { echo "not a folder: $1"; exit 1; }
SRC=$(realpath "$1")
case "$SRC" in "$HOME"|"$HOME/Downloads"|"$HOME/Desktop"|/) echo "Put this table's files in their own folder first, e.g. ~/Downloads/afm"; exit 1 ;; esac
pgrep -x VPinballX_BGFX >/dev/null && { echo "Close Visual Pinball first."; exit 1; }
[ -f "$HOME/Emulation/tools/scripts/vpx-add.py" ] || { echo "Run install.sh first."; exit 1; }
# work on a copy, so your downloads are never changed or deleted
mkdir -p "$HOME/.cache"; STAGE=$(mktemp -d "$HOME/.cache/add-table.XXXXXX"); trap 'rm -rf "$STAGE"' EXIT
cp -r --reflink=auto "$SRC/." "$STAGE/"
python3 "$HOME/Emulation/tools/scripts/vpx-add.py" "$STAGE" "$(printf '%s' "$2" | base64 -w0)" --refresh
