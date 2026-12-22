#!/usr/bin/env bash
# golden-tee-launch.sh <edition> <number>   Starts one Clubhouse game and waits until it has closed.
here="$(dirname "$(readlink -f "$0")")"; . "$here/common.sh"
edition="${1:?usage: golden-tee-launch.sh <edition> <number>}"; year="${2:?number missing}"
LOG="$GT/logs/$edition.log"; mkdir -p "$GT/logs"
echo "$(date '+%F %T') start $edition" > "$LOG"
find_wine || { echo "$PROTON_NAME is missing, run install.sh again" >> "$LOG"; exit 3; }
clubhouse_running && { echo "another game is still running or closing" >> "$LOG"; exit 5; }

# Clubhouse wants its private folders readable by you alone.
RT="$ROOT/Maintenance/Runtime"
for d in "$RT" "$RT/database" "$RT/owned" "$RT/control" "$RT/database/$year"; do [[ -d "$d" ]] && chmod 700 "$d"; done

# The last session stays marked as "active", and Clubhouse then refuses to start. Nothing runs, so set it aside.
if grep -qs '"state": *"active"' "$RT/CURRENT.json"; then
    mkdir -p "$RT/old-sessions"; mv "$RT/CURRENT.json" "$RT/old-sessions/$(date +%Y%m%d-%H%M%S).json"
    ls -1t "$RT/old-sessions" | tail -n +11 | while read -r f; do rm -f "$RT/old-sessions/$f"; done
fi

# After a crash or power cut the score database is still marked as open. Its own recovery closes it properly.
DB="$ROOT/Data/Databases/$year/data"
if [[ -f "$DB/postmaster.pid" ]]; then
    echo "$(date +%T) repairing the score database after a crash" >> "$LOG"
    mkdir -p "$GT/backup"; cp -a --reflink=auto "$ROOT/Data/Databases/$year" "$GT/backup/scores-$year-$(date +%Y%m%d-%H%M%S)"
    PG='C:\GTeeClubhouse\App\tools\database\vendor\postgresql-8.3.23-1-binaries\pgsql\bin\pg_ctl.exe'
    W="C:\\GTeeClubhouse\\Data\\Databases\\$year\\data"; R="$ROOT/Maintenance/kit-db-repair.log"; rm -f "$R"
    ( cd "$ROOT" && run_wine "$PG" -D "$W" -l 'C:\GTeeClubhouse\Maintenance\kit-db-repair.log' \
        -o "-p 54998 -c listen_addresses=127.0.0.1" start ) >/dev/null 2>&1
    for _ in $(seq 90); do grep -qsE "ready to accept connections|FATAL|PANIC" "$R" && break; sleep 1; done
    ( cd "$ROOT" && run_wine "$PG" -D "$W" -m fast -W stop ) >/dev/null 2>&1
    for _ in $(seq 30); do [[ -f "$DB/postmaster.pid" ]] || break; sleep 1; done
fi

cd "$CLI" || exit 4
run_wine 'C:\GTeeClubhouse\App\GTee-Clubhouse\app\cli\gtee-headless.exe' \
    launch --edition "$edition" --wait --timeout 86400 --json >> "$LOG" 2>&1
rc=$?; echo "$(date '+%F %T') exit $rc" >> "$LOG"; exit $rc
