#!/bin/bash
# Steam launch-option wrapper for ES-DE ("arcade-env.sh %command%").
# EmuDeck rewrites its launchers on every game start, so anything that must survive lives here instead.
S="$HOME/Emulation/tools/scripts"
[ -f "$S/vpx-add.py" ] && python3 "$S/vpx-add.py" --apply-pending >/dev/null 2>&1   # pinball tables installed while a game was running
systemctl --user start arcade-leveler.service >/dev/null 2>&1                       # even volume across games while ES-DE is open
exec "$@"
