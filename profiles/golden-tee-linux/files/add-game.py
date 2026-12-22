#!/usr/bin/env python3
"""Adds a game folder to GTee Clubhouse on Linux. Used by add-game.sh and uninstall.sh."""
import argparse, hashlib, json, os, re, shlex, shutil, subprocess, sys
from pathlib import Path
import xml.etree.ElementTree as ET

GT = Path(os.environ.get("GOLDEN_TEE_HOME") or Path.home() / "Games/GoldenTee")
ROOT = GT / "pfx/drive_c/GTeeClubhouse"
GUI = ROOT / "App/GTee-Clubhouse/app/gui"
WGUI = "C:\\GTeeClubhouse\\App\\GTee-Clubhouse\\app\\gui\\"
ESDE = Path(os.environ.get("ESDE_APPDATA_DIR") or Path.home() / "ES-DE")
SYSTEM = "goldentee"

# Xbox-style buttons. The X-Arcade uses the same names in its Xbox (purple) mode.
CONTROLS = {"coin1": "Back", "start": "Start", "left": "DPadLeft", "right": "DPadRight",
            "spin": "A", "flyBy": "B", "option": "X", "help": "LB"}


def die(text):
    sys.exit("\nStopped: " + text)


def save(path, data):
    tmp = path.with_name(path.name + ".new")
    tmp.write_text(json.dumps(data, indent=2, ensure_ascii=False), encoding="utf-8")
    os.replace(tmp, path)


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def esde_running():
    return any(subprocess.run(["pgrep", "-x", n], capture_output=True).returncode == 0
               for n in ("es-de", "ES-DE", "emulationstatio"))


def rom_dir():
    settings = ESDE / "settings/es_settings.xml"
    if settings.is_file():
        m = re.search(r'name="ROMDirectory" value="([^"]+)"', settings.read_text(encoding="utf-8"))
        if m:
            return Path(m.group(1).replace("~", str(Path.home()), 1) if m.group(1).startswith("~") else m.group(1))
    return Path.home() / "ROMs"


def menu(entry=None, remove=False):
    """Adds (or removes) the Golden Tee system in ES-DE. Other systems are left exactly as they are."""
    if not ESDE.is_dir():
        return "ES-DE was not found, so no menu entry was made."
    if esde_running():
        return "ES-DE IS OPEN: close it and run this again to get the menu entry."
    path, folder = ESDE / "custom_systems/es_systems.xml", rom_dir() / SYSTEM
    text = path.read_text(encoding="utf-8") if path.is_file() else '<?xml version="1.0"?>\n<systemList>\n</systemList>\n'
    block = re.compile(r"[ \t]*<system>\s*<name>" + SYSTEM + r"</name>.*?</system>[ \t]*\n?", re.S)
    new = block.sub("", text)
    if not remove:
        folder.mkdir(parents=True, exist_ok=True)
        name, command = entry
        script = folder / (name + ".sh")
        script.write_text("#!/usr/bin/env bash\nexec " + command + "\n", encoding="utf-8")
        script.chmod(0o755)
        new = new.replace("</systemList>",
            "  <system>\n    <name>" + SYSTEM + "</name>\n    <fullname>Golden Tee</fullname>\n"
            "    <path>%ROMPATH%/" + SYSTEM + "</path>\n    <extension>.sh</extension>\n"
            "    <command label=\"GTee Clubhouse\">/bin/bash %ROM%</command>\n"
            "    <platform>arcade</platform>\n    <theme>arcade</theme>\n  </system>\n</systemList>")
    elif folder.is_dir():
        for script in folder.glob("*.sh"):
            if "golden-tee-launch.sh" in script.read_text(encoding="utf-8", errors="replace"):
                script.unlink()
    try:
        ET.fromstring(new.encode())
    except ET.ParseError:
        return "Your ES-DE systems file looks unusual, so it was not changed."
    if new != text:
        path.parent.mkdir(parents=True, exist_ok=True)
        if path.is_file():
            shutil.copy2(path, path.with_name(path.name + ".before-golden-tee"))
        path.write_text(new, encoding="utf-8")
    return "ES-DE: look for the Golden Tee system."


def main():
    p = argparse.ArgumentParser(prog="add-game.sh")
    p.add_argument("folder", nargs="?")
    p.add_argument("--no-controls", action="store_true", help="do not set up any buttons")
    p.add_argument("--remove-menu", action="store_true", help=argparse.SUPPRESS)
    a = p.parse_args()
    if a.remove_menu:
        if ESDE.is_dir() and esde_running():
            die("ES-DE is open. Close it first, so its Golden Tee entry can be removed too.")
        menu(remove=True)
        return
    if not a.folder:
        die('give the game folder, for example:  bash add-game.sh "$HOME/Downloads/Golden Tee 2021"')
    src = Path(a.folder).expanduser().resolve()
    if src.name == "game.bin":
        src = src.parent
    if not src.is_dir():
        die(f"{src} is not a folder. If it is a zip or 7z, extract it first.")
    bins = [src / "game.bin"] if (src / "game.bin").is_file() else sorted(src.glob("*/game.bin")) or sorted(src.glob("*/*/game.bin"))
    if len(bins) != 1:
        die("no game.bin in that folder." if not bins else "more than one game in that folder. Pick one of:\n  " + "\n  ".join(str(b.parent) for b in bins))
    src = bins[0].parent

    print("Checking which game this is...")
    digest = sha256(bins[0])
    editions = json.loads((GT / "games.json").read_text(encoding="utf-8-sig"))["data"]["editions"]
    game = next((e for e in editions if (e.get("capability") or {}).get("gameSha256") == digest), None)
    if not game:
        die("Clubhouse does not know this version of the game. It needs the exact versions listed on the Clubhouse page.")
    year, edition, title = game["year"], game["id"], game["title"]
    print(f"Found: {title}")
    if game.get("hardware") == "titan":
        print("Note: TITAN games need a strong graphics card. The normal version of the same year runs better.")
    if edition == "silver-strike-bowling-1-01":
        print("Note: in Clubhouse 0.4 this game uses more and more memory and closes after a few minutes.")

    dest = GUI / edition
    if src != dest:
        if (dest / "game.bin").is_file() and sha256(dest / "game.bin") == digest:
            print("The game is already copied.")
        else:
            size = sum(f.stat().st_size for f in src.rglob("*") if f.is_file() and not f.is_symlink())
            print(f"Copying {size / 1e9:.0f} GB (takes no extra space on Btrfs drives such as Bazzite's)...")
            part = GUI / (edition + ".part")
            shutil.rmtree(part, ignore_errors=True)
            if subprocess.run(["cp", "-a", "--reflink=auto", str(src), str(part)]).returncode:
                shutil.rmtree(part, ignore_errors=True)
                die("the copy failed. Is the drive full?")
            shutil.rmtree(dest, ignore_errors=True)
            part.rename(dest)

    library = ROOT / "Data/library.json"
    data = json.loads(library.read_text(encoding="utf-8-sig")) if library.is_file() else {"schemaVersion": 1, "games": {}}
    data.setdefault("games", {})[str(year)] = WGUI + edition + "\\game.bin"
    library.parent.mkdir(exist_ok=True)
    save(library, data)

    cfg = ROOT / "User/games" / (f"{year}.json" if year < 10000 else edition + ".json")
    if not cfg.is_file():
        die(f"Clubhouse has no settings file for this game ({cfg.name}).")
    data = json.loads(cfg.read_text(encoding="utf-8-sig"))
    data["gamePath"] = WGUI + edition
    inputs = data["settings"]["input"]
    if not a.no_controls and not inputs.get("bindings"):       # never replace controls you set yourself
        inputs.update(api="mergedInput", exitBinding={"source": "xInput", "code": "Y"}, exitHoldSeconds=3,
                      bindings={k: {"source": "xInput", "code": v} for k, v in CONTROLS.items()})
        if "input" not in data["overrideSections"]:
            data["overrideSections"].append("input")
    save(cfg, data)

    command = f'{shlex.quote(str(GT / "bin/golden-tee-launch.sh"))} {edition} {year}'
    print("\n" + menu((title.replace("/", "-"), command)))
    print(f"\n{title} is ready. The first start can take several minutes, later ones one to two minutes.")
    print("To start it without ES-DE:  " + command)


main()
