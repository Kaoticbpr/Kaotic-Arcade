# TMNT pinball: 90s light show + soft kicker (v1)

Want the **stock game** with a better light show and a gentler kick into the shooter lane? This changes just those two things on the
**Teenage Mutant Ninja Turtles: Battle in the Sewer** pinball machine by Wonderland (game version **v1.1.0**).

**[⬇ Download for Windows (zip, 4 MB)](https://github.com/Kaoticbpr/Kaotic-Arcade/raw/main/downloads/TMNT-Light-Show-and-Soft-Kicker-v1.zip)** · **[⬇ Download for Mac (zip, 4 MB)](https://github.com/Kaoticbpr/Kaotic-Arcade/raw/main/downloads/TMNT-Light-Show-and-Soft-Kicker-v1-Mac.zip)**

## The soft kicker
Wonderland's kick into the shooter lane is so strong that the ball can bounce around in there, or even bounce out. This one starts
gentler:

- **By itself:** the kick starts at **20** instead of Wonderland's 30. There's nothing to set.
- **For every ball:** new, saved, locked and added balls all get the same softer kick.
- **Safety net:** if a ball doesn't reach the lane, the next kick is at Wonderland's 30, about 2 seconds later. If your machine keeps
  needing that, it starts a bit stronger by itself.
- **Your choice:** there's a new **Ball Feeder** row on the **Solenoid Strength** screen in the settings, from 20 to 40.

## The light show
- **What you see:** a 38-second show in the style of 1990s pinball machines, with left-to-right fans, sweeping beams, rings, lane
  chases, group pops and full flashes.
- **When it runs:** by itself, on the main menu and after a game ends. It stops when you start playing.

**What stays stock:** Wonderland's rules, modes, sounds, videos and high scores. Your scores still go to Wonderland's online
leaderboards, as before.

## Which one do I want?

| | [90s light show only](../tmnt-light-show/) | Light show + soft kicker | [Kaotic TMNT](../kaotic-tmnt/) |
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
- **It's a test version.** The light show runs on one real machine as part of Kaotic TMNT, and the kick at 20 has been tried there too.
  The safety net and this installer have only been tested on a PC so far. If you try it, please
  [tell us how it went](https://github.com/Kaoticbpr/Kaotic-Arcade/issues).
- **It only works on game version v1.1.0.** The installer checks first and changes nothing if your version is different.
- **The game is not included.** The zip holds only the changes, and adds them to the game already on your machine.

## What you need
- A Windows PC or a Mac, and a micro-USB **data** cable (not a charge-only cable). Newer Macs only have USB-C, so you may also need an
  adapter.
- The machine in developer mode (steps below).
- Google's free [platform-tools](https://developer.android.com/tools/releases/platform-tools), the Windows or the Mac version. Unzip it so the
  `platform-tools` folder sits next to `Install light show and kicker.bat` (Windows) or `Light show and soft kicker.command` (Mac).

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
3. Double-click `Install light show and kicker.bat` and type **YES** when it asks. Windows may warn you about a file from the internet.
4. Leave the machine and the cable alone until it says it's finished, about 3 minutes.
5. The soft kicker works from the next game on. The light show starts after a minute or two on the main menu. If you still see the old
   pattern, open any menu page, go back, and let the machine sit idle again.

## Install on a Mac
1. Turn the machine on, wait for the main menu, and connect the USB cable. A MacBook may ask to allow an accessory to connect: click
   **Allow**.
2. Double-click `Light show and soft kicker.command`. **The first time, your Mac blocks it**, because this is a fan project and not from a developer
   registered with Apple. Click **Done** (not Move to Trash). Open **System Settings > Privacy & Security**, scroll down, and click
   **Open Anyway** next to its name. You only do this once. If your Mac also blocks `adb`, that's Google's part: allow it the same way.
3. A window with a menu opens. If it asks to use files in your Downloads or Desktop folder, click **Allow**. Type **1**, press Return, and
   type **YES** when it asks.
4. Leave the machine and the cable alone until it says it's finished, about 3 minutes.

**The Mac version is new.** It was tested with a simulated pinball machine on a real Mac, and nobody has used it with a real machine yet.
It does the same steps and checks as the Windows version. If you try it, please
[tell us how it went](https://github.com/Kaoticbpr/Kaotic-Arcade/issues).

## Switching
- **From our light show only:** install this over it.
- **From Kaotic TMNT to this:** install this over it. That takes away the Kaotic rules and modes and leaves the stock game with these
  two changes. If it says your version is unknown, use Kaotic TMNT's own undo first.
- **From this to Kaotic TMNT:** install Kaotic TMNT (installer v9 or newer) over it.

## Undo
Windows: double-click `Undo - original game.bat`. Mac: open `Light show and soft kicker.command` and choose **2**. It puts back the original game, which the installer saved on your machine (about 300 MB), with
its own light pattern and its own kick.

## Good to know
- A game update from Wonderland removes these changes, and this version won't install on a newer game.
- If it says the machine stopped answering over USB, unplug the cable, plug it back in, and run it again.
