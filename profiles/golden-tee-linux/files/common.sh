# Shared by the Golden Tee Linux kit scripts.
GT="${GOLDEN_TEE_HOME:-$HOME/Games/GoldenTee}"
PFX="$GT/pfx"
ROOT="$PFX/drive_c/GTeeClubhouse"          # Clubhouse must live in C:\GTeeClubhouse
CLI="$ROOT/App/GTee-Clubhouse/app/cli"
GAMES="$ROOT/App/GTee-Clubhouse/app/gui"   # Clubhouse only accepts games below its own folder
PROTON_NAME=GE-Proton11-11-x86_64          # the version this kit was tested with
say()  { printf '\n\033[1;36m%s\033[0m\n' "$*"; }
note() { printf '   %s\n' "$*"; }
die()  { printf '\n\033[1;31mStopped:\033[0m %s\n' "$*" >&2; exit 1; }

find_wine() {   # sets PROTON and WINE
    local d
    for d in "$GT/$PROTON_NAME" "$HOME/.local/share/Steam/compatibilitytools.d/$PROTON_NAME" \
             "$HOME/.steam/root/compatibilitytools.d/$PROTON_NAME" \
             "$HOME/.var/app/com.valvesoftware.Steam/data/Steam/compatibilitytools.d/$PROTON_NAME"; do
        [[ -x "$d/files/bin/wine" ]] && { PROTON="$d"; WINE="$d/files/bin/wine"; return 0; }
    done
    return 1
}

# Run a setup command on a hidden screen when Xvfb is there, otherwise on the normal one.
HIDDEN_PID=""
hidden_screen() {
    unset WAYLAND_DISPLAY
    if command -v Xvfb >/dev/null; then
        local n; for n in $(seq 90 120); do [[ -e /tmp/.X11-unix/X$n || -e /tmp/.X$n-lock ]] || break; done
        Xvfb ":$n" -screen 0 1280x720x24 -nolisten tcp >/dev/null 2>&1 & HIDDEN_PID=$!
        trap '[[ -n "$HIDDEN_PID" ]] && kill "$HIDDEN_PID" 2>/dev/null' EXIT
        sleep 2; export DISPLAY=":$n"
    elif [[ -z "${DISPLAY:-}" ]]; then die "No screen found. Run this from Desktop Mode."; fi
}
# d3d*, dxgi = use the DXVK graphics files that install.sh puts in place, as Proton does.
run_wine() { WINEPREFIX="$PFX" WINEDEBUG=-all WINEDLLOVERRIDES="d3d11,d3d10core,d3d9,dxgi=n,b;mshtml=d;winemenubuilder.exe=d" "$WINE" "$@"; }

# Is anything from THIS Clubhouse running?
clubhouse_running() {
    local p
    for p in /proc/[0-9]*; do
        [[ -O "$p" ]] || continue
        { tr '\0' '\n' < "$p/environ"; } 2>/dev/null | grep -qxF "WINEPREFIX=$PFX" || continue
        { tr '\0' ' ' < "$p/cmdline"; } 2>/dev/null | grep -qiE 'BoxedWine|gtee-headless|python|postgres|GTee Clubhouse' && return 0
    done
    return 1
}
