#!/usr/bin/env python3
"""KaoticBPR X-Arcade mapper - Linux / SteamOS / Bazzite / macOS.  (Windows: Map-XArcade.cmd)

Gives your X-Arcade the KaoticBPR button layout in Visual Pinball X, RetroArch (ES-DE arcade/console games),
MAME, ES-DE itself, and adds the Steam layout. Run it once; it is safe to run again.

  ./map-xarcade.sh                 map everything that is installed
  ./map-xarcade.sh --dry-run       show what would change, change nothing
  ./map-xarcade.sh --only vpx,retroarch,mame,esde,steam
  ./map-xarcade.sh --undo          put back the files from the last run (repeat to step further back)
  Overrides if your folders are not found: --vpx-ini PATH  --vpx-device UID  --retroarch-dir PATH  --mame-dir PATH
                                       --esde-dir PATH  --steam-dir PATH

Run it again only after: an X-Arcade firmware update (VPX sees a new device id), reinstalling/resetting VPX or
RetroArch, or downloading a newer version of this kit.
Every file it changes is first copied to ~/xarcade-map-backup/<date-time>/ ."""
import argparse, json, platform, re, shutil, subprocess, sys, time
from pathlib import Path

KIT = Path(__file__).resolve().parent
PAYLOAD = KIT / "payload"
HOME = Path.home()
OS = "macos" if platform.system() == "Darwin" else "linux"
BACKUPS = HOME / "xarcade-map-backup"
PARTS = ("vpx", "retroarch", "mame", "esde", "steam")

def say(m):  print(f"\n\033[1;36m== {m}\033[0m")
def ok(m):   print(f"   \033[32m✔\033[0m {m}")
def warn(m): print(f"   \033[33m!\033[0m {m}")
def info(m): print(f"     {m}")


# ------------------------------------------------------------------ backup / undo
class Changes:
    """Every write goes through here: the original is backed up once per run and recorded in manifest.json."""
    def __init__(self, dry):
        self.dry, self.files = dry, {}
        self.dir = BACKUPS / time.strftime("%Y-%m-%d_%H%M%S")

    def _keep(self, path: Path):
        key = str(path)
        if key in self.files: return
        self.files[key] = path.exists()
        if path.exists() and not self.dry:
            dst = self.dir / "files" / key.lstrip("/\\").replace(":", "")
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(path, dst)

    def write(self, path: Path, text: str):
        if path.exists() and path.read_text(encoding="utf-8", errors="replace") == text:
            return False
        self._keep(path)
        if not self.dry:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8")
        return True

    def copy(self, src: Path, dst: Path):
        if dst.exists() and dst.read_bytes() == src.read_bytes(): return False
        self._keep(dst)
        if not self.dry:
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, dst)
        return True

    def finish(self):
        if self.dry or not self.files: return
        self.dir.mkdir(parents=True, exist_ok=True)
        (self.dir / "manifest.json").write_text(json.dumps(
            {"kit_version": MAP.get("kit_version"), "os": OS, "files": self.files}, indent=1))
        ok(f"backup of the original files: {self.dir}")

def undo(dry):
    runs = sorted(d for d in BACKUPS.glob("*") if not d.name.endswith(".undone") and (d / "manifest.json").exists()) if BACKUPS.exists() else []
    if not runs: sys.exit("Nothing to undo (no backups in ~/xarcade-map-backup).")
    run = runs[-1]; man = json.loads((run / "manifest.json").read_text())
    say(f"Undoing the run from {run.name}")
    for key, existed in man["files"].items():
        p = Path(key); bk = run / "files" / key.lstrip("/\\").replace(":", "")
        if existed and bk.exists():
            info(f"restore {p}");  dry or shutil.copy2(bk, p)
        elif not existed and p.exists():
            info(f"remove  {p} (was added by the mapper)");  dry or p.unlink()
    if not dry: run.rename(run.with_name(run.name + ".undone"))
    ok("done" if not dry else "dry run: nothing changed")


# ------------------------------------------------------------------ checks
def running(pattern):
    # match the process NAME (not the command line, which could be this script's own --retroarch-dir argument)
    return subprocess.run(["pgrep", "-i", pattern], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0

def refuse_if_open():
    # These rewrite their settings when they exit, which would undo the mapping. Steam may stay open.
    busy = [name for name, pat in (("ES-DE", "^es-de"), ("RetroArch", "^retroarch"), ("Visual Pinball", "^vpinballx"), ("MAME", "^mame"))
            if running(pat)]
    if busy: sys.exit(f"Close {', '.join(busy)} first (they rewrite their settings when they exit), then run this again.")
    ok("ES-DE, RetroArch, MAME and Visual Pinball are closed")

def detect_controller():
    names = MAP["controller"]
    if OS == "linux":
        try: text = Path("/proc/bus/input/devices").read_text()
        except OSError: text = ""
        found = [n for n in re.findall(r'^N: Name="(.*)"', text, re.M)
                 if any(k.lower() in n.lower() for k in names["linux_input_names"])]
    else:
        out = subprocess.run(["system_profiler", "SPUSBDataType"], capture_output=True, text=True).stdout
        found = [l.strip().rstrip(":") for l in out.splitlines()
                 if any(k.lower() in l.lower() for k in names["macos_usb_names"])]
    if found:
        ok(f"controller found: {', '.join(sorted(set(found)))}")
        if not any("MAX" in n for n in found):
            warn("this looks like the older Arcade2TV-XR. This kit is made for the Arcade2TV-XR MAX.")
    else:
        warn("no X-Arcade found. Plug it in (USB) and switch it to controller mode; continuing anyway.")
    info("Rear right knob: 5 (VPX mode) for Visual Pinball, 3 (2-player XInput) for Steam, ES-DE and arcade games.")

def first(paths):
    return next((p for p in paths if p and p.exists()), None)


# ------------------------------------------------------------------ Visual Pinball X
def ini_set(lines, section, key, value):
    sec = re.compile(r"^\[(.+)\]\s*$"); cur = start = None; end = len(lines)
    for i, l in enumerate(lines):
        m = sec.match(l)
        if m:
            if cur == section: end = i; break
            cur = m.group(1)
            if cur == section: start = i
    if start is None:
        lines += ["", f"[{section}]", f"{key} = {value}"]; return
    for i in range(start + 1, end):
        if re.match(rf"^{re.escape(key)}\s*=", lines[i]):
            lines[i] = f"{key} = {value}"; return
    lines.insert(end, f"{key} = {value}")

def vpx_device(ini: Path, override, quiet=False):
    if override: return override.removesuffix("_1").removesuffix("_2")
    log = ini.parent / "vpinball.log"
    uids = re.findall(r"VPX UID: (SDLJoy_[0-9a-fA-F]+)_1", log.read_text(errors="replace")) if log.exists() else []
    known = re.compile(MAP["controller"]["vpx_uid_regex"])   # USB id 32be:20a2 inside SDL's id, any firmware, any OS
    match = [u for u in uids if known.match(u)]
    if match: return match[-1]
    if quiet: return None
    if uids:
        warn("VPX has seen these controllers but none is a known X-Arcade id:")
        for u in sorted(set(uids)): info(u)
        info("Turn the rear right knob to 5, start a table once, quit, and run this again (or use --vpx-device).")
    else:
        warn("VPX has not seen the MAX in VPX mode yet: rear right knob on 5, start any table once, quit, then run this again.")
    return None

def vpx_inis(args):
    if args.vpx_ini: return [Path(args.vpx_ini)] if Path(args.vpx_ini).exists() else []
    base = HOME / (".local/share/VPinballX" if OS == "linux" else "Library/Application Support/VPinballX")
    cands = [base / v / "VPinballX.ini" for v in ("10.9", "10.8")] + [HOME / ".vpinball/VPinballX.ini"]
    return [p for p in cands if p.exists()]

def do_vpx(ch, args):
    say("Visual Pinball X")
    inis = vpx_inis(args)
    if not inis: warn("VPinballX.ini not found (start VPX once first, or use --vpx-ini) - skipped"); return
    dev = None
    for ini in inis:                     # the device id is read from whichever VPX version has seen the MAX
        dev = vpx_device(ini, args.vpx_device, quiet=True)
        if dev: break
    if not dev: dev = vpx_device(inis[0], args.vpx_device)
    if not dev: warn("VPX skipped"); return
    nums = MAP["buttons"][OS]
    fill = lambda s: re.sub(r"\{(\w+)\}", lambda m: {"pad1": dev + "_1"}.get(m[1], str(nums.get(m[1], m[0]))), s)
    sec = MAP["vpx"]["section"]
    for ini in inis:                     # every VPX version installed (10.8 and 10.9 keep separate settings)
        lines = ini.read_text(encoding="utf-8", errors="replace").split("\n")
        for key, val in MAP["vpx"]["settings"]:
            ini_set(lines, sec, fill(key), fill(val))
        changed = ch.write(ini, "\n".join(lines))
        ok(f"{'mapped' if changed else 'already mapped'}: {ini}  (device {dev})")
    info("Pinball needs the rear right knob on 5 (VPX mode).")
    if OS != "linux": warn(f"button numbers for {OS} are not verified yet - test flippers, plunger and nudge on one table")


# ------------------------------------------------------------------ RetroArch (ES-DE arcade / console games)
def cfg_merge(text, pairs):
    lines = text.split("\n")
    for k, v in pairs.items():
        new = f'{k} = "{v}"'
        for i, l in enumerate(lines):
            if re.match(rf"^\s*{re.escape(k)}\s*=", l): lines[i] = new; break
        else: lines.append(new)
    return "\n".join(lines)

def read_pairs(path: Path):
    return dict(re.findall(r'^\s*([\w.]+)\s*=\s*"?(.*?)"?\s*$', path.read_text(), re.M)) if path.exists() else {}

def do_retroarch(ch, args):
    say("RetroArch (arcade and console games in ES-DE)")
    cands = [Path(args.retroarch_dir)] if args.retroarch_dir else (
        [HOME / ".var/app/org.libretro.RetroArch/config/retroarch", HOME / ".config/retroarch",
         HOME / "snap/retroarch/current/.config/retroarch"] if OS == "linux" else
        [HOME / "Library/Application Support/RetroArch"])
    ra = next((p for p in cands if (p / "retroarch.cfg").exists()), None)
    if not ra: warn("RetroArch not found (start it once first, or use --retroarch-dir) - skipped"); return
    src = PAYLOAD / "retroarch/files"
    files = [f for f in src.rglob("*") if f.is_file()] if src.exists() else []
    n = sum(ch.copy(f, ra / f.relative_to(src)) for f in files)
    hot = read_pairs(PAYLOAD / f"retroarch/retroarch.cfg.{OS}.merge")   # hotkeys use raw button numbers -> per OS
    if hot:
        cfg = ra / "retroarch.cfg"
        if ch.write(cfg, cfg_merge(cfg.read_text(errors="replace"), hot)): n += 1
    if not files and not hot: warn("this kit has no RetroArch files yet - skipped"); return
    ok(f"{n} file(s) updated in {ra} ({len(files)} remaps/configs, {len(hot)} hotkey settings)")


# ------------------------------------------------------------------ MAME
def do_mame(ch, args):
    say("MAME")
    cands = [Path(args.mame_dir)] if args.mame_dir else [
        HOME / ".mame", HOME / ".var/app/org.mamedev.MAME/.mame", HOME / "Library/Application Support/mame"]
    root = first(cands)
    if not root: warn("MAME not found (start it once first, or use --mame-dir) - skipped"); return
    n = skipped = 0
    files = sorted((PAYLOAD / "mame/cfg").glob("*.cfg"))
    for f in files:
        text = f.read_text(encoding="utf-8")
        # Only buttons 1-6 are numbered the same everywhere; the rest was measured on Linux.
        if OS != "linux" and re.search(r"JOYCODE_\d_(?!BUTTON[1-6]\b)", text): skipped += 1; continue
        block = re.search(r"<input>.*?</input>", text, re.S).group(0)
        dst = root / "cfg" / f.name
        if dst.exists():                 # keep the user's other settings, replace only the button map
            old = dst.read_text(encoding="utf-8-sig", errors="replace")
            if re.search(r"<input>.*?</input>", old, re.S):
                text = re.sub(r"<input>.*?</input>", lambda m: block, old, count=1, flags=re.S)
            elif "</system>" in old:
                text = old.replace("</system>", "    " + block + "\n    </system>", 1)
        n += ch.write(dst, text)
    ok(f"{n} button map(s) updated in {root / 'cfg'} ({len(files) - skipped} in the kit for this system)")
    if skipped: info(f"{skipped} map(s) left out: their button numbers are only known on Linux.")


# ------------------------------------------------------------------ ES-DE
def do_esde(ch, args):
    say("ES-DE menus")
    root = first([Path(args.esde_dir)] if args.esde_dir else [HOME / "ES-DE", HOME / ".emulationstation"])
    if not root: warn("ES-DE not found (start it once first, or use --esde-dir) - skipped"); return
    src = PAYLOAD / "esde"
    files = [f for f in src.rglob("*") if f.is_file() and f.name != "README.txt"] if src.exists() else []
    if not files: ok("nothing to change: ES-DE recognises the X-Arcade as an Xbox 360 pad by itself"); return
    n = sum(ch.copy(f, root / "settings" / f.relative_to(src)) for f in files)
    ok(f"{n} file(s) updated in {root / 'settings'}")


# ------------------------------------------------------------------ Steam
def do_steam(ch, args):
    say("Steam games")
    lay = PAYLOAD / "steam/layouts.json"
    games = json.loads(lay.read_text()).get("games", []) if lay.exists() else []
    info("Most Steam games read the X-Arcade as an Xbox 360 pad with no setup.")
    if not games: info("(No custom Steam layouts are in this kit yet.)"); return
    roots = [Path(args.steam_dir)] if args.steam_dir else (
        [HOME / ".local/share/Steam", HOME / ".steam/steam", HOME / ".var/app/com.valvesoftware.Steam/.local/share/Steam"]
        if OS == "linux" else [HOME / "Library/Application Support/Steam/Steam.AppBundle/Steam/Contents/MacOS"])
    base = first([r / "controller_base" for r in roots])
    if base:
        n = sum(ch.copy(f, base / "templates" / f.name) for f in sorted((PAYLOAD / "steam/templates").glob("*.vdf")))
        ok(f"{n} layout template(s) added to {base / 'templates'}  (restart Steam to see them)")
    else: warn("Steam not found (or use --steam-dir): layout template not added")
    info("These games need the KaoticBPR layout. Pick it once per game (your current layouts are not touched):")
    info("Steam > the game > Controller icon > current layout > Templates > the name below > Apply.")
    for g in games:
        where = g.get("note") or f"app {g['appid']}"
        info(f"  - {g['name']}  ({where}):  \"{g['layout']}\"")


# ------------------------------------------------------------------ main
def main():
    global MAP
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--dry-run", action="store_true"); ap.add_argument("--undo", action="store_true")
    ap.add_argument("--only", default=",".join(PARTS))
    for o in ("--vpx-ini", "--vpx-device", "--retroarch-dir", "--mame-dir", "--esde-dir", "--steam-dir"): ap.add_argument(o)
    args = ap.parse_args()
    MAP = json.loads((PAYLOAD / "mapping.json").read_text())
    print(f"KaoticBPR X-Arcade mapper {MAP.get('kit_version', '')} ({OS}){'  -- DRY RUN, nothing will change' if args.dry_run else ''}")
    if args.undo:
        refuse_if_open(); undo(args.dry_run); return
    parts = [p.strip() for p in args.only.split(",") if p.strip()]
    bad = set(parts) - set(PARTS)
    if bad: sys.exit(f"unknown part(s): {', '.join(bad)}  (use {', '.join(PARTS)})")
    say("Checking this computer")
    refuse_if_open(); detect_controller()
    ch = Changes(args.dry_run)
    for p in parts: globals()[f"do_{p}"](ch, args)
    ch.finish()
    say("Finished")
    info("You don't need to run this again unless you update the X-Arcade firmware, reinstall VPX/RetroArch,")
    info("or download a newer kit. To put everything back:  ./map-xarcade.sh --undo")

MAP = {}
if __name__ == "__main__":
    main()
