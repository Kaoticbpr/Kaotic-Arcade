# TMNT pinball: 90s-style light show

Replaces the light pattern the TMNT pinball machine (made by Wonderland, game version **v1.1.0**) plays while it waits for a
player. The new 38-second show is in the style of 1990s pinball machines: a slow left-to-right fan, sweeping beams, rings,
lane chases, group pops and full flashes.

It plays on the main menu and after a game ends. Rules, sounds, videos, high scores and settings are not changed.

**[⬇ Download the light show (zip)](https://github.com/Kaoticbpr/Kaotic-Arcade/raw/main/downloads/TMNT-light-show-v1.zip)**

## Before you start
- **This is an unofficial change made by a fan.** It is not made, approved or supported by Wonderland or the owners of TMNT.
  You use it at your own risk, and it could affect the support you get for your machine.
- **It only works on game version v1.1.0.** The installer checks first and changes nothing if your version is different.
- **The game is not included.** The zip holds only the light show changes, and patches the game already on your machine.
- **Tested on one machine so far**: install, undo and install again, with high scores and settings unchanged.

## What you need
- A Windows PC and a micro-USB **data** cable (not a charge-only cable).
- The machine in developer mode (steps below).
- Google's free [platform-tools for Windows](https://developer.android.com/tools/releases/platform-tools). Unzip it so the
  `platform-tools` folder sits next to `Install light show.bat`.

## Turn on developer mode
1. On the main menu, open **Settings**, then **About Device**.
2. Highlight **S/N** (the serial number). **Be careful: Factory Reset is on the same page.** Don't select it.
3. Press **Left** on the D-pad, then **Right** on the D-pad, then the **A button 7 times**. Do the 7 presses quickly, within
   about five seconds. If nothing happens, start again from Left.
4. The machine restarts by itself, and developer mode is on.

The same steps turn it off again, so only do this once.

## Install
1. Unzip the whole folder. Don't run it from inside the zip.
2. Turn the machine on, wait for the main menu, and connect the USB cable.
3. Double-click `Install light show.bat` and type **YES** when it asks.
4. Leave the machine and cable alone until it says it's finished, about 2 minutes.
5. Leave the machine idle on the main menu. The show starts after about a minute (a couple of minutes after a restart).

## Undo
Double-click `Undo light show.bat`. It puts back the original game, which the installer saved on your machine (in the
`tmnt-lightshow` folder, about 300 MB).

## Good to know
- A game update from Wonderland removes the light show, and this version won't install on a newer game.
- If it says the machine stopped answering over USB, unplug the cable, plug it back in, and run it again.
