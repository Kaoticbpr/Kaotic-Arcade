# Lights (WLED strip around the TV)

`govee_vpx.py` runs as a systemd user service (`govee-vpx.service.example`) and drives a WLED controller over DDP:

| Mode | What the strip does |
|---|---|
| Pinball (VPX) | table colours from `table_colors.json`, flashers/strobes/beacons from the table's DOF output, music hits |
| ES-DE browsing | the selected game's colours with an attract animation (meteor, plasma, fire, rain ...) |
| Arcade / Steam | an animation in the game's colours that dances to the music, plus button hits |
| Rhythm games | fret colours on their own part of the strip, strum sparkles, YARG's stage-kit light show (sACN) |
| Idle | ambient fire |

`wled.py` is the WLED driver, `b2s_palette.py` picks colours from backglass art, `tv.py` switches a Fire TV on/off
over ADB with Wake-on-LAN (`TV_IP`, `TV_MAC`). Linux only (PipeWire, evdev); tested on Bazzite.

## Set it up (Bazzite, by hand)
You need a WLED controller with your strip already working in the WLED app, and its IP address.
1. Copy everything in this folder to `~/govee`.
2. `python3 -m pip install --user numpy pillow` (and `adb-shell` for `tv.py`).
3. Try it in a terminal, with your address and LED count, then start a table:
   `python3 ~/govee/govee_vpx.py --lights wled --wled-ip YOUR_WLED_IP --leds 174`
   Colours start in the wrong corner? Add `--offset`. Running the wrong way round? Add `--reverse`.
4. Start it with the PC: follow the two lines at the top of `govee-vpx.service.example`, then `systemctl --user enable govee-vpx`.

The name "govee" is from the arcade's first light strip; it drives WLED.
