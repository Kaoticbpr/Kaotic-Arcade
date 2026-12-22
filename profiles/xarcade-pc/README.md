# X-Arcade setup (PC host + VPX): the rotating KaoticBPR arcade

A mini PC (Bazzite, Steam Game Mode, ES-DE) drives a 43" TV on a rotating mount: landscape for arcade and Steam
games, portrait for Visual Pinball X. Controls are an X-Arcade Arcade2TV-XR MAX (side flippers, spring plunger,
accelerometer nudge, trackball, spinners, shakers); a WLED LED strip around the TV reacts to every game.

![How it works](docs/how-it-works.png)

```
xarcade-pc/
├── install/             # pinball installers: bazzite/install.sh and windows/Setup.cmd
├── CLAUDE.md            # host facts + rules Claude Code follows here
├── machine.env.example  # copy to machine.env and fill in (git-ignored)
├── controls/            # X-Arcade button maps: Arcade2TV-XR MAX and the older Arcade2TV-XR
├── lights/              # WLED strip engine: table colours, flashers, music, rhythm games, Fire TV control
├── scripts/             # landscape/portrait rotate switch (hold both flippers 5 s), Steam-menu guard, settings backup
├── vpx/                 # portrait layout generator + TABLES.md (table list with links, no table files)
├── hardware/led-clips/  # 3D-printable channels and gauges for mounting the strip on the TV edge (STL + generators)
├── docs/                # Linux fixes, haptic kit notes, how-it-works diagram
├── emulators/           # RetroArch / ES-DE settings
├── gamelists/           # curated gamelist.xml per system
└── backups/             # local snapshots (git-ignored)
```

## Which part do I need?
| I want... | Use this | Works on |
|---|---|---|
| **My X-Arcade buttons set up** in games I already have | MAX: the [XR MAX controls](../xarcade-max/) (small separate download). Older Arcade2TV-XR: the [control maps](controls/README.md) | MAX: Windows, Bazzite, SteamOS, Linux, macOS |
| **Virtual pinball installed for me** | the **pinball installer** below | Bazzite, Windows 11 |
| **To add a pinball table** I downloaded | the **table installer** (the pinball installer sets it up) | Bazzite, Windows 11 |
| LED lights, rotating screen, haptics | the optional parts below | Bazzite |

You bring the games: no tables, ROMs or backglasses are included.

## What each installer does
**Pinball installer** (run once)
1. Downloads Visual Pinball X 10.9 (Beta 2, the build this arcade runs) from its official GitHub page.
2. Makes the folders for tables, ROMs, music and colors.
3. Sets the graphics, black score display, and backglass position the arcade uses.
4. Installs the ES-DE game menu if you don't have it, and adds pinball to it. An ES-DE you already have (for example from
   EmuDeck) is kept as it is.
5. Windows: puts three shortcuts on the desktop. Bazzite: puts ES-DE in the app menu; right-click it there and pick
   **Add to Steam** to open it from Game Mode.

It never deletes tables, ROMs or the files you downloaded, and you can run it again to update. If you already had Visual Pinball from this kit, the old
version is kept in a folder next to the new one and your settings are copied over.

**Table installer** (once per table): give it the files you downloaded for one table. It sorts the table, backglass, ROM, colors
and music into the right folders, fixes known script problems, makes the menu artwork and adds the table to ES-DE. It tells
you if something is missing, such as the ROM.

**X-Arcade buttons** (run once, after you have started one table): sets flippers, plunger, nudge, start, coin and exit.

## Install
Get **Kaotic-Arcade-…-xarcade-pc.zip** from the [releases page](https://github.com/Kaoticbpr/Kaotic-Arcade/releases/latest), extract it, and open
`profiles/xarcade-pc`. The commands below are run from that folder (Bazzite: Desktop Mode, right-click > Open Terminal Here).

| System | 1. Pinball installer | 2. Add tables | 3. X-Arcade buttons | Full guide |
|---|---|---|---|---|
| **Bazzite** | `bash install/bazzite/install.sh` | `bash install/bazzite/add-table.sh <folder> "Title (Maker Year)"` | `bash install/bazzite/vpx/vpx-xarcade.sh` (finds out if you have the MAX or the older model) | [docs/BAZZITE.md](docs/BAZZITE.md) |
| **Windows 11** | double-click `install/windows/Setup.cmd` | desktop shortcut **Pinball Table Installer** | MAX: `Map-XArcade.cmd` from the [XR MAX controls](../xarcade-max/). Older model: Visual Pinball recognizes it by itself | [docs/WINDOWS.md](docs/WINDOWS.md) |

**Optional on Bazzite:** `install.sh --haptics` sends table sounds to a bass shaker on the headphone jack, `--leveler` evens out
the volume between games, `--all` does both. The LED lights and rotating screen are set up by hand: see `lights/` and
[docs/BAZZITE.md](docs/BAZZITE.md).

## Who can use what
Everything here was built on **Bazzite** (the Windows installer was tested with stand-in downloads, not on a real cabinet yet), with EmuDeck's
`~/Emulation` layout, ES-DE and Steam Game Mode. The installers need no changes. For the lights and rotate scripts, read them first and
set your own addresses, LED count and screen size.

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
