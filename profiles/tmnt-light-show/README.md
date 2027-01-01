# TMNT pinball: 90s light show only (v2)

Want the **stock game** and just a better light show? This is it. It changes one thing on the **Teenage Mutant Ninja Turtles:
Battle in the Sewer** pinball machine by Wonderland (game version **v1.1.0**): the light pattern it plays while it waits for a player.

**[⬇ Download for Windows (zip, 4 MB)](https://github.com/Kaoticbpr/Kaotic-Arcade/raw/main/downloads/TMNT-90s-Light-Show-v2.zip)** · **[⬇ Download for Mac (zip, 4 MB)](https://github.com/Kaoticbpr/Kaotic-Arcade/raw/main/downloads/TMNT-90s-Light-Show-v2-Mac.zip)**

- **What you see:** a 38-second show in the style of 1990s pinball machines, with left-to-right fans, sweeping beams, rings, lane
  chases, group pops and full flashes.
- **When it runs:** by itself, on the main menu and after a game ends. It stops when you start playing.
- **What stays stock:** everything else. Wonderland's rules, modes, sounds, videos, high scores and settings are not changed.

**New in v2:** lights from your last game no longer stay lit during the show, and copying over USB is more reliable.

## Which one do I want?

| | 90s light show only | [Light show + soft kicker](../tmnt-light-show-kicker/) | [Kaotic TMNT](../kaotic-tmnt/) |
|---|---|---|---|
| 90s-style light show | Yes | Yes | Yes |
| Softer kick into the shooter lane | No | Yes | Yes |
| Rules and modes | Wonderland's stock game | Wonderland's stock game | New rules, rewards and a boss fight |
| Wonderland's online leaderboards | Works as stock | Works as stock | Scores stay on your machine |
| Can be undone | Yes | Yes | Yes |

You only need one of the three.

## Before you start
- **This is an unofficial fan project.** It isn't made, approved or supported by Wonderland or the owners of TMNT. You use it at
  your own risk, and it could affect your warranty and the support you get for your machine.
- **It's a test version.** The show itself runs on one real machine as part of Kaotic TMNT. This stock-game installer has only been
  tested on a PC so far. If you try it, please [tell us how it went](https://github.com/Kaoticbpr/Kaotic-Arcade/issues).
- **It only works on game version v1.1.0.** The installer checks first and changes nothing if your version is different.
- **The game is not included.** The zip holds only the light show, and adds it to the game already on your machine.

## What you need
- A Windows PC or a Mac, and a micro-USB **data** cable (not a charge-only cable). Newer Macs only have USB-C, so you may also need an
  adapter.
- The machine in developer mode (steps below).
- Google's free [platform-tools](https://developer.android.com/tools/releases/platform-tools), the Windows or the Mac version. Unzip it so the
  `platform-tools` folder sits next to `Install light show.bat` (Windows) or `Light show.command` (Mac).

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
3. Double-click `Install light show.bat` and type **YES** when it asks. Windows may warn you about a file from the internet.
4. Leave the machine and the cable alone until it says it's finished, about 3 minutes.
5. Leave the machine idle on the main menu. The show starts after a minute or two. If you still see the old pattern, open any menu
   page, go back, and let the machine sit idle again.

## Install on a Mac
1. Turn the machine on, wait for the main menu, and connect the USB cable. A MacBook may ask to allow an accessory to connect: click
   **Allow**.
2. Double-click `Light show.command`. **The first time, your Mac blocks it**, because this is a fan project and not from a developer
   registered with Apple. Click **Done** (not Move to Trash). Open **System Settings > Privacy & Security**, scroll down, and click
   **Open Anyway** next to its name. You only do this once. If your Mac also blocks `adb`, that's Google's part: allow it the same way.
3. A window with a menu opens. If it asks to use files in your Downloads or Desktop folder, click **Allow**. Type **1**, press Return, and
   type **YES** when it asks.
4. Leave the machine and the cable alone until it says it's finished, about 3 minutes.

**The Mac version is new.** It was tested with a simulated pinball machine on a real Mac, and nobody has used it with a real machine yet.
It does the same steps and checks as the Windows version. If you try it, please
[tell us how it went](https://github.com/Kaoticbpr/Kaotic-Arcade/issues).

**Have the first version of this light show?** Just install this one over it.

## Switching between them
- **From this to the light show + soft kicker:** just install that one over it.
- **From the light show + soft kicker to this:** use its undo first, then install this.
- **From Kaotic TMNT to this:** install this over it. That takes away the Kaotic rules and modes and leaves the stock game with the
  light show. If it says your version is unknown, use Kaotic TMNT's own undo first.
- **From this to Kaotic TMNT:** just install Kaotic TMNT (installer v6 or newer) over it.

## Undo
Windows: double-click `Undo - original lights.bat`. Mac: open `Light show.command` and choose **2**. It puts back the original game, which the installer saved on your machine (about 300 MB).

## Good to know
- A game update from Wonderland removes the light show, and this version won't install on a newer game.
- If it says the machine stopped answering over USB, unplug the cable, plug it back in, and run it again.
