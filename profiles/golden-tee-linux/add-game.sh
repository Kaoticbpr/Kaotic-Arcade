#!/usr/bin/env bash
# bash add-game.sh "/path/to/your game folder" [--no-controls]
# Recognizes the game, copies it into Clubhouse (your folder is not changed) and adds it to ES-DE if you have it.
set -euo pipefail
kit="$(dirname "$(readlink -f "$0")")"; . "$kit/files/common.sh"
[[ -f "$GT/games.json" ]] || die "Run install.sh first."
clubhouse_running && die "A Golden Tee game is running. Close it first."
exec python3 "$kit/files/add-game.py" "$@"
