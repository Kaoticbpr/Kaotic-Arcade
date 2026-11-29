# Online lobby on top of Iconic's code system

Goal: replace "host reads out a 6-digit code, friend types it in" with **rooms**.
A host creates a room, and other Iconic owners browse the rooms and join to
**play** or **spectate**. Owners install a small add-on. Must-haves: lobbies,
rollback netcode, spectate.

Approach: keep Iconic's own netplay for the match itself and build the lobby
around its 6-digit code. Prior proof that the stock front end can be extended:
ROMs were already added to the Iconic stock menu and worked.

## How it would work

Stock behaviour: pressing **Host game** shows a 6-digit code that **expires
after about 30 seconds**. So a room can't just list a code and wait; the code
is made only when someone actually joins:

1. Host creates a room in the add-on's lobby. No code exists yet.
2. A joiner picks the room and taps **Play** or **Spectate**.
3. The lobby pushes that to the host's cabinet instantly (WebSocket).
4. The host's add-on presses Iconic's **Host game** (virtual controller),
   reads the fresh code, and sends it to the lobby.
5. The joiner's add-on receives the code and enters it into Iconic's join
   screen. Target: a few seconds end to end, well inside the 30-second window.
6. If the code expires or entry fails, the host's add-on makes a new one and
   tries again. Players don't see this.

```
 joiner taps Join --> lobby --> host add-on presses "Host game"
                                host add-on reads code 123456
 joiner add-on enters 123456 <-- lobby <--+
 match runs on Iconic's own netcode (unchanged)
```

- **Lobby server:** small web service with instant updates. Stores rooms
  (name, game, region, players, spectators, waiting/in match). Codes pass
  through it once and are never shown publicly.
- **Add-on (both sides):** lobby screen, a virtual controller to drive
  Iconic's menu, and a way to read the code (log, file, network, or screen).
  Ideally the code is passed to Arcadia directly instead of typed.

## What the inspection must answer

Run `tools/inspect-online.sh survey`, then `tools/inspect-online.sh capture`
while hosting a code match, and again while joining one. Do one host run where
the code is **left to expire** and Host game is pressed again.

| Question | Why it matters |
|---|---|
| What OS and front end, and is RetroArch underneath? | If it is RetroArch netplay, rollback and spectating already exist. |
| Where does the 6-digit code come from (Iconic server, or encodes an IP)? | Decides how the add-on reads the code. |
| Can the code be read without looking at the screen (log, file, process args)? | Lets the host's room be created automatically. |
| Can a code be passed in without typing (command line, config, socket)? | One-button join instead of simulated typing. |
| Peer to peer or through Iconic's relay? | Latency, and whether more than one extra connection is allowed. |
| Does the netplay accept a third connection as spectator? Does each spectator need its own code? | **Spectate depends on this.** |
| Is the 30-second timer on the cabinet or on Iconic's server? | Decides where expiry is detected. |
| Can a new code be made right after one expires, or is there a cooldown? | Decides how fast retries can be. |
| Does the timer stop once the code is entered? | Decides how much time the joiner side has. |
| Is it rollback? | A must-have; confirm, don't assume. |

## Spectate: the open risk

If Iconic's netplay has no spectator slot, it can't be added from outside.
Then the fallback is a second, add-on-only mode using RetroArch netplay (which
has rollback and spectators) for matches that want spectating, while normal
matches stay on Iconic's code system.

## Ground rules

- Read-only inspection first. Nothing on the cabinet changes until we know
  how it works.
- Use Iconic's service the way the cabinet already does; no flooding their
  servers, no bypassing their accounts.
- The add-on must install and uninstall cleanly and leave Iconic's files as
  they were.
