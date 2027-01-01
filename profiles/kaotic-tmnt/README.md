# Kaotic TMNT v1.1.0

Fan-made firmware for the **Teenage Mutant Ninja Turtles: Battle in the Sewer** pinball machine by Wonderland, built on game
version **v1.1.0**.

**[⬇ Download for Windows (zip, 10 MB)](https://github.com/Kaoticbpr/Kaotic-Arcade/raw/main/downloads/Kaotic-TMNT-v1.1.0-Installer-v9.zip)** · **[⬇ Download for Mac (zip, 10 MB)](https://github.com/Kaoticbpr/Kaotic-Arcade/raw/main/downloads/Kaotic-TMNT-v1.1.0-Installer-v9-Mac.zip)** · **[Read the game guide](Game-Guide.md)**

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
- **Want to post a score online?** Use the official firmware: [Undo](#undo) puts the original game back.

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
- A Windows PC or a Mac, and a micro-USB **data** cable (not a charge-only cable). Newer Macs only have USB-C, so you may also need an
  adapter.
- The machine in developer mode (steps below).
- Google's free [platform-tools](https://developer.android.com/tools/releases/platform-tools), the Windows or the Mac version. Unzip it so the
  `platform-tools` folder sits next to `1 - Install Kaotic TMNT.bat` (Windows) or `Kaotic TMNT.command` (Mac).

## Turn on developer mode
1. On the main menu, open **Settings**, then **About Device**.
2. Highlight **S/N** (the serial number). **Be careful: Factory Reset is on the same page.** Don't select it.
3. Press **Left** on the D-pad, then **Right** on the D-pad, then the **A button 7 times**. Do the 7 presses quickly, within
   about five seconds. If nothing happens, start again from Left.
4. The machine restarts by itself, and developer mode is on.

The same steps turn it off again, so only do this once.

## Install on Windows
1. Unzip the whole folder. Don't run it from inside the zip.
2. Turn the machine on, wait for the main menu, and connect the USB cable.
3. Double-click `1 - Install Kaotic TMNT.bat` and type **YES** when it asks. Windows may warn you about a file from the internet.
4. Leave the machine and the cable alone until it says it's finished, about 3 minutes.

## Install on a Mac
1. Turn the machine on, wait for the main menu, and connect the USB cable. A MacBook may ask to allow an accessory to connect: click
   **Allow**.
2. Double-click `Kaotic TMNT.command`. **The first time, your Mac blocks it**, because this is a fan project and not from a developer
   registered with Apple. Click **Done** (not Move to Trash). Open **System Settings > Privacy & Security**, scroll down, and click
   **Open Anyway** next to its name. You only do this once. If your Mac also blocks `adb`, that's Google's part: allow it the same way.
3. A window with a menu opens. If it asks to use files in your Downloads or Desktop folder, click **Allow**. Type **1**, press Return, and
   type **YES** when it asks.
4. Leave the machine and the cable alone until it says it's finished, about 3 minutes.

**The Mac version is new.** It was tested with a simulated pinball machine on a real Mac, and nobody has used it with a real machine yet.
It does the same steps and checks as the Windows version. If you try it, please
[tell us how it went](https://github.com/Kaoticbpr/Kaotic-Arcade/issues).

**Updating?** If you have an older Kaotic TMNT (such as v8), our [light show with soft kicker](../tmnt-light-show-kicker/) or our
[light show only](../tmnt-light-show/), just install this one over it. Your
scores, settings and added files stay, and undo still puts the original game back.

## Use your own music, pictures and videos (optional)
1. Put your files in the installer's `My files` folder: one song for the boss fight, one for Sewer Surfin', any of the 7 boss
   pictures, and as many .mp4 attract videos as you like. Without its own song, Sewer Surfin' plays the game's music. Each folder has a short note with the formats and names.
2. Put the machine on the main menu and connect the USB cable.
3. Windows: double-click `2 - Add my music and videos.bat`. Mac: open `Kaotic TMNT.command` and choose **2**.

`My files\Boss fight settings.txt` makes the boss fight easier or harder. Only use files you're allowed to use.

## Undo
- `Undo - original game.bat` puts back the original game, which the installer saved on your machine (about 300 MB).
- `Remove my music and videos.bat` removes the files you added, and brings the original boss song and pictures back.
  Leave the cable in until it says Finished.
- **On a Mac:** open `Kaotic TMNT.command` and choose **3** (Undo) or **4** (Remove my music and videos).

## Good to know
- An official Wonderland update replaces Kaotic TMNT with the original game.
- If it says the machine stopped answering over USB, unplug the cable, plug it back in, and run it again. If it keeps
  happening, try another USB port or cable.
- **Does the Bebop & Rocksteady fight show only the ooze bar and no characters, or does Sewer Surfin' show only text?** Then the
  pictures are missing. Run the installer again and type **YES**. It adds only what's missing.
- If the machine isn't back on its main menu a few minutes after installing, turn it off and on once.
