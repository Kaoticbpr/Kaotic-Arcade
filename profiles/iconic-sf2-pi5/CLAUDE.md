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
(`XT-analysis`), not in this repo.

Online system inspected 2026-11-29 (launcher 0.9.31): the menu gets a
6-letter code from Iconic's lobby API via `curl` and logs the reply (with the
code) to `/var/log/capcom-launcher.log`; matches are peer-to-peer GGPO rollback
in Arcadia. No RetroArch, no stock spectating. A join from a second cabinet has
not been captured yet.

Current project: a room/lobby system with play + spectate built on Iconic's
online code. Findings and plan: `docs/online-lobby.md`.

## Connection

- Settings live in `host.env` (copied from `host.env.example`; git-ignored).
- SSH user `capcom` (uid 1000, in `sudo`). Key-based SSH with
  `~/.ssh/id_ed25519_pi` (set `CAB_SSH_KEY` in `host.env`); the owner's
  `~/.ssh/config` also has it as `ssh pi`. Plain `ssh capcom@<ip>` without the
  key is refused. Never store passwords or the IP in the repo.
- `tools/inspect-online.sh` runs in Git Bash. `survey` = one-time look;
  `capture [secs]` = run while hosting/joining (logs connections and the
  `curl`/`arcadia` command lines every second). No `tcpdump` on the cabinet.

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
| Log | `/var/log/capcom-launcher.log` (includes lobby API replies and arcadia command lines) |
| Online flow | menu runs `curl` against Iconic's lobby API (see `docs/online-lobby.md`), then `arcadia --ggpo --ggpo-player 1/2 --ggpo-local-port 8697/8698 --ggpo-peer <ip:port> --ggpo-frame-delay 4` |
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

- [x] Fill in `host.env` (cabinet IP, user `capcom`, `CAB_SSH_KEY`)
- [x] Run `tools/inspect-online.sh survey`
- [x] Host a code match while running `tools/inspect-online.sh capture`
      (run A: let the wait time out; run A2: Continue waiting, then host again)
- [ ] Join a code match (another cabinet) while running
      `tools/inspect-online.sh capture 240`; steps in `docs/online-lobby.md`
- [ ] Record control panel layout / encoder type in `controls/README.md`
- [x] Update this file and `docs/online-lobby.md` with what was found
      (again after the join test)
