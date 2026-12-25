# StarCraft on the X-Arcade MAX

Play **StarCraft: Remastered** and **StarCraft II** with the trackball as the mouse and the buttons as clicks and commands.
You need your own copy of the games. This is only a Steam controller layout: no game files, and nothing in the games is changed.

> **New, not yet played on a MAX.** The buttons come from the measured mode 4 map, but nobody has tried this layout in a game
> yet. Start with the campaign or a match against the computer.

![StarCraft button map](images/max-starcraft.jpg)

## Set it up
**1. Get the games into Steam.** Steam has to start Battle.net, or the buttons do nothing.

| Computer | Do this |
|---|---|
| **Bazzite / SteamOS** | Install Battle.net through Steam with Proton: [step-by-step guide](https://pimylifeup.com/steam-deck-battle-net-client/) (written for the Steam Deck) |
| **Windows** | Install Battle.net, then in Steam: Add a Game → Add a Non-Steam Game → Battle.net |

**Got the games through Xbox or Game Pass?** They run in Battle.net too. First link your Xbox account to your Battle.net account on
Battle.net's [Connections page](https://account.battle.net/connections). Check that you pick the right one: each Battle.net account
takes only one Xbox account, and changing it has a waiting time. Then install both games from Battle.net.

**2. Add the layout.** Run the [XR MAX script](README.md#run-it-once), then restart Steam. To add only the Steam layouts:
`bash map-xarcade.sh --only steam` (Windows: `Map-XArcade.cmd -Only steam`).

**3. Pick the layout.** Rear **right** knob on **4**. In Steam: Battle.net → Controller icon → current layout → Templates →
**X-Arcade StarCraft** → Apply. Do this once.

**4. Play.** Start Battle.net from Steam, then start StarCraft from there. Signing in needs a keyboard.

In the game's hotkey options, use the **Standard** hotkeys. With Grid or custom hotkeys, the command buttons do something else.

## Buttons
| Control | Does | Sends |
|---|---|---|
| Trackball (21) | Cursor | mouse |
| 5 or 14 | Select. Hold and roll to draw a box | left click |
| 6 or 15 | Move, gather, attack a target | right click |
| 2 or 11 | Attack | A |
| 3 or 12 | Stop | S |
| 17 | Hold position | H |
| 8 / 9 | Build / advanced build (with a worker selected) | B / V |
| 13 | Cancel | Esc |
| 18 | Jump to the last alert | Space |
| Stick 1 | Scroll the map | arrow keys |
| Stick 10: up, right, down, left | Unit groups 1, 2, 3, 4 | 1 2 3 4 |
| Hold 4, or the left middle side button | Queue orders, add units | Shift |
| Hold 7, or the right middle side button | Set a group | Ctrl |
| 20 / 19 | Game menu / Steam menu | F10 / Guide |

Everything else, such as training units, is a click on the command buttons on screen.

## If something is off
| Problem | Try |
|---|---|
| Buttons do nothing, trackball works | Start Battle.net from Steam, and check the layout is applied |
| Buttons do the wrong thing | Rear right knob on **4**, and **Standard** hotkeys in the game |
| Stick 10 picks two groups at once | It was pushed diagonally. In Steam's layout editor, set the right joystick's D-pad to 4-way |
| Groups change on their own | The plunger moves the same input as stick 10. Leave it alone while playing |
| The cursor is too fast or slow | Mouse speed in the game's options |
