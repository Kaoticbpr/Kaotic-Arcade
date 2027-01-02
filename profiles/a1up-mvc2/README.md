# Arcade1Up Marvel vs Capcom 2 cabinet expansion (Android, no root)

Turns the Arcade1Up **Marvel vs Capcom 2** cabinet (and the **X-Men '97** edition) into a multi-game machine that
plays **your own games with your own art**, from a microSD card, a USB stick or the cabinet's memory, **with
two-player support**. The original MvC2 is not modified, and nothing needs root.

| I want to... | Read |
|---|---|
| **install it** | download `KaoticArcade-Cabinet.zip` from [Releases](https://github.com/Kaoticbpr/Kaotic-Arcade/releases), open `mod-v2-mvc2` (or `mod-v2-xmen97`) and follow `INSTALL-GUIDE.txt` |
| **add games, pictures or music** | [ADD-YOUR-OWN-GAMES](ADD-YOUR-OWN-GAMES.md): put files in a folder and run `ADD-GAMES.bat`, or use a microSD card |
| **change the mod or carry it on** | [CONTRIBUTING](CONTRIBUTING.md): edit on GitHub and it builds for you |

> The new menu (your own games from a card) is built and tested on a computer but **has not been run on a cabinet**.
> The author no longer has one. Reports and fixes are welcome.

The screenshots below are from the earlier version, which had its games and art built in.

![Screens](images/KaoticArcade-Screens-4up.png)

```
a1up-mvc2/
├── mod-v2-mvc2/     # installer for the MvC2 cabinet: INSTALL / UNINSTALL / VERIFY-ROMS (.bat) + mac/ (.command)
├── mod-v2-xmen97/   # the same installer for the X-Men '97 cabinet
├── 3in1/            # the smaller earlier mod: MvC2 + Big Blue + Yoga Flame only
├── crt-filter/      # optional CRT look (light / medium / heavy shaders) + strength switch
├── frontend/        # the menu app: source, build.sh and tests
├── sd-card/         # ready-made KaoticArcade folder to copy onto a card
├── tools/           # build helpers for the install card, screenshots and packages
├── docs/            # INSTALL_GUIDE.txt and REBUILDING.md (how the cabinet family works and how to mod others)
└── images/          # install card and screenshots
```

Each installer folder has its own `README.txt`, `INSTALL-GUIDE.txt` and `docs/` (how it works, control screens
per game, games list).

## What is and is not included
The installer downloads RetroArch, the FinalBurn Neo and Flycast cores and `adb` from their official sources, and
the release zip already holds the menu app. **No games, BIOS files or artwork are included.** Big Blue and Yoga
Flame are optional and come from Arcade1Up cabinets you own (`apk/BigBlue.apk`, `apk/YogaFlame.apk`).

## How the two-player trick works (short)
Only player 1 reaches Android's input system; player 2's controls never do. The cabinet's own panel device carries
both players, so the front-end runs a small service that reads it every 3 ms and forwards it to RetroArch's built-in
network gamepad. Details: `mod-v2-mvc2/docs/HOW-IT-WORKS.txt`.

## Status and disclaimer
The two-player, sound and launch code was tested on the author's MvC2 cabinet; the card-folder menu was not. `docs/REBUILDING.md` covers other cabinets in the same 1Up family: those were
only analysed, not modded. This is an unofficial fan project, not affiliated with Arcade1Up, Capcom or Marvel.
Use it at your own risk; the uninstaller restores the stock setup.
