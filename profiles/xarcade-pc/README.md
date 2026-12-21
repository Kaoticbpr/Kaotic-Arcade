# X-Arcade setup (PC host + VPX): the rotating KaoticBPR arcade

A mini PC (Bazzite, Steam Game Mode, ES-DE) drives a 43" TV on a rotating mount: landscape for arcade and Steam
games, portrait for Visual Pinball X. Controls are an X-Arcade Arcade2TV-XR MAX (side flippers, spring plunger,
accelerometer nudge, trackball, spinners, shakers); a WLED LED strip around the TV reacts to every game.

![How it works](docs/how-it-works.png)

```
xarcade-pc/
├── install/             # one-click installers: bazzite/install.sh and windows/Setup.cmd
├── CLAUDE.md            # host facts + rules Claude Code follows here
├── machine.env.example  # copy to machine.env and fill in (git-ignored)
├── controls/            # measured X-Arcade maps (green + purple mode, plunger) and the VPX mapping
├── lights/              # WLED strip engine: table colours, flashers, music, rhythm games, screen colours, Fire TV control
├── scripts/             # landscape/portrait rotate switch (hold both flippers 5 s), Steam-menu guard, settings backup
├── vpx/                 # portrait layout generator + TABLES.md (table list with links, no table files)
├── hardware/led-clips/  # 3D-printable channels and gauges for mounting the strip on the TV edge (STL + generators)
├── docs/                # Linux fixes, haptic kit notes, how-it-works diagram
├── emulators/           # RetroArch / ES-DE settings
├── gamelists/           # curated gamelist.xml per system
└── backups/             # local snapshots (git-ignored)
```

## Install
| System | Run | Guide |
|---|---|---|
| **Bazzite** | `install/bazzite/install.sh` (`--haptics`, `--leveler`, `--all`), then `install/bazzite/add-table.sh <folder> "Title (Maker Year)"` | [docs/BAZZITE.md](docs/BAZZITE.md) |
| **Windows 11** | double-click `install/windows/Setup.cmd`, then use the Pinball Table Installer | [docs/WINDOWS.md](docs/WINDOWS.md) |
| **Map your X-Arcade** (any OS, run once) | `install/map/map-xarcade.sh` (Linux/SteamOS/Bazzite), `map-xarcade.command` (Mac), `Map-XArcade.cmd` (Windows) | [install/map/README.md](install/map/README.md) |

The Bazzite installer downloads Visual Pinball X 10.8.1 from its official GitHub release, sets up the folders,
the table installer, tuned graphics and a black DMD, and adds VPX to ES-DE (install EmuDeck/ES-DE first). It is safe
to run again and never deletes tables or ROMs. X-Arcade owners then run `install/bazzite/vpx/vpx-xarcade.sh` once
with VPX closed (start one table first so VPX has logged the X-Arcade's controller id).

## Who can use what
Everything here was built and tested on **Bazzite** only, with EmuDeck's `~/Emulation` layout, ES-DE and Steam
Game Mode. Read each script before running it and change the addresses, LED count and paths for your setup.

| Part | Bazzite | SteamOS | Windows | macOS |
|---|---|---|---|---|
| Pinball installer + table installer | Yes (tested) | Untested, likely | Yes (`install/windows`) | No |
| Lights engine, rotate/portrait scripts, backup | Yes (tested) | Untested, likely with small changes | No (needs PipeWire, evdev, systemd) | No |
| `lights/wled.py`, `lights/tv.py` (Python) | Yes | Yes | Should work, untested | Should work, untested |
| X-Arcade maps, VPX mapping notes | Yes | Yes | Yes | Yes |
| LED channel STL files | Yes | Yes | Yes | Yes |

Settings you must provide: the lights service takes `--wled-ip` and `--leds`
(`lights/govee-vpx.service.example`), `tv.py` reads `TV_IP` and `TV_MAC`, and `scripts/arcade-backup.sh` reads
`WLED_IP`. Nothing private (addresses, accounts, keys) is stored in this repo.

## What's not here
- **No tables, backglasses, ROMs or artwork.** They belong to their authors and ROMs are copyrighted;
  [`vpx/TABLES.md`](vpx/TABLES.md) links where to get each table. Please support the authors.

## Hardware
| Part | Used here |
|---|---|
| PC | Mini PC, AMD Ryzen 7 8745H / Radeon 780M, Bazzite |
| Screen | 43" Hisense Fire TV on a rotating mount (1080p 60 Hz) |
| Controls | X-Arcade Arcade2TV-XR MAX (rear knob 5 = VPX mode, 3 = 2-player XInput), 3 side buttons per side, spring plunger, accelerometer nudge, trackball + 2 spinners, 4 shakers. Earlier builds used the Arcade2TV-XR (`controls/README.md`) |
| Lights | QuinLED Dig2Go (WLED) with a 174-LED strip around the TV, in 3D-printed channels |
| Haptics | bass shaker in the pedestal, fed from the PC's headphone jack ([docs/HAPTICS.md](docs/HAPTICS.md)) |
| Rhythm games | two CRKD guitars (PlayStation mode on Linux), USB mic; YARG, Clone Hero, Guitar Hero World Tour |

Open Claude Code in this folder and see `CLAUDE.md` for the working rules.
