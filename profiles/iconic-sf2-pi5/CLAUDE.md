# Profile: iconic-sf2-pi5

Iconic **Street Fighter Alpha 2** arcade cabinet with a Raspberry Pi 5 inside,
running **Iconic's own arcade front end** (owner confirmed). Claude Code manages
it **over SSH from a local machine** on the same network (cloud sessions cannot
reach the home LAN).

## Status

**Not Batocera.** Raspberry Pi OS (labwc Wayland desktop) running Iconic's
`capcom-launcher.AppImage`. Layout below was seen in an earlier Claude Code
session (2026-11-03) that added ROMs to the stock menu via a test copy and an
`LD_PRELOAD` shim ("xtshim"); that work lives on the owner's Windows PC
(`XT-analysis`), not in this repo. The online system itself has not been
inspected yet: run `tools/inspect-online.sh survey`.

Current project: a room/lobby system with play + spectate built on Iconic's
6-digit online code. See `docs/online-lobby.md`.

## Connection

- Settings live in `host.env` (copied from `host.env.example`; git-ignored).
- SSH user `capcom` (uid 1000, in `sudo`). Use key-based SSH:
  `ssh "$CAB_USER@$CAB_HOST"`. Never store passwords or the IP in the repo.

## Device layout (Iconic / Arcadia20XX)

| What | Path |
|---|---|
| Stock front end | `/home/capcom/capcom-launcher.AppImage` (mounts at `/tmp/.mount_capcom*/` while running) |
| Menu program | `<AppImage>/usr/lib/launcher/launcher` |
| Emulator | `<AppImage>/usr/lib/arcadia/arcadia` ("Arcadia20XX", DeadSignalLabs; runs libretro cores) |
| Cores | `<AppImage>/usr/lib/arcadia/cores/<core>_libretro.so` (`capcom`, `mame_additions`, `flycast_additions`) |
| Online data | `<AppImage>/usr/lib/arcadia/capcom/online.rbk` |
| ROMs | `<AppImage>/usr/lib/roms/<core>/<rom>.zip` |
| User data | `~/.local/share/launcher/`, `~/.local/share/DeadSignalLabs/Arcadia20XX/savedata/` |
| Log | `/var/log/capcom-launcher.log` |
| Autostart | starts `capcom-launcher.AppImage` from the labwc session |
| Mod test copy | `~/xt/squashfs-root/` (unpacked AppImage), helper scripts in `~/xt/` (`try-game.sh`, `stop-game.sh`, `restore-stock.sh`) |

Never change the stock AppImage itself; work on the test copy. Bring the
cabinet back to stock with `~/xt/restore-stock.sh`. Note: shutdown from the
cabinet's own menu stopped working while the test launcher was running; it is
fine on the stock launcher.

## Rules when working on the cabinet

1. **Back up before editing.** Pull any device file you'll change into
   `backups/<YYYY-MM-DD>/` first (backups are git-ignored).
2. **Edit locally, then deploy.** Curated files live in this profile
   (`gamelists/`, `emulators/`, `controls/`); push them with `rsync`/`scp`.
3. **Stop the launcher before swapping files it uses**, then bring it back with
   `~/xt/restore-stock.sh` (it restarts the stock AppImage in the desktop session).
4. **Ask before** Iconic system updates, deleting ROMs, or reboots/shutdowns.
5. Don't commit ROMs, BIOS files, or scraped media — only configs and lists.

## Goals for this cabinet

- Street Fighter / fighting-game focused lineup (CPS1/CPS2/CPS3, Neo Geo,
  Naomi/Atomiswave via Flycast).
- 1 frame of run-ahead on CPS/Neo Geo cores to cut input lag.
- Clean, curated game list (no duplicates, clones hidden, favorites set).

## Online lobby checklist

- [ ] Fill in `host.env` (cabinet IP, user `capcom`)
- [ ] Run `tools/inspect-online.sh survey`
- [ ] Host a code match while running `tools/inspect-online.sh capture`
- [ ] Join a code match (another cabinet) while running `tools/inspect-online.sh capture`
- [ ] Record control panel layout / encoder type in `controls/README.md`
- [ ] Update this file and `docs/online-lobby.md` with what was found
