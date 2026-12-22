#!/usr/bin/env bash
# Removes Clubhouse, the games copied into it and its scores. Your own game folders and the downloads stay.
set -euo pipefail
kit="$(dirname "$(readlink -f "$0")")"; . "$kit/files/common.sh"
[[ -d "$PFX" ]] || die "Nothing to remove in $GT."
clubhouse_running && die "A Golden Tee game is running. Close it first."
echo "This permanently deletes $GT, including the game copies and all saved scores."
read -rp "Type DELETE to continue: " a; [[ "$a" == DELETE ]] || die "Nothing was removed."
python3 "$kit/files/add-game.py" --remove-menu
rm -rf "$GT"; echo "Removed."
