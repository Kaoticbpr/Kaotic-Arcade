# Online lobby on top of Iconic's code system

Goal: replace "host reads out a code, friend types it in" with **rooms**.
A host creates a room, and other Iconic owners browse the rooms and join to
**play** or **spectate**. Owners install a small add-on. Must-haves: lobbies,
rollback netcode, spectate.

Approach: keep Iconic's own netplay for the match itself and build the lobby
around its online code. Prior proof that the stock front end can be extended:
ROMs were already added to the Iconic stock menu and worked.

## What we found (2026-11-29, launcher SF2WW/A2 0.9.31)

Sources: `tools/inspect-online.sh survey`, `strings` on the stock launcher and
emulator, and two host captures (run A: let the code time out; run A2:
Continue waiting, then host again). Raw output is in `backups/inspect-*`
(git-ignored; it holds IP addresses). **No join has been captured yet.**

### Who does what

- **Menu program** (`usr/lib/launcher/launcher`, Free Pascal/Lazarus) owns the
  whole code flow. It calls Iconic's lobby API by running `curl`, writes each
  reply to `apicall.json` in its working directory
  (`~/.local/share/launcher/`, removed again afterwards) and **logs the reply
  to `/var/log/capcom-launcher.log`**.
- **Emulator** (`usr/lib/arcadia/arcadia`, Arcadia20XX by Dead Signal Labs) is
  then started for a direct peer-to-peer GGPO match. It is not RetroArch.

### Lobby API (Iconic, Google Cloud Run, `https://restapi-blf3uagfjq-ew.a.run.app`)

| Menu action | Request |
|---|---|
| Host game | `POST /Lobby?version=0.9.31&game=capcom/mswordu&internalIp=<LAN IP>` |
| Host waits for a joiner | `GET /Lobby/wait/<code>` (long poll) |
| Join game | `GET /Lobby/<code>?internalIp=<LAN IP>` |
| Joiner checks the lobby | `GET /Lobby/status/<code>?internalIp=<LAN IP>` |
| Cancel | `DELETE /Lobby/<code>` (in the binary; not seen when choosing No) |
| Problem report | `PUT /Lobby/Report/` (zip upload) |

Host reply, as logged (addresses removed):

```json
{"code":"WTGEXL","ip":"<public IP>","player2Ip":null,"internalIp":"<LAN IP>",
 "internalPlayer2Ip":null,"version":"0.9.31","createdAt":"2026-11-29T20:19:53Z",
 "game":"capcom/mswordu","status":"Waiting","isInternal":false,"port":0}
```

So the code is **6 capital letters** (not digits), it is the lobby's ID on
Iconic's server, and the server stores the host's public and LAN addresses
with it. A joiner fills in `player2Ip`; `isInternal` looks like the same-LAN case.

### The match

The menu then starts Arcadia with fixed GGPO options:

```
host:   --ggpo --ggpo-player 1 --ggpo-local-port 8697 --ggpo-peer <joiner>:8698 --ggpo-frame-delay 4
joiner: --ggpo --ggpo-player 2 --ggpo-local-port 8698 --ggpo-peer <host>:8697   --ggpo-frame-delay 4
```

- **GGPO rollback** ("GGPO-1.0.0-arcadia"), 4 frames of input delay, desync
  checks from RAM checksum lists.
- Direct UDP between the cabinets. Arcadia tries **NAT-PMP** to open the port
  on the router; there are no signs of STUN or hole punching.
- Arcadia waits 30 s for the peer to connect ("Timed out waiting for netplay
  connection after 30 seconds"). This is probably where the "30 seconds" idea
  came from; it is not the code's lifetime.
- Arcadia also has an **arcRelay** mode (`--relay-create`, `--relay-join`,
  hex room IDs, `CREATE_ROOM`/`JOIN_ROOM`/`LEAVE_ROOM`), but it can't be mixed
  with `--ggpo`, and the 0.9.31 menu never uses it.

### Timing (runs A and A2)

| Time (UTC) | Event |
|---|---|
| 20:19:49 | Host game → `POST`; reply with code `WTGEXL` after ~5 s |
| 20:19:55–20:20:55 | `wait/WTGEXL` held for exactly **60 s**, then curl exit 22 (HTTP error). Screen: "The other player did not join yet. Continue waiting?" |
| (user left the prompt open ~5 min) | |
| 20:26:13–20:27:13 | Continue waiting = Yes → **same code**, another full 60 s wait. Server still knew `WTGEXL` ~7 min after it was made |
| ~20:27:18 | Continue waiting = No. No `DELETE` was sent |
| 20:27:19 | Host game again → new code `ZYZNHE` in under 1 s. **No cooldown** |

### `online.rbk`

A zlib archive Arcadia reads at match start: a **netplay startup state** per
game (both cabinets start from the same save state) and RAM checksum lists.
Stock is 95 MB; the test copy is 394 MB because the earlier ROM work added
games. A game needs an entry here to be playable online.

## Answers so far

| Question | Answer | Status |
|---|---|---|
| What OS and front end, and is RetroArch underneath? | Debian 12 (Pi OS), Iconic's Lazarus menu + Arcadia20XX (own libretro front end). **No RetroArch.** | Confirmed |
| Where does the code come from? | Iconic's lobby server (`POST /Lobby`). Random 6-letter lobby ID; it does not encode an IP, but the server holds both cabinets' IPs. | Confirmed |
| Can the code be read without the screen? | **Yes**: the full JSON reply (with `code`) is logged to `/var/log/capcom-launcher.log`; the code is also in the `curl` command line while it waits. | Confirmed |
| Can a code be passed in without typing? | Probably. The add-on could call `GET /Lobby/<code>` itself the way the menu does, or skip the menu and start `arcadia --ggpo ... --ggpo-peer <ip>:<port>` directly. | Needs a join test |
| Peer to peer or through Iconic's relay? | **Peer to peer** (GGPO over UDP 8697/8698). The server only pairs the cabinets. arcRelay exists but isn't used. | Confirmed from strings; check in a join capture |
| Third connection as spectator? Code per spectator? | GGPO's spectator backend is built into Arcadia, but **no option starts it**, and the menu only makes 2-player matches. One code = one host + one joiner. | Spectate is **not available** stock |
| Is the timer on the cabinet or the server? | Each **wait** ends after 60 s on the server side (curl gets an HTTP error); the menu then asks "Continue waiting?". The code itself outlived 7 minutes. | Confirmed for the wait; code lifetime not found |
| New code right after one expires, or a cooldown? | **No cooldown**: a new code came back in under 1 s. Choosing No doesn't delete the old code. | Confirmed |
| Does the timer stop once the code is entered? | Unknown. Expect the host's long poll to return once `player2Ip` is set, then Arcadia's 30 s connect window. | Needs a join test |
| Is it rollback? | **Yes**, GGPO with rollback, 4 frames of delay. | Confirmed from strings and arguments; feel it in a real match |

## How the lobby would work (revised)

A code stays valid for minutes and the host's menu just re-polls, so the add-on
doesn't need to race a 30-second clock:

1. Host creates a room in the add-on's lobby. The host's add-on presses Host
   game (virtual controller) and reads the code from the launcher log.
2. The code goes to the lobby server privately (never listed publicly).
3. A joiner picks the room. The lobby sends the code to the joiner's add-on,
   which enters it in Join game (or, if a join test shows it's safe, makes the
   same join request the menu makes).
4. The host's add-on answers "Continue waiting? → Yes" for as long as the room
   is open, and makes a new code if the old one stops working.
5. The match runs on Iconic's GGPO, unchanged.

```
 host add-on: Host game -> reads WTGEXL from capcom-launcher.log -> lobby (private)
 joiner taps Join -> lobby -> joiner add-on enters WTGEXL
 Iconic server pairs them -> both cabinets start Arcadia --ggpo, direct UDP
```

## Spectate: still the open risk

Stock spectating isn't possible: Arcadia has GGPO's spectator code but no way to
start it, and the menu never asks for a third player. Options:

- **Ask Dead Signal Labs / Iconic** for a `--ggpo-spectate` option. The code is
  already in the binary, so this is a small change on their side.
- **Video spectating**: the host's add-on streams its screen to viewers. No
  netplay changes, but it adds delay and upload load on the host cabinet.
- **Our own netplay** for matches that want spectators (e.g. RetroArch netplay),
  while normal matches stay on Iconic's system. Biggest job; needs the same game
  start states that `online.rbk` gives Arcadia.

## Still to test (run B: needs a second Iconic cabinet)

Run `tools/inspect-online.sh capture 240` on the host. Host, choose Continue
waiting = Yes once, **then** have the friend enter the code. That answers:

- whether a code still joins after a 60 s wait has timed out;
- what the joiner's `GET /Lobby/<code>` returns and what Arcadia is started with;
- whether traffic is direct (UDP 8697/8698 to the other cabinet) or relayed;
- how long it takes from entering the code to the match starting;
- how rollback feels.

## Ground rules

- Read-only inspection first. Nothing on the cabinet changes until we know
  how it works.
- Use Iconic's service the way the cabinet already does; no flooding their
  servers, no bypassing their accounts. Don't call their API from tools beyond
  what the cabinet's own menu does.
- The add-on must install and uninstall cleanly and leave Iconic's files as
  they were.
- Don't commit IP addresses or captured logs; they stay in `backups/`.
