#!/bin/bash
# KaoticBPR X-Arcade mapper - Linux / SteamOS / Bazzite / macOS launcher.  (Windows: double-click Map-XArcade.cmd)
# Run once:   ./map-xarcade.sh        Options: --dry-run  --undo  --only vpx,retroarch,mame,esde,steam  --help
# On SteamOS/Bazzite run it from Desktop Mode (Konsole). On a Mac: Terminal, or double-click map-xarcade.command.
cd "$(dirname "$0")" || exit 1
if ! command -v python3 >/dev/null 2>&1 || ! python3 -c 'import sys; sys.exit(sys.version_info < (3, 9))' 2>/dev/null; then
  echo "This needs Python 3.9 or newer."
  [ "$(uname)" = Darwin ] && echo "On a Mac run:  xcode-select --install   (then run this again)"
  exit 1
fi
exec python3 map_xarcade.py "$@"
