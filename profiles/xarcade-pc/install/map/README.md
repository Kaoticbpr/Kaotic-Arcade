# Map your X-Arcade (run once)

Gives your X-Arcade the KaoticBPR button layout in **Visual Pinball X**, **RetroArch** (the arcade/console games in
ES-DE), **ES-DE** and tells you which **Steam** layouts to pick. It maps only what you have installed and backs up
every file before changing it.

| Computer | Run |
|---|---|
| Bazzite / SteamOS / Linux | Desktop Mode → Konsole/terminal: `./map-xarcade.sh` |
| macOS | double-click `map-xarcade.command` (needs Python 3.9+: `xcode-select --install`) |
| Windows 10/11 | double-click `Map-XArcade.cmd` |

Made for the **X-Arcade Arcade2TV-XR MAX**. Before running: plug it in (wired), **close ES-DE, RetroArch and Visual
Pinball**, and start VPX and RetroArch at least once so their settings files exist. For VPX, turn the rear right knob
to **5 (VPX mode)** and start any table once so VPX learns the MAX's device id. Use knob 5 for pinball and knob 3
(2-player XInput) for Steam, ES-DE and arcade games.

Button map (what every button does on knob 3 and knob 5): [controls/images/max-button-map.jpg](../../controls/images/max-button-map.jpg)

Options: `--dry-run` (show, change nothing) · `--undo` (put back the last run's files) · `--only vpx,retroarch,esde,steam`
· `--vpx-ini`, `--vpx-device`, `--retroarch-dir`, `--esde-dir` if your folders aren't found
(Windows spells them `-DryRun`, `-Undo`, `-Only`, `-VpxIni`, `-VpxDevice`, `-RetroArchDir`, `-EsdeDir`).

## Do I need to run it again?
No - once is enough. Run it again (it's safe) only after:
- an **X-Arcade firmware update** (VPX stores an id that includes the firmware version),
- **reinstalling or resetting** VPX or RetroArch,
- downloading a **newer version** of this kit (new game remaps or layouts).

Steam keeps controller layouts in your Steam account, so you pick the KaoticBPR community layout once per game and
it follows you to every PC.

## What's in here
| File | Job |
|---|---|
| `map_xarcade.py` + `map-xarcade.sh` / `.command` | the mapper for Linux, SteamOS, Bazzite, macOS |
| `map-xarcade.ps1` + `Map-XArcade.cmd` | the same mapper for Windows (PowerShell, nothing to install) |
| `payload/mapping.json` | controller ids, button numbers per OS, the VPX mapping (from `../bazzite/vpx/vpx-xarcade.sh`) |
| `payload/retroarch/` | RetroArch remaps + hotkeys copied into your RetroArch folder |
| `payload/esde/` | optional ES-DE input file |
| `payload/steam/layouts.json` | Steam games that need the KaoticBPR community layout |

## Status
- **Linux / Bazzite: tested** on the KaoticBPR mini PC (2026-12-20) in a sandbox copy of its settings: dry run changes
  nothing, VPX 10.8 + 10.9 get the same layout as the live machine, RetroArch gets the controller profile, 16
  spinner/trackball remaps and the hotkeys, a second run changes nothing, `--undo` restores every file byte for byte.
- **VPX on Windows/Mac:** the MAX's button numbers and device id there are not measured yet (`mapping.json` →
  `buttons`, `vpx_uid_prefixes`); `map-xarcade.ps1` still has the old Arcade2TV-XR wording and has never been run.
- **RetroArch hotkeys:** Linux only (raw button numbers differ per OS).
- **Steam:** the listed games use the "X-Arcade 6-8 Button" layout; confirm it shows under Community layouts or
  publish it from the KaoticBPR PC.
- **ES-DE in knob 5:** the KaoticBPR PC also navigates ES-DE in VPX mode via an SDL controller mapping in its launch
  environment; the mapper doesn't set that up, so use knob 3 for ES-DE.
