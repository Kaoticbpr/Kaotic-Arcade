package com.arcade.frontend;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * The games on this cabinet, read from disk.
 *
 * Content lives in a folder called KaoticArcade, on a microSD card or USB stick, in the cabinet's
 * own memory, or both. Deliberately nothing but java.io, so every rule here can be tested on a PC
 * (see frontend/test).
 */
final class Library {

    static final String FOLDER = "KaoticArcade";

    private static final String[] IMAGES = {".png", ".jpg", ".jpeg", ".webp"};
    private static final String[] AUDIO = {".mp3", ".ogg", ".m4a"};
    private static final List<String> NOT_ROMS = Arrays.asList(
            "png", "jpg", "jpeg", "webp", "txt", "md", "srm", "sav", "state", "cfg", "opt", "rmp",
            "ini", "db", "nfo", "xml", "pdf");

    static final class Game {
        /** File or folder name without extension: what art, controls and games.txt match. */
        final String key;
        final String rom;
        final String core;
        String title;
        int profile = Catalog.PROFILE_CPS;
        int coins = 1;
        int order = Integer.MAX_VALUE;
        boolean hidden;
        /** Labels for the six buttons, top row then bottom row; null means numbered. */
        String[] labels;
        File art;
        File controls;

        Game(String key, String rom, String core) {
            this.key = key;
            this.rom = rom;
            this.core = core;
        }

        String id() {
            return core + ":" + key.toLowerCase(Locale.US);
        }
    }

    /** KaoticArcade folders that exist, cabinet memory first. */
    final List<File> roots = new ArrayList<File>();
    final List<Game> games = new ArrayList<Game>();
    /** Things that were found but left out, in words a player can act on. */
    final List<String> notes = new ArrayList<String>();

    private final File internal;
    private final File pushedCores;
    private final Map<String, Game> byId = new LinkedHashMap<String, Game>();

    private Library(File internal, File pushedCores) {
        this.internal = internal;
        this.pushedCores = pushedCores;
    }

    /**
     * @param internal    the cabinet's shared storage (/storage/emulated/0)
     * @param volumes     every other mounted volume: cards and sticks
     * @param pushedCores where the installer puts libretro cores
     */
    static Library scan(File internal, List<File> volumes, File pushedCores) {
        Library lib = new Library(internal, pushedCores);

        // Cabinet memory first, so a game copied onto the cabinet keeps working once the card
        // comes out.
        File own = new File(internal, FOLDER);
        if (own.isDirectory()) {
            lib.roots.add(own);
        }
        for (File v : volumes) {
            File f = new File(v, FOLDER);
            if (f.isDirectory()) {
                lib.roots.add(f);
            }
        }

        for (File root : lib.roots) {
            for (File system : list(new File(root, "games"))) {
                if (system.isDirectory()) {
                    lib.scanSystem(system);
                }
            }
        }
        // Where the installer has always copied ROMs.
        lib.scanLegacy(new File(internal, "roms"));

        for (Game g : lib.byId.values()) {
            String main = Catalog.supports(g.key);
            if (main != null && lib.byId.containsKey(g.core + ":" + main)) {
                g.hidden = true;
            }
        }
        lib.applyGamesTxt();
        for (Game g : lib.byId.values()) {
            if (!g.hidden) {
                g.art = lib.findImage("art", g);
                g.controls = lib.findImage("controls", g);
                lib.games.add(g);
            }
        }
        Collections.sort(lib.games, new Comparator<Game>() {
            @Override
            public int compare(Game a, Game b) {
                if (a.order != b.order) {
                    return a.order < b.order ? -1 : 1;
                }
                return a.title.compareToIgnoreCase(b.title);
            }
        });
        return lib;
    }

    Game find(String id) {
        for (Game g : games) {
            if (g.id().equals(id)) {
                return g;
            }
        }
        return null;
    }

    // ---------------------------------------------------------------- finding games

    /** Folder names people are likely to use, mapped to the core that runs them. */
    private static String coreFor(String folder) {
        String f = folder.toLowerCase(Locale.US);
        if (f.equals("arcade") || f.equals("fbneo")) {
            return "fbneo";
        }
        if (f.equals("naomi") || f.equals("atomiswave") || f.equals("dreamcast")
                || f.equals("flycast")) {
            return "flycast";
        }
        if (f.equals("mame")) {
            return "mamearcade";
        }
        return f;
    }

    private boolean coreInstalled(String core) {
        return new File(pushedCores, core + "_libretro_android.so").isFile();
    }

    private void scanSystem(File dir) {
        String folder = dir.getName().toLowerCase(Locale.US);
        String core = coreFor(folder);
        boolean known = core.equals("fbneo") || core.equals("flycast")
                || core.equals("mamearcade");
        if (!known && !coreInstalled(core)) {
            if (list(dir).length > 0) {
                notes.add("games/" + dir.getName() + ": no emulator core called \"" + core
                        + "\" is installed");
            }
            return;
        }
        // "arcade" is the drop-everything-here folder: a set the catalog knows goes to its own
        // core wherever the catalog says it runs.
        boolean auto = folder.equals("arcade");
        for (File f : list(dir)) {
            if (f.getName().startsWith(".")) {
                continue;
            }
            if (f.isDirectory()) {
                File disc = discIn(f);
                if (disc != null) {
                    addGame(f.getName(), disc, core, false);
                }
            } else if (isRom(f, core)) {
                addGame(stem(f.getName()), f, core, auto);
            }
        }
    }

    private void scanLegacy(File dir) {
        for (File f : list(dir)) {
            if (f.isFile() && !f.getName().startsWith(".") && isRom(f, "fbneo")) {
                addGame(stem(f.getName()), f, "fbneo", true);
            }
        }
    }

    private static boolean isRom(File f, String core) {
        String ext = extension(f.getName());
        if (core.equals("fbneo") || core.equals("mamearcade")) {
            return ext.equals("zip") || ext.equals("7z");
        }
        if (core.equals("flycast")) {
            return ext.equals("zip") || ext.equals("7z") || ext.equals("chd")
                    || ext.equals("cdi");
        }
        return ext.length() > 0 && !NOT_ROMS.contains(ext);
    }

    /** The file to launch from a one-folder-per-disc game, or null. */
    private static File discIn(File dir) {
        String[] best = {"m3u", "gdi", "cue", "chd", "cdi"};
        File[] files = list(dir);
        for (String want : best) {
            for (File f : files) {
                if (f.isFile() && extension(f.getName()).equals(want)) {
                    return f;
                }
            }
        }
        return null;
    }

    private void addGame(String key, File rom, String folderCore, boolean useCatalogCore) {
        if (Catalog.isBios(key)) {
            return;
        }
        Catalog.Entry e = Catalog.find(key);
        String core = useCatalogCore && e != null ? e.core : folderCore;
        Game g = new Game(key, rom.getAbsolutePath(), core);
        if (byId.containsKey(g.id())) {
            return;
        }
        if (e != null) {
            g.title = e.title;
            g.profile = e.profile;
            g.coins = e.coins;
            g.labels = e.labels;
            g.order = e.order;
        } else {
            g.title = tidy(key);
        }
        byId.put(g.id(), g);
    }

    /** "Capcom vs. SNK v1.001 (2000)(Capcom)(US)[!]" reads better as "Capcom vs. SNK". */
    static String tidy(String name) {
        String s = name.replaceAll("\\([^)]*\\)|\\[[^\\]]*\\]", " ")
                .replaceAll("\\bv\\d+\\.\\d+\\b", " ")
                .replace('_', ' ')
                .replaceAll("\\s+", " ")
                .trim();
        return s.length() == 0 ? name : s;
    }

    // ---------------------------------------------------------------- games.txt

    /**
     * One game per line:  file name = Title | buttons=4 | coins=2 | hide=yes | labels=Fire,Jump
     * The title and every option are optional.
     */
    private void applyGamesTxt() {
        // Cards first, cabinet memory last, so the cabinet's own file has the final say.
        for (int i = roots.size() - 1; i >= 0; i--) {
            File txt = new File(roots.get(i), "games.txt");
            if (!txt.isFile()) {
                continue;
            }
            try {
                BufferedReader in = new BufferedReader(
                        new InputStreamReader(new FileInputStream(txt), "UTF-8"));
                try {
                    String line;
                    while ((line = in.readLine()) != null) {
                        applyLine(line.replace("\uFEFF", "").trim());
                    }
                } finally {
                    in.close();
                }
            } catch (IOException e) {
                notes.add("games.txt could not be read: " + e.getMessage());
            }
        }
    }

    private void applyLine(String line) {
        int eq = line.indexOf('=');
        if (line.startsWith("#") || eq <= 0) {
            return;
        }
        String key = line.substring(0, eq).trim();
        String[] parts = line.substring(eq + 1).split("\\|");
        boolean matched = false;
        for (Game g : byId.values()) {
            if (!g.key.equalsIgnoreCase(key)) {
                continue;
            }
            matched = true;
            if (parts.length > 0 && parts[0].trim().length() > 0) {
                g.title = parts[0].trim();
            }
            for (int p = 1; p < parts.length; p++) {
                applyOption(g, parts[p].trim());
            }
        }
        if (!matched) {
            notes.add("games.txt: no game called \"" + key + "\"");
        }
    }

    private void applyOption(Game g, String option) {
        int eq = option.indexOf('=');
        if (eq <= 0) {
            return;
        }
        String name = option.substring(0, eq).trim().toLowerCase(Locale.US);
        String value = option.substring(eq + 1).trim();
        if (name.equals("buttons")) {
            g.profile = value.equalsIgnoreCase("mk") ? Catalog.PROFILE_MK
                    : value.equals("6") ? Catalog.PROFILE_CPS : Catalog.PROFILE_ROW4;
        } else if (name.equals("coins")) {
            try {
                g.coins = Math.max(1, Math.min(9, Integer.parseInt(value)));
            } catch (NumberFormatException e) {
                notes.add("games.txt: coins for " + g.key + " is not a number");
            }
        } else if (name.equals("hide")) {
            g.hidden = value.equalsIgnoreCase("yes") || value.equalsIgnoreCase("true");
        } else if (name.equals("labels")) {
            g.labels = value.split(",", -1);
        }
    }

    // ---------------------------------------------------------------- pictures and music

    /** art/NAME.png (or controls/NAME.png) in any KaoticArcade folder, else beside the ROM. */
    private File findImage(String sub, Game g) {
        String[] names = {g.key, g.title};
        for (File root : roots) {
            File hit = imageIn(new File(root, sub), names);
            if (hit != null) {
                return hit;
            }
        }
        if (sub.equals("art")) {
            return imageIn(new File(g.rom).getParentFile(), new String[]{g.key});
        }
        return null;
    }

    private final Map<String, Map<String, File>> listed = new HashMap<String, Map<String, File>>();

    /** Case-insensitive, and each folder is only listed once per scan. */
    private File imageIn(File dir, String[] names) {
        if (dir == null) {
            return null;
        }
        Map<String, File> files = listed.get(dir.getPath());
        if (files == null) {
            files = new HashMap<String, File>();
            for (File f : list(dir)) {
                files.put(f.getName().toLowerCase(Locale.US), f);
            }
            listed.put(dir.getPath(), files);
        }
        for (String name : names) {
            for (String ext : IMAGES) {
                File f = files.get(name.toLowerCase(Locale.US) + ext);
                if (f != null && f.isFile()) {
                    return f;
                }
            }
        }
        return null;
    }

    /** A picture that sits at the top of a KaoticArcade folder or under art/home. */
    File picture(String sub, String name) {
        for (File root : roots) {
            File hit = imageIn(sub.length() == 0 ? root : new File(root, sub), new String[]{name});
            if (hit != null) {
                return hit;
            }
        }
        return null;
    }

    /** The player's menu music, or null. */
    File music() {
        for (File root : roots) {
            for (String ext : AUDIO) {
                File f = new File(root, "music" + ext);
                if (f.isFile()) {
                    return f;
                }
            }
        }
        return null;
    }

    // ---------------------------------------------------------------- copying onto the cabinet

    static final class Copied {
        int copied;
        int already;
        int noRoom;
        int failed;
    }

    interface Progress {
        void at(String file);
    }

    /** Copies every KaoticArcade folder on a card or stick into the cabinet's own memory. */
    Copied copyToCabinet(Progress progress) {
        Copied result = new Copied();
        File own = new File(internal, FOLDER);
        for (File root : roots) {
            if (!root.equals(own)) {
                copyTree(root, own, result, progress);
            }
        }
        return result;
    }

    /** Space left for the system: never fill the cabinet to the last byte. */
    private static final long KEEP_FREE = 200L * 1024 * 1024;

    private static void copyTree(File from, File to, Copied result, Progress progress) {
        if (from.getName().startsWith(".")) {
            return;
        }
        if (from.isDirectory()) {
            if (!to.isDirectory() && !to.mkdirs()) {
                result.failed++;
                return;
            }
            for (File f : list(from)) {
                copyTree(f, new File(to, f.getName()), result, progress);
            }
            return;
        }
        if (to.isFile() && to.length() == from.length()) {
            result.already++;
            return;
        }
        if (to.getParentFile().getUsableSpace() < from.length() + KEEP_FREE) {
            result.noRoom++;
            return;
        }
        if (progress != null) {
            progress.at(from.getName());
        }
        // Into a temporary name first: a card pulled halfway must not leave a broken game.
        File part = new File(to.getPath() + ".part");
        try {
            copy(from, part);
            if (to.exists() && !to.delete()) {
                throw new IOException("cannot replace " + to);
            }
            if (!part.renameTo(to)) {
                throw new IOException("cannot rename " + part);
            }
            result.copied++;
        } catch (IOException e) {
            part.delete();
            result.failed++;
        }
    }

    private static void copy(File from, File to) throws IOException {
        InputStream in = new FileInputStream(from);
        try {
            OutputStream out = new FileOutputStream(to);
            try {
                byte[] buf = new byte[1 << 16];
                int n;
                while ((n = in.read(buf)) > 0) {
                    out.write(buf, 0, n);
                }
            } finally {
                out.close();
            }
        } finally {
            in.close();
        }
    }

    // ---------------------------------------------------------------- BIOS files

    /**
     * Puts whatever is in a KaoticArcade/bios folder where the cores look for it, so nobody
     * needs a computer for it. Dreamcast files go in system/dc, everything else in system.
     */
    void installBios(File system) {
        for (File root : roots) {
            for (File f : list(new File(root, "bios"))) {
                String name = f.getName().toLowerCase(Locale.US);
                if (!f.isFile() || name.startsWith(".") || extension(name).equals("txt")) {
                    continue;
                }
                File dir = name.startsWith("dc_") ? new File(system, "dc") : system;
                File to = new File(dir, name);
                if (to.isFile() && to.length() == f.length()) {
                    continue;
                }
                dir.mkdirs();
                try {
                    copy(f, to);
                } catch (IOException e) {
                    to.delete();
                    notes.add("could not install BIOS " + name + ": " + e.getMessage());
                }
            }
        }
    }

    // ---------------------------------------------------------------- player 1 button remaps

    /**
     * Writes (or removes) the RetroArch per-game remap for player 1. Player 2 is remapped by
     * P2BridgeService from the same profile, because RetroArch does not apply remap files to
     * network-gamepad input.
     */
    static void writeRemap(File retroarch, Game g) throws IOException {
        String coreName = g.core.equals("fbneo") ? "FinalBurn Neo"
                : g.core.equals("flycast") ? "Flycast"
                : g.core.equals("mamearcade") ? "MAME" : null;
        if (coreName == null) {
            return;
        }
        File rmp = new File(retroarch, "config/remaps/" + coreName + "/"
                + stem(new File(g.rom).getName()) + ".rmp");
        if (g.profile == Catalog.PROFILE_CPS) {
            // Six-button games use the default. Only remove a file this class would have written.
            if (rmp.isFile()) {
                String now = read(rmp);
                if (now.equals(remap(Catalog.PROFILE_ROW4)) || now.equals(remap(Catalog.PROFILE_MK))) {
                    rmp.delete();
                }
            }
            return;
        }
        rmp.getParentFile().mkdirs();
        OutputStream out = new FileOutputStream(rmp);
        try {
            out.write(remap(g.profile).getBytes("UTF-8"));
        } finally {
            out.close();
        }
    }

    // ---------------------------------------------------------------- per-game emulator settings

    private static final String MARK = "# written by the arcade menu";

    /**
     * Two Dreamcast games stutter and lose sound with the shared settings that suit the rest.
     * For those, write a per-game options file: the shared file with three lines changed.
     */
    static void writeOptions(File retroarch, Game g) throws IOException {
        if (!g.core.equals("flycast")) {
            return;
        }
        File dir = new File(retroarch, "config/Flycast");
        File own = new File(dir, stem(new File(g.rom).getName()) + ".opt");
        String name = (g.title + " " + g.key).toLowerCase(Locale.US).replaceAll("[^a-z]", "");
        boolean fix = name.contains("soulcalibur") || name.contains("projectjustice");
        if (own.isFile() && !read(own).startsWith(MARK)) {
            return;     // somebody's own settings
        }
        File shared = new File(dir, "Flycast.opt");
        if (!fix || !shared.isFile()) {
            own.delete();
            return;
        }
        String text = read(shared)
                .replaceAll("(?m)^reicast_enable_dsp = .*$", "reicast_enable_dsp = \"enabled\"")
                .replaceAll("(?m)^reicast_auto_skip_frame = .*$",
                        "reicast_auto_skip_frame = \"disabled\"")
                .replaceAll("(?m)^reicast_volume_modifier_enable = .*$",
                        "reicast_volume_modifier_enable = \"enabled\"");
        OutputStream out = new FileOutputStream(own);
        try {
            out.write((MARK + "\n" + text).getBytes("UTF-8"));
        } finally {
            out.close();
        }
    }

    static String remap(int profile) {
        // RetroPad ids for the buttons y, x, l, b, a, r.
        int[] to = profile == Catalog.PROFILE_MK
                ? new int[]{0, 1, 10, 8, 9, 11} : new int[]{0, 8, 1, 9, 11, 10};
        String[] from = {"y", "x", "l", "b", "a", "r"};
        StringBuilder s = new StringBuilder();
        s.append("input_libretro_device_p1 = \"1\"\ninput_libretro_device_p2 = \"1\"\n");
        s.append("input_player1_analog_dpad_mode = \"0\"\ninput_player2_analog_dpad_mode = \"0\"\n");
        for (int player = 1; player <= 2; player++) {
            for (int i = 0; i < from.length; i++) {
                s.append("input_player").append(player).append("_btn_").append(from[i])
                        .append(" = \"").append(to[i]).append("\"\n");
            }
        }
        s.append("input_remap_port_p1 = \"0\"\ninput_remap_port_p2 = \"1\"\n");
        return s.toString();
    }

    private static String read(File f) throws IOException {
        InputStream in = new FileInputStream(f);
        try {
            java.io.ByteArrayOutputStream out = new java.io.ByteArrayOutputStream();
            byte[] buf = new byte[4096];
            int n;
            while ((n = in.read(buf)) > 0) {
                out.write(buf, 0, n);
            }
            return out.toString("UTF-8").replace("\r", "");
        } finally {
            in.close();
        }
    }

    // ----------------------------------------------------------------

    private static File[] list(File dir) {
        File[] f = dir.listFiles();
        if (f == null) {
            return new File[0];
        }
        Arrays.sort(f);
        return f;
    }

    static String stem(String name) {
        int dot = name.lastIndexOf('.');
        return dot > 0 ? name.substring(0, dot) : name;
    }

    private static String extension(String name) {
        int dot = name.lastIndexOf('.');
        return dot > 0 ? name.substring(dot + 1).toLowerCase(Locale.US) : "";
    }
}
