# Carrying this mod on

The original author no longer has the cabinet. If you have one, you are the tester. Everything needed to change
the mod is in this folder, and no special tools or AI assistant are required.

## The easiest way to change something

1. **Fork** the repository on GitHub.
2. Edit a file right on the website (pencil icon) and commit.
3. Open the **Actions** tab, pick **Build cabinet package**, and wait a few minutes.
4. Download `KaoticArcade-Cabinet` from the bottom of that run. It holds the installer with your menu app in it.

Nothing to install on your computer. (GitHub asks you to enable Actions the first time in a fork.)

Send your change back with a pull request. Say which cabinet you tried it on.

## Common changes

| I want to... | Edit |
|---|---|
| give a game a proper title, button layout or coin count for everyone | `frontend/src/com/arcade/frontend/Catalog.java`: one line per game |
| change how card folders are read | `Library.java` |
| change the home screen | `MainActivity.java` |
| change the game grid | `ExtraGamesActivity.java` |
| change the drawn control screen | `ControlsView.java` |
| change colors, tiles, brackets | `Ui.java` |
| change how player 2 or coin/start behave | `P2BridgeService.java` |
| change what gets installed | `mod-v2-mvc2/INSTALL.bat` and `mac/INSTALL.command` (same again in `mod-v2-xmen97`) |

Adding one game to the menu for everybody is a single line:

```java
row4("mslug", "Metal Slug");            // 1-4 button game
cps("ssf2t", "Super Street Fighter II Turbo");   // six-button game
mk("mk", "Mortal Kombat");              // Mortal Kombat layout, two coins
```

A player never needs this: `games.txt` on the card does the same for one cabinet.

## Building on your own computer

You need a JDK (17 is fine) and the Android SDK (`build-tools` and any `platforms` version 25 or newer).

```bash
cd frontend
bash test.sh     # checks the card-reading rules; needs only the JDK
bash build.sh    # writes build/Frontend.apk
cd ..
bash package.sh  # writes build/KaoticArcade-Cabinet.zip
```

Install just the menu on a connected cabinet:

```bash
adb install -r frontend/build/Frontend.apk
```

If adb says the signature does not match, run `adb uninstall com.arcade.frontend` and install again, then run the
installer once so the permissions are granted. Your games and pictures are not stored inside the app.

## Publishing a release

Push a tag such as `a1up-v2.1` and the **Build cabinet package** action builds the zip and publishes a release with
the text in `RELEASE-NOTES.md`. Or create a release on the website, and the action attaches the zip to it.

## How it fits together

* The menu is an ordinary Android app set as the home screen. No root.
* Games run in RetroArch, started with the ROM path and core. Cores are pushed to `/data/local/tmp/cores` because
  the shared storage will not run code.
* Player 2 never reaches Android's input system, so `P2BridgeService` reads the control panel from
  `/dev/umidokey` and sends it to RetroArch's network gamepad. See `mod-v2-mvc2/docs/HOW-IT-WORKS.txt`.
* The app ships no artwork. Every picture comes from the player's `KaoticArcade` folder or is drawn in code.
  Please keep it that way, and never commit games, BIOS files, APKs or cores.

## What has and has not been tested

The installer's earlier version and the player-2, coin/start, sound and launch code ran on a real MvC2 cabinet.

**The version 2 menu (card folders, drawn screens, copy to cabinet) has only been built and unit-tested on a
computer. It has not been run on a cabinet.** If you try it, please open an issue saying what worked.

Things to check first:

* home screen cards open MvC2, Big Blue, Yoga Flame and Extra Games
* a game on a microSD card and one on a USB stick both launch
* player 2, coin/start, and holding LIVE to quit
* COPY CARD TO CABINET, then the same game with the card out
* `installer/tools/get-files.ps1` on a clean computer

## What GitHub checks for you

Every push runs, without a cabinet:

* the card-reading tests (`frontend/test.sh`)
* both installers, with the real downloads and a stand-in `adb` (`tests/installer-*`)
* the menu on an emulated Android 7.1 with an SD card (`tests/menu-android.sh`). Open the run and download
  `menu-screenshots` to see your change.

What it cannot check is anything that needs the real cabinet: the control panel, player 2, sound and how well a
game runs.
