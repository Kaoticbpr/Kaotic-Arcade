# Online lobby on top of Iconic's code system

Goal: replace "host reads out a 6-digit code, friend types it in" with **rooms**.
A host creates a room, and other Iconic owners browse the rooms and join to
**play** or **spectate**. Owners install a small add-on. Must-haves: lobbies,
rollback netcode, spectate.

Approach: keep Iconic's own netplay for the match itself and build the lobby
around its 6-digit code. Prior proof that the stock front end can be extended:
ROMs were already added to the Iconic stock menu and worked.

## How it would work

```
 host cabinet                    lobby server                     other cabinets
 ------------                    ------------                     --------------
 Iconic makes code 123456  --->  room "KaoticBPR SFA2"  <--- browse rooms
 add-on reads the code           code, game, status,        pick Play / Spectate
                                 players, spectators  --->  add-on enters the code
                                                            into Iconic's join screen
 match runs on Iconic's own netcode (peer to peer, unchanged)
```

- **Lobby server:** small web service. Stores rooms (name, game, code, ping
  region, players, spectators, open/in match). Codes are only handed to
  cabinets running the add-on, never shown publicly.
- **Host add-on:** notices when Iconic creates a code (from a log, a file, the
  process, or its network traffic) and posts the room. Removes the room when
  the match ends.
- **Join add-on:** a room list screen. Choosing a room fetches its code and
  enters it into Iconic's join flow: by calling the join step directly if the
  front end allows it, otherwise by typing the digits as simulated button
  presses.

## What the inspection must answer

Run `tools/inspect-online.sh survey`, then `tools/inspect-online.sh capture`
while hosting a code match, and again while joining one.

| Question | Why it matters |
|---|---|
| What OS and front end, and is RetroArch underneath? | If it is RetroArch netplay, rollback and spectating already exist. |
| Where does the 6-digit code come from (Iconic server, or encodes an IP)? | Decides how the add-on reads the code. |
| Can the code be read without looking at the screen (log, file, process args)? | Lets the host's room be created automatically. |
| Can a code be passed in without typing (command line, config, socket)? | One-button join instead of simulated typing. |
| Peer to peer or through Iconic's relay? | Latency, and whether more than one extra connection is allowed. |
| Does the netplay accept a third connection as spectator? | **Spectate depends on this.** |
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
