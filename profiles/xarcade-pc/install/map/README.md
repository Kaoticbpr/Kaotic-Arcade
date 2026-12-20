# Map your X-Arcade (run once)

Gives your X-Arcade the KaoticBPR button layout in **Visual Pinball X**, **RetroArch** (the arcade/console games in
ES-DE), **ES-DE** and tells you which **Steam** layouts to pick. It maps only what you have installed and backs up
every file before changing it.

| Computer | Run |
|---|---|
| Bazzite / SteamOS / Linux | Desktop Mode → Konsole/terminal: `./map-xarcade.sh` |
| macOS | double-click `map-xarcade.command` (needs Python 3.9+: `xcode-select --install`) |
| Windows 10/11 | double-click `Map-XArcade.cmd` |

Before running: plug in the X-Arcade, **close ES-DE, RetroArch and Visual Pinball**, and start VPX and RetroArch at
least once so their settings files exist. For VPX, start any table once with the X-Arcade plugged in so VPX learns
its device id.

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

## Status (skeleton)
- **VPX on Bazzite/Linux:** same mapping as the tested `vpx-xarcade.sh`.
- **VPX on Windows/Mac:** button numbers and the controller id prefix are not measured yet (`mapping.json` → `buttons`, `vpx_uid_prefixes`).
- **RetroArch, ES-DE, Steam:** the code is ready; the payload still needs filling from the KaoticBPR mini PC (see the README.txt in each folder).
- `map-xarcade.ps1` has not been run on Windows yet.
