# Golden Tee on Linux (optional)

Play Golden Tee LIVE and the other [GTee Clubhouse](https://github.com/GTeeClubhouse/gtee-clubhouse-releases) games on a
Linux PC, without Windows. **You don't need this for pinball, MAME or the X-Arcade controls.** It is its own thing.

GTee Clubhouse is made by someone else and only supports Windows. This kit sets it up on Linux and works around the parts
that don't run there. It is unofficial: please don't send Linux problems to the Clubhouse developer.

**Not included:** Clubhouse itself and any games. You need your own legally owned game folders.

**[⬇ Download the kit (zip)](https://github.com/Kaoticbpr/Kaotic-Arcade/raw/main/downloads/Golden-Tee-Linux-Kit.zip)**

## What you need
- A PC with an AMD or NVIDIA graphics card. Tested on Bazzite with a Radeon 780M only. Intel graphics are not supported by Clubhouse.
- 20 GB free for setup (about 7 GB stays in use), plus your games. One game can be 35 GB or more.
- `GTee-Clubhouse-0.4-Beta-Setup.exe` (2.1 GB) from the
  [Clubhouse 0.4 page](https://github.com/GTeeClubhouse/gtee-clubhouse-releases/releases/tag/v0.4.0-beta), saved in your
  Downloads folder. **Get 0.4, not a newer one.** Newer versions are untested on Linux and the installer will refuse them.
- Your extracted game folder, the one with `game.bin` in it.

## Set it up
On Bazzite or a Steam Deck, switch to **Desktop Mode** first. Close ES-DE. Extract the kit, open its
`Golden-Tee-Linux-Kit` folder, right-click an empty spot and choose **Open Terminal Here**. Then:

1. Install Clubhouse. This takes about 5 minutes and never asks for a password:
   ```
   bash install.sh
   ```
2. Add a game. It works out which game it is, copies it and sets up the buttons:
   ```
   bash add-game.sh "/path/to/your game folder"
   ```
3. Start it from the new **Golden Tee** system in ES-DE. Without ES-DE, use the command that step 2 prints at the end.

**The first start can take several minutes** with a black screen while Clubhouse prepares the game. After that it takes one to
two minutes.

## Buttons
| Do this | Xbox controller | X-Arcade (Xbox / purple mode) |
|---|---|---|
| Swing | trackball or mouse | trackball |
| Aim left / right | D-pad | player 1 stick |
| Insert coin | Back / View | the button that sends Back |
| Start | Start / Menu | the button that sends Start |
| Spin | A | A |
| Fly-by | B | B |
| Option | X | X |
| Help | left bumper | left bumper |
| **Quit the game** | **hold Y for 3 seconds** | **hold Y for 3 seconds** |

Always quit with Y so your scores are saved properly. To set up your own buttons, add `--no-controls` in step 2 and edit the
game's file in `~/Games/GoldenTee/pfx/drive_c/GTeeClubhouse/User/games/`.

## Good to know
- **Tested with this kit:** Golden Tee LIVE 2021. Arcade Collection works on the same arcade PC with the same fixes. Other games
  are recognized but untested. The buttons are the ones that PC uses, but have not been tried on other controllers.
- **TITAN versions are heavier.** LIVE 2026 (TITAN) ran at about 32 fps on a Radeon 780M. LIVE 2021 (not TITAN) runs
  smoothly at the game's own 30 fps.
- **Silver Strike Bowling (2004)** closes after a few minutes in Clubhouse 0.4 because it runs out of memory.
- **Online play (ZedNET)** needs Clubhouse 0.5 and a registered Windows PC, so it isn't available here.

## If something goes wrong
- **A game doesn't start:** look at the newest file in `~/Games/GoldenTee/logs/`.
- **It crashed or the power went out:** start the game again. The launcher repairs the score database and keeps a copy in
  `~/Games/GoldenTee/backup/`.
- **No Golden Tee in ES-DE:** close ES-DE and run step 2 again. Nothing is copied twice.

## Remove it
`bash uninstall.sh` deletes `~/Games/GoldenTee`, including the game copies and saved scores. Your own game folders stay.

## What the fixes do
[files/sitecustomize.py](files/sitecustomize.py) is loaded by the Python inside Clubhouse and corrects a few answers that Wine
gives differently from Windows (file permissions, process checks, reading a growing file). It also avoids checking the same
folders thousands of times, which shortens loading. Clubhouse's own program files are not changed, apart from one line in a
Python settings file that lets the fixes load.
