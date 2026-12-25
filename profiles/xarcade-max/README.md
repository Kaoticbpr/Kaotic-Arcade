# X-Arcade Arcade2TV-XR MAX: KaoticBPR controls

**What this is:** the button layout from the KaoticBPR arcade, ready to copy onto your own computer. Run one script
and your games use the same controls. It contains settings only: **no games, ROMs or tables**.

### [⬇ Download the XR MAX controls (zip)](https://github.com/Kaoticbpr/Kaotic-Arcade/raw/main/downloads/XArcade-XR-MAX-Kaotic-Controls.zip)
That zip has everything you need from this page and nothing else. You don't need the rest of this repo.

## Is this the right one for me?
| Your X-Arcade | Use this? |
|---|---|
| **Arcade2TV-XR MAX**: trackball, two spinners, spring plunger, **3 buttons on each side**, two knobs on the back | **Yes** |
| Older **Arcade2TV-XR**: purple/green modes, one flipper button on each side | No. Its button maps are in [xarcade-pc/controls](https://github.com/Kaoticbpr/Kaotic-Arcade/tree/main/profiles/xarcade-pc/controls) |
| Tankstick, Dual Joystick, Solo, other brands | No |

## Run it once
1. Plug the MAX in by USB. Rear **left** knob on **2 (wired)**.
2. Open each program you use (Visual Pinball, RetroArch, MAME, ES-DE) at least once so its settings exist.
   For Visual Pinball: rear **right** knob on **5**, then start any table once.
3. **Close** those programs, unzip the download, and run the file for your computer:

| Computer | Run this file |
|---|---|
| **Windows 10/11** | double-click `Map-XArcade.cmd` |
| **Bazzite / SteamOS (Steam Deck) / Linux** | Desktop Mode → open a terminal in the folder → `bash map-xarcade.sh` |
| **macOS** | Terminal in the folder → `bash map-xarcade.sh` (needs Python 3.9+: `xcode-select --install`) |

It changes only the programs you have installed and **backs up every file first**. To put everything back, run it with
`--undo` (Windows: `Map-XArcade.cmd -Undo`). To look without changing anything: `--dry-run` (Windows: `-DryRun`).

## Button maps: pick your mode
The **mode** is the knob position: the number on the rear **right** knob. Click a picture to enlarge it.

| Mode | Use it for |
|---|---|
| [**3**: 2-player arcade](#mode-3) | **Two players:** Steam games, ES-DE, RetroArch, MAME |
| [**4**: 1-player pinball + twin stick](#mode-4) | **One player:** Steam games, ES-DE, RetroArch, MAME, twin-stick shooters<br>**Pinball games:** Pinball FX, Pinball FX Midnight, Pinball FX Classic, Zaccaria Pinball, Pinball Wicked, DEMON'S TILT, XENOTILT<br>**StarCraft: Remastered, StarCraft II:** [own layout and setup](STARCRAFT.md) |
| [**5**: Visual Pinball](#mode-5) | Visual Pinball X |

### Mode 3
![Mode 3 button map: 2-player arcade](images/max-mode-3.jpg)

### Mode 4
Games see one normal Xbox controller. The Steam pinball games above need no script. In RetroArch and MAME, Start is the
**2P white** button and Select/coin is button **13** (player 2, top row, third button). **To quit an arcade game, hold 13 and
press 2P white.** This replaces purple mode on the older Arcade2TV-XR, but player 2's buttons send different things now.

![Mode 4 button map: 1-player pinball and twin stick](images/max-mode-4.jpg)

### Mode 5
![Mode 5 button map: Visual Pinball](images/max-mode-5.jpg)

## What you get
**Pinball (Visual Pinball X, knob 5)**

| Control | Does |
|---|---|
| Middle side buttons | Flippers |
| Back side buttons | Upper / second flippers |
| Front side buttons | Magna-Save and the action button |
| 1P white / 2P white | Start / coin |
| Both white buttons held | Exit the table |
| Plunger | Real analog plunger |
| Player 2 middle row, right button | Launch ball (tables without a plunger) |
| Bumping the deck | Nudge, set so hard flipper presses don't trigger it |

**Arcade, console and Steam games (knob 3)**

| Program | Settings |
|---|---|
| RetroArch | X-Arcade controller profile, 16 trackball/spinner games (Tempest, Tron, Arkanoid, Centipede, Marble Madness...), 14 Dreamcast/Naomi/Atomiswave games (Marvel vs. Capcom 2, Guilty Gear, KOF XI, Power Stone...) |
| RetroArch shortcuts (Linux) | Hold Select (middle side button; button 13 in mode 4) + Start = quit, + X = menu, + RB/LB = save/load |
| MAME | Main button layout plus 19 games (Mortal Kombat 4, Tekken 1-3 and Tag, Soul Calibur, NFL Blitz...). Windows/macOS get the ones whose button numbers match there |
| Steam | A "X-Arcade 6-8 Button" fighting-game layout (Street Fighter 6, Killer Instinct...): top row punches, middle row kicks. The script adds it; you pick it once per game under Controller → Templates. Also a [StarCraft layout](STARCRAFT.md) (knob 4, trackball = mouse; new, not yet played on a MAX) |
| ES-DE | Nothing needed on knob 3 |

## What has been tested
All three button maps were measured on a MAX, except mode 4's plunger and player 1's X and Y, which are carried over from mode 3.

| System | State |
|---|---|
| **Bazzite** | These are the settings the KaoticBPR arcade runs. The script was tested on a copy of them |
| **Windows** | Script tested on Windows 11 with sample settings folders, **not yet with a MAX plugged in** |
| **SteamOS / other Linux** | Same script as Bazzite, not tested |
| **macOS** | Not tested |

On Windows and macOS, check flippers, plunger and nudge on one table first. If something is off, use undo and open an issue.

## Run it again?
Only after an X-Arcade firmware update, after reinstalling one of the programs, or for a newer version of this kit.

## Options
`--only vpx,retroarch,mame,esde,steam` · `--vpx-ini` · `--vpx-device` · `--retroarch-dir` · `--mame-dir` · `--esde-dir` · `--steam-dir`
(Windows: `-Only`, `-VpxIni`, `-VpxDevice`, `-RetroArchDir`, `-MameDir`, `-EsdeDir`, `-SteamDir`)

**ES-DE on knob 5 (Linux, optional):** start ES-DE through `extras/esde-knob5.sh` and the MAX also works in its menus in
VPX mode. Your Visual Pinball launch script must then run `unset SDL_GAMECONTROLLERCONFIG` first.

<details><summary>Files in this folder</summary>

| File | Job |
|---|---|
| `Map-XArcade.cmd`, `map-xarcade.ps1` | the script for Windows |
| `map-xarcade.sh`, `map-xarcade.command`, `map_xarcade.py` | the script for Linux, SteamOS, Bazzite and macOS |
| `payload/mapping.json` | controller id, button numbers, Visual Pinball layout |
| `payload/retroarch/`, `payload/mame/`, `payload/steam/`, `payload/esde/` | the settings for each program |
</details>
