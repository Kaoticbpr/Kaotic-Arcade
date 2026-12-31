# Kaotic TMNT v1.1.0

Fan-made firmware for the **Teenage Mutant Ninja Turtles: Battle in the Sewer** pinball machine by Wonderland, built on game
version **v1.1.0**.

**[⬇ Download the installer (zip, 10 MB)](https://github.com/Kaoticbpr/Kaotic-Arcade/raw/main/downloads/Kaotic-TMNT-v1.1.0-Installer-v9.zip)** · **[Read the game guide](Game-Guide.md)**

> **Online leaderboards:** Kaotic TMNT is custom firmware, so it does **not** post scores to the online leaderboards. Only official
> Wonderland firmware can post to the online leaderboards. [More about this](#your-scores-stay-local)

## New in installer v9
- **Soft kicker:** balls are kicked into the shooter lane at **20** instead of Wonderland's 30, so they bounce around less in there.
  It works by itself, there's nothing to set.
- **Safety net:** if a ball doesn't reach the lane, the next kick is at 30, about 2 seconds later.
- **Ball Feeder setting:** want a different kick? There's a new row on the **Solenoid Strength** screen, from 20 to 40.

The kick at 20 has been tried on one real machine. The safety net has only been tested in simulated games so far, so please
[tell us how it goes](https://github.com/Kaoticbpr/Kaotic-Arcade/issues).

**New in v8:** Sewer Surfin', battles that start when you fully train a turtle, extra balls you earn, and new boss fight pictures. It also
fixed a bug where a saved ball could count as lost, which could even end the game.

## Everything it adds
- **Sewer Surfin'** and the **Bebop & Rocksteady boss fight:** hit both of their targets, then empty their health bar in 45
  seconds. The boss fight has an original song.
- **Battles without holding B:** they start when you fully train a turtle, or when you lock 4 balls with a trained turtle.
- **Ball saves you earn:** no more on/off timer. Roll through both inlanes to relight the side saves, and keep going to light the
  middle one. All of them are on for the first 10 seconds of multiball and battles.
- **Turtle rewards:** fully train a turtle for 30 seconds of Safe, bonus points, an extra ball or double points (triple in
  level 3).
- **Donny's Computer:** each hit switches to the next turtle that still needs training.
- **Smarter B button:** holding B still starts a battle, and now picks a trained turtle for you.
- **High score names with the flippers:** tap a flipper for the next letter or hold it to scroll. A enters the letter,
  B goes back, and END saves your name. The D-pad still works too.
- **Local scores only:** your scores stay on your machine and never go to
  [Wonderland's online leaderboards](#your-scores-stay-local).
- **Soft kicker:** a gentler kick into the shooter lane, with a safety net.
- **90s-style light show**, included in this package ([what it is](#the-90s-style-light-show)).
- **Your own files:** add your own boss song, pictures and attract videos.

The regular battles themselves, the training shots, voices and music stay the same, and so do your high scores and settings.

## Your scores stay local
Kaotic TMNT is custom firmware with its own rules and points, so it doesn't post to Wonderland's online leaderboards. Only official
Wonderland firmware can do that. **From installer v7 on, scores are saved on your machine only.** The part of the game that sends
scores online has been taken out.

- **Please update if you have v6 or older.** Those versions still sent your scores online, like the stock game does, if the machine
  was online and signed in to a Wonderland account.
- Your high scores on the machine work as before, and you can still look at the online leaderboards.
- **Want to post a score online?** Use the official firmware: `Undo - original game.bat` puts the original game back.

## The 90s-style light show
The light show is part of Kaotic TMNT, so there's nothing extra to download or install. It replaces the light pattern the machine
runs while it waits for a player:

- **What you see:** left-to-right fans, sweeping beams, rings, lane chases and full flashes, in the style of the classic 1990s
  pinball machines.
- **When it runs:** by itself, on the main menu and after a game ends. It stops when you start playing, so the lights in your game
  work as usual.
- **Clean start:** lights left on from your last game are cleared first.
- **Want to keep the stock game?** Get the [light show with the soft kicker](../tmnt-light-show-kicker/), or
  [only the light show](../tmnt-light-show/).

## Before you start
- **This is an unofficial fan project.** It isn't made, approved or supported by Wonderland or the owners of TMNT. You use it at
  your own risk, and it could affect your warranty and the support you get for your machine.
- **It's a test version.** So far it has been installed, played and undone on one real machine, which kept its high scores and
  settings. If you try it, please [tell us how it went](https://github.com/Kaoticbpr/Kaotic-Arcade/issues).
- **It only works on game version v1.1.0.** The installer checks first and changes nothing if your version is different.
- **The game is not included.** The zip holds only the changes, and adds them to the game already on your machine.

## What you need
- A Windows PC and a micro-USB **data** cable (not a charge-only cable).
- The machine in developer mode (steps below).
- Google's free [platform-tools for Windows](https://developer.android.com/tools/releases/platform-tools). Unzip it so the
  `platform-tools` folder sits next to `1 - Install Kaotic TMNT.bat`.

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
3. Double-click `1 - Install Kaotic TMNT.bat` and type **YES** when it asks. Windows may warn you about a file from the internet.
4. Leave the machine and the cable alone until it says it's finished, about 3 minutes.

**Updating?** If you have an older Kaotic TMNT (such as v8), our [light show with soft kicker](../tmnt-light-show-kicker/) or our
[light show only](../tmnt-light-show/), just install this one over it. Your
scores, settings and added files stay, and undo still puts the original game back.

## Use your own music, pictures and videos (optional)
1. Put your files in the installer's `My files` folder: one song for the boss fight, one for Sewer Surfin', any of the 7 boss
   pictures, and as many .mp4 attract videos as you like. Without its own song, Sewer Surfin' plays the game's music. Each folder has a short note with the formats and names.
2. Put the machine on the main menu and connect the USB cable.
3. Double-click `2 - Add my music and videos.bat`.

`My files\Boss fight settings.txt` makes the boss fight easier or harder. Only use files you're allowed to use.

## Undo
- `Undo - original game.bat` puts back the original game, which the installer saved on your machine (about 300 MB).
- `Remove my music and videos.bat` removes the files you added, and brings the original boss song and pictures back.
  Leave the cable in until it says Finished.

## Good to know
- An official Wonderland update replaces Kaotic TMNT with the original game.
- If it says the machine stopped answering over USB, unplug the cable, plug it back in, and run it again. If it keeps
  happening, try another USB port or cable.
- **Does the Bebop & Rocksteady fight show only the ooze bar and no characters, or does Sewer Surfin' show only text?** Then the
  pictures are missing. Run `1 - Install Kaotic TMNT.bat` again and type **YES**. It adds only what's missing.
- If the machine isn't back on its main menu a few minutes after installing, turn it off and on once.
