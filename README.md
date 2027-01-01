# Kaotic-Arcade
X-arcade enabled solution with Windows/Linux/Mac based systems using emulation station and VPX standalone. Currently in development for users to have complete and seamless control of all their arcade and pinball needs using their x-arcade Arcade2tv-xr.

## Got an X-Arcade Arcade2TV-XR MAX? Start here
Copy the KaoticBPR button layout to your own Windows, Mac, Linux, Bazzite or SteamOS computer.

- **[⬇ Download the XR MAX controls (zip)](https://github.com/Kaoticbpr/Kaotic-Arcade/raw/main/downloads/XArcade-XR-MAX-Kaotic-Controls.zip)**: only the control settings and the script that applies them
- **[Read what it does and how to run it](profiles/xarcade-max/)**
- **[See the button maps for modes 3, 4 and 5](profiles/xarcade-max/#button-maps-pick-your-mode)**

It is for the **MAX** only (3 buttons on each side, trackball, spinners, plunger), not the older Arcade2TV-XR.
The green **Code → Download ZIP** button gets the whole repo, which you don't need for this.

## Want the whole pinball arcade?
The [X-Arcade PC arcade](profiles/xarcade-pc/) installs Visual Pinball and a game menu for you on **Bazzite** or **Windows 11**, and has a
table installer. Its page explains [what each installer does](profiles/xarcade-pc/#what-each-installer-does) before you run anything.

## Optional: Golden Tee on Linux
Own Golden Tee LIVE but don't have Windows? [This extra kit](profiles/golden-tee-linux/) runs GTee Clubhouse 0.4 on Linux.
**Nothing else here needs it**, and it includes no games. Tested with Golden Tee LIVE 2021 on one Bazzite PC so far.

## Optional: Kaotic TMNT pinball firmware
Own the TMNT pinball machine by Wonderland? [Kaotic TMNT](profiles/kaotic-tmnt/) adds Sewer Surfin', a Bebop & Rocksteady
boss fight, battles that start by themselves, ball saves you earn, turtle rewards, high score names with the flippers and a softer kick into the shooter lane, and can be undone. Unofficial test version, for game version v1.1.0 only. **Nothing else here
needs it.**

**The 90s-style light show is included.** While the machine waits for a player, the playfield lights run fans, sweeping beams, rings,
lane chases and full flashes, like the classic 1990s machines. It's one download and one install.

**Want to keep the stock game?** Get the [light show with the soft kicker](profiles/tmnt-light-show-kicker/): the same light show, plus a gentler
kick into the shooter lane. Or get the [light show only](profiles/tmnt-light-show/). Wonderland's rules, sounds and scores stay as they are.

## Profiles

Each setup is a separate mod with its own folder under `profiles/`:

| Profile | Setup |
|---|---|
| [`xarcade-max`](profiles/xarcade-max/) | **X-Arcade Arcade2TV-XR MAX controls** for any computer: one script, settings only |
| [`xarcade-pc`](profiles/xarcade-pc/) | The rotating KaoticBPR arcade: X-Arcade Arcade2TV-XR MAX, Bazzite mini PC, ES-DE + VPX standalone, portrait pinball, WLED lights |
| [`golden-tee-linux`](profiles/golden-tee-linux/) | Optional: Golden Tee LIVE on Linux through GTee Clubhouse, without Windows. Bring your own games |
| [`kaotic-tmnt`](profiles/kaotic-tmnt/) | Optional: fan-made firmware for the TMNT pinball machine by Wonderland, with a 90s-style light show included, installed from a Windows PC or a Mac |
| [`tmnt-light-show-kicker`](profiles/tmnt-light-show-kicker/) | Optional: the light show and a softer kick into the shooter lane for the TMNT pinball machine by Wonderland. The rules stay stock |
| [`tmnt-light-show`](profiles/tmnt-light-show/) | Optional: only the 90s-style light show for the TMNT pinball machine by Wonderland. The game itself stays stock |
| [`iconic-sf2-pi5`](profiles/iconic-sf2-pi5/) | Iconic Street Fighter II cabinet (Raspberry Pi 5), managed over SSH |
| [`a1up-mvc2`](profiles/a1up-mvc2/) | Arcade1Up Marvel vs Capcom 2 / X-Men '97 cabinet: add your own games and art by microSD card, two players, custom menu (Android, no root) |

Open Claude Code inside a profile folder to work on that setup; its `CLAUDE.md`
holds the device details and rules.
