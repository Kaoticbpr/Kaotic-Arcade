ADD YOUR OWN GAMES AND PICTURES
===============================

No programming needed. You copy files into folders.

No games, BIOS files or artwork are included. Use files you are allowed to use.


The short version
-----------------
Two ways. Use either, or both.

**With a computer:** in the installer folder, put your files in `KaoticArcade` (and arcade `.zip` files can also
go in `roms`). Run `INSTALL.bat` the first time, or `ADD-GAMES.bat` any time after.
On a Mac, use `mac/INSTALL.command` and `mac/ADD-GAMES.command`.

**With a microSD card:** copy the `KaoticArcade` folder to the top of the card, put your files in it, put the card
in the cabinet and open **EXTRA GAMES**. (A USB stick may also work; not tested.)

A game with no picture shows its name, and a game with no control screen gets one drawn for it.


Which folder do my games go in?
-------------------------------

| Folder | What goes in it | Also needs |
|---|---|---|
| `games/arcade` | arcade `.zip` sets such as `pacman.zip`, `sfa3.zip` | Neo Geo games: `neogeo.zip` in the same folder |
| `games/naomi` | NAOMI and Atomiswave games | `naomi.zip` or `awbios.zip` in the same folder |
| `games/dreamcast` | `.chd` or `.cdi` files, or one folder per game holding its `.gdi` and tracks | `bios/dc_boot.bin` and `bios/dc_flash.bin` (recommended) |
| `games/mame` | MAME `.zip` sets | the MAME core, see "More emulators" |

Arcade sets must keep their standard file names (`mslug.zip`, not `Metal Slug.zip`). The title in the menu can be
anything you like, see `games.txt` below.

The cabinet is not a fast computer. Most 2D arcade games run well; some 3D games are too much for it.


Pictures
--------

| Put it here | Name it | Size that looks good |
|---|---|---|
| `art/` | like the game file: `pacman.zip` -> `art/pacman.png` | a logo on a see-through background, about 500 x 380 |
| `controls/` | like the game file | 1280 x 960 |
| `art/home/` | `mvc2.png`, `bigblue.png`, `yoga.png`, `extra.png` | 400 x 640 |\n| `art/home/logo.png` | replaces the Kaotic Arcade logo at the top | about 900 x 330 |
| `background.png` (top of `KaoticArcade`) | | 1280 x 960 |

`png`, `jpg` and `webp` all work. Very large pictures are shrunk automatically.
For a game in its own folder, name the picture like the folder.

**Menu music:** put `music.mp3` at the top of `KaoticArcade`.


Changing names and buttons: games.txt
-------------------------------------
Open `KaoticArcade/games.txt` in Notepad. One game per line:

    file name = Title | option | option

    pacman = Pac-Man
    mslug = Metal Slug | buttons=4 | labels=Shoot,Jump,Bomb
    mk2 = Mortal Kombat II | buttons=mk | coins=2
    sfa = | hide=yes

| Option | Meaning |
|---|---|
| `buttons=6` | six-button fighting games (the default) |
| `buttons=4` | 1 to 4 button games: buttons 1 2 3 across the top, 4 bottom-left |
| `buttons=mk` | Mortal Kombat |
| `coins=2` | the game wants two credits before Start works |
| `hide=yes` | do not show it |
| `labels=A,B,C` | names on the drawn control screen, top row then bottom row |

The menu already knows the right names and buttons for many popular games.


No card? Use the cabinet's own memory
-------------------------------------
Two ways:

* **From the cabinet:** put a card or USB stick in, open EXTRA GAMES, choose **ADD GAMES** (the last item),
  then **COPY CARD TO CABINET**. When it finishes you can take the card out.
* **From a computer:** put files in the installer's `KaoticArcade` folder and run `ADD-GAMES.bat`.

The cabinet has only a few gigabytes free. Dreamcast games are best left on the card.


It did not show up
------------------
Open **EXTRA GAMES** -> **ADD GAMES**. That screen lists the folders it is reading and notes about anything it
skipped.

* Is the folder called exactly `KaoticArcade`, at the top of the card?
* Is the card formatted FAT32? (exFAT may not be read by this cabinet.)
* `.zip` files go in as they are. Do not unzip arcade sets.
* "Cannot load content" after choosing a game usually means a wrong or incomplete set, or a missing BIOS file.
* Neo Geo games with buttons in a strange order: add `| buttons=4` for that game in `games.txt`.


More emulators
--------------
Put another Android **arm64** libretro core from the
[libretro buildbot](https://buildbot.libretro.com/nightly/android/latest/arm64-v8a/) (unzipped `.so` file) in the
installer's `cores` folder and run the installer again. Then make a folder in `games/` named like the core:

    mamearcade_libretro_android.so   ->  games/mame
    snes9x_libretro_android.so       ->  games/snes9x

Only FinalBurn Neo, Flycast and MAME have been run on this cabinet.
