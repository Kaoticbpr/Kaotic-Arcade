#!/bin/bash
# KaoticBPR Arcade Kit - Bazzite (SteamOS-style Game Mode) installer.
#
#   ./install.sh                 Visual Pinball X + ES-DE game menu (if missing) + tuned settings + table tools
#   ./install.sh --haptics       ...plus the haptic-kit audio routing (shaker / bass transducer on the headphone jack)
#   ./install.sh --leveler       ...plus the loudness leveler (evens out volume between games while ES-DE is open)
#   ./install.sh --all           everything above
#   ./install.sh --latest        use the newest VPX release instead of the tested one
#
# Safe to run again: it repairs/updates and never deletes tables, ROMs or your own settings.
# An ES-DE that is already there (from EmuDeck or your own) is left alone. Table cameras are never touched.
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VPX_TAG="v10.9.0-7328-01908a0fb"          # VPX 10.9 Beta 2: the build the KaoticBPR arcade runs every table on
VPX_DIR="$HOME/Applications/VPinballX"
TABLES="$HOME/Emulation/roms/vpinball"
TOOLS="$HOME/Emulation/tools"
MEDIA="$TOOLS/downloaded_media/vpinball"
PREFS="$HOME/.local/share/VPinballX"       # settings; each VPX version has its own subfolder (10.8, 10.9 ...)
HAPTICS=0; LEVELER=0; LATEST=0
for a in "$@"; do case "$a" in
  --haptics) HAPTICS=1 ;; --leveler) LEVELER=1 ;; --all) HAPTICS=1; LEVELER=1 ;; --latest) LATEST=1 ;;
  -h|--help) sed -n '2,13p' "$0"; exit 0 ;; *) echo "unknown option: $a"; exit 1 ;; esac; done

say()  { printf '\n\033[1;36m== %s\033[0m\n' "$*"; }
ok()   { printf '   \033[32m✔\033[0m %s\n' "$*"; }
warn() { printf '   \033[33m!\033[0m %s\n' "$*"; }

say "Checking this PC"
for c in curl tar unzip python3 pactl; do command -v $c >/dev/null || { echo "missing: $c"; exit 1; }; done
pgrep -x VPinballX_BGFX >/dev/null && { echo "Close Visual Pinball first (it rewrites its settings on exit)."; exit 1; }
python3 -c 'import PIL, olefile' 2>/dev/null || warn "Python add-ons missing (needed to add tables; Bazzite has them). Get them with:  python3 -m pip install --user pillow olefile"
ok "VPX not running"

# ---------------------------------------------------------------- Visual Pinball X
say "Visual Pinball X (Linux, BGFX build)"
GH="https://api.github.com/repos/vpinball/vpinball/releases"
find_url() {   # first Linux PC download in the release list on stdin (test builds without downloads are skipped)
  python3 -c '
import json,sys,re
d=json.load(sys.stdin)
for r in (d if isinstance(d,list) else [d]):
    for a in r["assets"]:
        if re.match(r"VPinballX(_BGFX)?-\d.*-linux-x64-Release\.(tar\.gz|zip)$", a["name"]): print(a["browser_download_url"]); sys.exit()'
}
URL=""
[ $LATEST = 1 ] || URL=$(curl -fsSL "$GH/tags/$VPX_TAG" 2>/dev/null | find_url 2>/dev/null) || true
if [ -z "$URL" ]; then
  [ $LATEST = 1 ] || warn "the tested build ($VPX_TAG) is no longer on GitHub - using the newest release instead"
  URL=$(curl -fsSL "$GH?per_page=15" | find_url) || true
fi
[ -z "$URL" ] && { echo "Could not find the Linux download on GitHub."; exit 1; }
NAME=$(basename "$URL")
if [ -f "$VPX_DIR/.kit-release" ] && [ "$(cat "$VPX_DIR/.kit-release")" = "$NAME" ]; then
  ok "already installed: $NAME"
else
  TMP=$(mktemp -d); echo "   downloading $NAME ..."
  curl -fL --progress-bar -o "$TMP/$NAME" "$URL"
  mkdir -p "$TMP/x"; case "$NAME" in *.zip) unzip -q "$TMP/$NAME" -d "$TMP/x" ;; *) tar xzf "$TMP/$NAME" -C "$TMP/x" ;; esac
  # some releases wrap the files in another archive/folder - find the folder that holds the program
  inner=$(find "$TMP/x" -maxdepth 2 -name '*.tar*' -o -maxdepth 2 -name '*.zip' | head -1 || true)
  [ -n "$inner" ] && { case "$inner" in *.zip) unzip -q "$inner" -d "$TMP/x" ;; *) tar xf "$inner" -C "$TMP/x" ;; esac; }
  BIN=$(find "$TMP/x" -type f -name VPinballX_BGFX | head -1)
  [ -z "$BIN" ] && { echo "VPinballX_BGFX not found in the download."; exit 1; }
  [ -d "$VPX_DIR" ] && mv "$VPX_DIR" "$VPX_DIR.old-$(date +%Y%m%d%H%M%S)" && warn "previous VPX kept as $VPX_DIR.old-*"
  mkdir -p "$(dirname "$VPX_DIR")"; mv "$(dirname "$BIN")" "$VPX_DIR"; chmod +x "$VPX_DIR/VPinballX_BGFX"
  echo "$NAME" > "$VPX_DIR/.kit-release"; rm -rf "$TMP"
  ok "installed to $VPX_DIR"
fi

# ---------------------------------------------------------------- folders + tools
say "Folders and table tools"
# where ES-DE looks for games and artwork (EmuDeck on an SD card uses another drive)
esde_dir() { sed -nE "s/.*name=\"$1\" value=\"([^\"]+)\".*/\1/p" "$HOME/ES-DE/settings/es_settings.xml" 2>/dev/null | head -1 | sed "s|^~|$HOME|; s|/*\$||" || true; }
ESROMS=$(esde_dir ROMDirectory); ESMEDIA=$(esde_dir MediaDirectory)
if [ ! -e "$HOME/Emulation" ] && [ -d "$ESROMS" ] && [ "$(basename "$(dirname "$ESROMS")")" = Emulation ]; then
  ln -s "$(dirname "$ESROMS")" "$HOME/Emulation"; ok "using your EmuDeck folder: $(dirname "$ESROMS")"
fi
mkdir -p "$TABLES"/{music,pupvideos} "$TABLES"/pinmame/{roms,nvram,cfg,altcolor,altsound} \
         "$MEDIA"/{covers,marquees,screenshots,videos} "$TOOLS/scripts"
cp "$KIT"/tools/*.py "$TOOLS/scripts/"; chmod +x "$TOOLS"/scripts/*.py
cp "$KIT"/remote/*.sh "$TOOLS/scripts/"; chmod +x "$TOOLS"/scripts/*.sh
link_in() {   # make ES-DE's own folder show ours:  link_in <folder ES-DE reads> <our folder>
  [ "$(realpath -m "$1")" = "$(realpath -m "$2")" ] && return 0
  mkdir -p "$(dirname "$1")"; [ -d "$1" ] && [ ! -L "$1" ] && { rmdir "$1" 2>/dev/null || true; }
  if [ ! -e "$1" ] && ln -s "$2" "$1" 2>/dev/null; then ok "ES-DE's folder $1 now shows $2"
  else warn "ES-DE reads pinball from $1, but this kit uses $2 - in ES-DE's settings point it there, or move your files"; fi
}
if [ -d "$HOME/ES-DE/settings" ]; then
  link_in "${ESROMS:-$HOME/ROMs}/vpinball" "$TABLES"; link_in "${ESMEDIA:-$HOME/ES-DE/downloaded_media}/vpinball" "$MEDIA"
fi
ok "tables:  $TABLES   (ROMs in pinmame/roms)"
ok "tools:   $TOOLS/scripts   (vpx-add.py = table installer, see docs)"

# ---------------------------------------------------------------- VPX settings
say "Visual Pinball settings (graphics, DMD look, paths)"
VER=$(sed -nE 's/^VPinballX(_BGFX)?-([0-9]+\.[0-9]+)\..*/\2/p' "$VPX_DIR/.kit-release"); INI="$PREFS/${VER:-10.9}/VPinballX.ini"
mkdir -p "$(dirname "$INI")"
if [ ! -f "$INI" ]; then   # coming from an older VPX: start from its settings, like VPX itself does
  OLDINI=$(ls -d "$PREFS"/*/VPinballX.ini 2>/dev/null | sort -V | tail -1 || true)
  if [ -n "$OLDINI" ]; then cp "$OLDINI" "$INI"; ok "copied your settings from ${OLDINI#"$PREFS"/}"; else : > "$INI"; fi
fi
VPXSET_INI="$INI" python3 "$TOOLS/scripts/vpxset.py" \
  "Player.PlayfieldFullScreen=1" "Player.AAFactor=1.0" "Player.FXAA=6" "Player.SSRefl=1" "Player.ShowFPS=0" \
  "Player.Sharpen=1" "Backglass.BackglassOutput=2" "Plugin.B2SLegacy.B2SHideGrill=1" "Plugin.B2S.ShowGrill=0" \
  "Player.StartupWizardVersion=1" "Plugin.PinMAME.PinMAMEPath=$TABLES/pinmame/" \
  "Plugin.Serum.SerumPath=$TABLES/pinmame/altcolor/" "Plugin.VNI.VniPath=$TABLES/pinmame/altcolor/" \
  "DMD.Profile1UnlitDotColor=0X00000000" "DMD.Profile2UnlitDotColor=0X00000000" "DMD.Profile3UnlitDotColor=0X00000000" \
  "DMD.Profile4UnlitDotColor=0X00000000" "DMD.Profile5UnlitDotColor=0X00000000" "DMD.Profile6UnlitDotColor=0X00000000" \
  "DMD.Profile7UnlitDotColor=0X00000000" >/dev/null
ok "SMAA anti-aliasing, screen-space reflections, 1080p native (no supersampling), FPS counter off"
ok "black DMD background (unlit dots off), colorized displays (Serum .cROMc and .pal/.vni) switched on"
# VPX 10.8 only - black DMD glass: the score-view layouts ship with a grey 'dirty glass' ambient light - set it to black
L="$VPX_DIR/plugins/scoreview/layouts"
if [ -d "$L" ]; then
  for f in "$L"/lay4x1-dmd*.scv; do [ -f "$f" ] && sed -i -E 's/^(\s*Ambient:\s*)\[0\.4,0\.4,0\.4\]/\1[0.0,0.0,0.0]/' "$f"; done
  ok "black DMD glass (re-run this installer after a VPX update)"
fi

# ---------------------------------------------------------------- ES-DE
say "ES-DE (game menu)"
ESDE_NEW=0
ESDE_APP=$(ls "$HOME"/Applications/ES-DE*.AppImage 2>/dev/null | head -1 || true)
if [ -n "$ESDE_APP" ] || [ -d "$HOME/ES-DE" ] || command -v es-de >/dev/null 2>&1; then
  ok "ES-DE is already here - keeping it and its settings"
else
  KIND=x64; grep -q '^ID=steamos' /etc/os-release 2>/dev/null && KIND=x64_SteamDeck
  U=$(curl -fsSL https://es-de.org/ 2>/dev/null | grep -oE "https://packages\.es-de\.org/release/[0-9.]+/ES-DE_$KIND\.AppImage" | head -1 || true)
  U=${U:-https://packages.es-de.org/release/3.5.0/ES-DE_$KIND.AppImage}
  ESDE_APP="$HOME/Applications/ES-DE.AppImage"; mkdir -p "$HOME/Applications"
  echo "   downloading $(basename "$U") (about 120 MB) ..."
  if curl -fL --progress-bar -o "$ESDE_APP.part" "$U"; then
    mv "$ESDE_APP.part" "$ESDE_APP"; chmod +x "$ESDE_APP"; ESDE_NEW=1
    mkdir -p "$HOME/ES-DE/settings" "$HOME/ES-DE/gamelists/vpinball" "$HOME/.local/share/applications"
    cat > "$HOME/ES-DE/settings/es_settings.xml" <<XML
<?xml version="1.0"?>
<string name="MediaDirectory" value="$TOOLS/downloaded_media" />
<string name="ROMDirectory" value="$HOME/Emulation/roms" />
XML
    printf '[Desktop Entry]\nType=Application\nName=ES-DE\nComment=Game menu\nExec="%s"\nIcon=applications-games\nTerminal=false\nCategories=Game;\n' \
      "$ESDE_APP" > "$HOME/.local/share/applications/es-de.desktop"
    ok "installed ES-DE: $ESDE_APP (also in the app menu under Games)"
  else
    rm -f "$ESDE_APP.part"; warn "could not download ES-DE - get it from https://es-de.org, then run this installer again"
  fi
fi
mkdir -p "$HOME/.local/bin"; cp "$KIT/esde/vpx-launch.sh" "$HOME/.local/bin/"; chmod +x "$HOME/.local/bin/vpx-launch.sh"
FR="$HOME/ES-DE/custom_systems/es_find_rules.xml"
if [ ! -d "$HOME/ES-DE" ]; then
  warn "ES-DE has no settings yet (~/ES-DE) - start it once, then run this installer again"
elif [ -f "$FR" ] && grep -q 'emulator name="VISUAL-PINBALL"' "$FR"; then
  ok "ES-DE already has a Visual Pinball launcher rule (left as is: $FR)"
else
  mkdir -p "$(dirname "$FR")"
  [ -f "$FR" ] && cp "$FR" "$FR.bak-kit-$(date +%Y%m%d%H%M%S)"
  python3 - "$FR" "$HOME/.local/bin/vpx-launch.sh" <<'PY'
import os, sys
p, launcher = sys.argv[1], sys.argv[2]
NL = chr(10)
rule = NL.join(['    <emulator name="VISUAL-PINBALL">',
                '        <rule type="staticpath">',
                f'            <entry>{launcher}</entry>',
                '        </rule>',
                '    </emulator>', ''])
s = open(p, encoding="utf-8").read() if os.path.exists(p) else ""
if "</ruleList>" in s:
    i = s.rfind("</ruleList>"); s = s[:i] + rule + s[i:]
else:
    s = NL.join(['<?xml version="1.0"?>', '<ruleList>', '']) + rule + '</ruleList>' + NL
open(p, "w", encoding="utf-8").write(s)
PY
  ok "ES-DE's Visual Pinball system now starts tables with ~/.local/bin/vpx-launch.sh"
fi

# ---------------------------------------------------------------- haptics (optional)
if [ $HAPTICS = 1 ]; then
  say "Haptic kit audio routing"
  [ -f /usr/lib64/ladspa/caps.so ] || warn "the CAPS audio plugins are missing: table sounds will work, the filtered haptics for other pinball games won't"
  echo "   Audio outputs on this PC:"; pactl list short sinks | awk '{printf "     %s\n", $2}'
  TV=$(pactl list short sinks | awk '$2 ~ /hdmi/ {print $2; exit}')
  HP=$(pactl list short sinks | awk '$2 ~ /analog-stereo$/ {print $2; exit}')
  read -rp "   TV output   [$TV]: " a; TV=${a:-$TV}
  read -rp "   Haptic kit  [$HP] (headphone jack): " a; HP=${a:-$HP}
  [ -z "$TV" ] || [ -z "$HP" ] && { echo "Both outputs are needed."; exit 1; }
  for f in arcade-haptic.conf arcade-haptic-lp.conf; do
    sed -e "s|@TV_SINK@|$TV|g" -e "s|@HAPTIC_SINK@|$HP|g" "$KIT/haptics/$f.in" > "$TOOLS/$f"; done
  cp "$KIT/haptics/haptic-router.sh" "$TOOLS/scripts/"; chmod +x "$TOOLS/scripts/haptic-router.sh"
  mkdir -p "$HOME/.config/systemd/user"; cp "$KIT"/haptics/*.service "$HOME/.config/systemd/user/"
  systemctl --user daemon-reload; systemctl --user enable --now arcade-haptic.service arcade-haptic-lp.service >/dev/null 2>&1
  VPXSET_INI="$INI" VPXSET_NOBACKUP=1 python3 "$TOOLS/scripts/vpxset.py" "Player.SoundDevice=Pinball Playfield" >/dev/null
  ok "\"Pinball Playfield\" output = TV + haptic kit; VPX table sounds go there (music/voices stay on the TV)"
  ok "Pinball Wicked / Zaccaria: low-passed copy to the haptic kit (edit ~/.config/arcade-haptic-games to add games)"
fi

# ---------------------------------------------------------------- leveler (optional)
if [ $LEVELER = 1 ]; then
  say "Loudness leveler"
  cp "$KIT/leveler/arcade-leveler.conf" "$TOOLS/"; cp "$KIT/leveler/arcade-leveler.sh" "$TOOLS/scripts/"; chmod +x "$TOOLS/scripts/arcade-leveler.sh"
  mkdir -p "$HOME/.config/systemd/user"; cp "$KIT/leveler/arcade-leveler.service" "$HOME/.config/systemd/user/"
  systemctl --user daemon-reload
  if [ -f "$HOME/.local/bin/arcade-env.sh" ]; then warn "kept your existing ~/.local/bin/arcade-env.sh (compare with leveler/arcade-env.sh)"
  else mkdir -p "$HOME/.local/bin"; cp "$KIT/leveler/arcade-env.sh" "$HOME/.local/bin/"; chmod +x "$HOME/.local/bin/arcade-env.sh"; fi
  ok "installed; it runs while ES-DE is open"
  warn "one manual step: Steam > ES-DE > Properties > Launch Options:  ~/.local/bin/arcade-env.sh %command%"
fi

say "Done"
cat <<EOF
   Next:
   1. Add tables:   bash add-table.sh <folder with one table's downloads> "Title (Maker Year)"
                    where to get tables: vpx/TABLES.md
   2. Controls:     X-Arcade owners (MAX or older Arcade2TV-XR): start one table, quit it, then run
                    bash vpx/vpx-xarcade.sh  once;
                    other controllers: start a table and press F12 > Input
   3. Steam games:  bash esde/add-steam-game.sh <app id>   (optional)
   Full guide: docs/BAZZITE.md
EOF
[ $ESDE_NEW = 0 ] || cat <<EOF

   To open ES-DE from Game Mode: in Desktop Mode find ES-DE in the app menu, right-click it and pick "Add to Steam".
   Other systems (arcade, consoles) need their own emulators; EmuDeck can add those later and works with this setup.
EOF
