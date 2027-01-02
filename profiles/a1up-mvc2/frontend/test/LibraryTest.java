package com.arcade.frontend;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.util.Arrays;
import java.util.List;

/** Checks the card-reading rules on a PC. Run with test.sh; the files are all made up. */
public class LibraryTest {

    private static int failures;

    static void check(String what, boolean ok) {
        if (!ok) {
            failures++;
            System.out.println("FAIL  " + what);
        }
    }

    static File file(File dir, String path, String text) throws IOException {
        File f = new File(dir, path);
        f.getParentFile().mkdirs();
        FileOutputStream o = new FileOutputStream(f);
        o.write(text.getBytes(StandardCharsets.UTF_8));
        o.close();
        return f;
    }

    static Library.Game game(Library lib, String title) {
        for (Library.Game g : lib.games) {
            if (g.title.equals(title)) {
                return g;
            }
        }
        return null;
    }

    public static void main(String[] args) throws Exception {
        File tmp = Files.createTempDirectory("kaotic").toFile();
        File internal = new File(tmp, "internal");
        File card = new File(tmp, "CARD-1234");
        File cores = new File(tmp, "cores");
        internal.mkdirs();
        cores.mkdirs();
        String ka = "KaoticArcade/";

        Library empty = Library.scan(internal, Arrays.<File>asList(), cores);
        check("empty cabinet has no games", empty.games.isEmpty() && empty.roots.isEmpty());

        // Installer's old ROM folder: support and BIOS sets must not become menu entries.
        for (String z : Arrays.asList("sfa2", "sfa2u", "naomi", "neogeo", "mk", "pstone")) {
            file(internal, "roms/" + z + ".zip", "rom-" + z);
        }
        // A card.
        file(card, ka + "games/arcade/pacman.zip", "p");
        file(card, ka + "games/arcade/ggx.zip", "g");
        file(card, ka + "games/arcade/My Homebrew_v2.zip", "h");
        file(card, ka + "games/arcade/qsound.zip", "bios");
        file(card, ka + "games/arcade/readme.txt", "ignore");
        file(card, ka + "games/naomi/somegame.zip", "n");
        file(card, ka + "games/dreamcast/Capcom vs. SNK v1.001 (2000)(Capcom)(US)[!].chd", "c");
        file(card, ka + "games/dreamcast/Virtua Fighter 3tb/track01.bin", "t");
        file(card, ka + "games/dreamcast/Virtua Fighter 3tb/disc.gdi", "d");
        file(card, ka + "games/mame/primrage.zip", "m");
        file(card, ka + "games/snes9x/Homebrew.sfc", "s");
        file(card, ka + "art/PACMAN.PNG", "img");
        file(card, ka + "art/Virtua Fighter 3tb.jpg", "img");
        file(card, ka + "controls/pacman.png", "img");
        file(card, ka + "games/naomi/somegame.png", "beside the rom");
        file(card, ka + "background.jpg", "img");
        file(card, ka + "art/home/mvc2.png", "img");
        file(card, ka + "music.mp3", "snd");
        file(card, ka + "games.txt", "\uFEFF# comment\n"
                + "My Homebrew_v2 = My Game | buttons=4 | coins=2 | labels=Jump,Shoot\n"
                + "somegame = | hide=yes\n"
                + "nothing here = X\n"
                + "pacman = Pac-Man | coins=abc\n");

        List<File> volumes = Arrays.asList(card, new File(tmp, "not-mounted"));
        Library lib = Library.scan(internal, volumes, cores);

        check("SF Alpha 2 listed once", count(lib, "Street Fighter Alpha 2") == 1);
        check("US set is the one shown", game(lib, "Street Fighter Alpha 2").key.equals("sfa2u"));
        check("BIOS sets hidden", game(lib, "naomi") == null && game(lib, "neogeo") == null
                && game(lib, "qsound") == null);
        check("legacy pstone runs on flycast", game(lib, "Power Stone").core.equals("flycast"));
        check("MK wants two coins and MK layout", game(lib, "Mortal Kombat").coins == 2
                && game(lib, "Mortal Kombat").profile == Catalog.PROFILE_MK);
        check("known naomi set in arcade goes to flycast",
                game(lib, "Guilty Gear X").core.equals("flycast"));
        Library.Game mine = game(lib, "My Game");
        check("games.txt title/buttons/coins/labels", mine != null && mine.coins == 2
                && mine.profile == Catalog.PROFILE_ROW4 && mine.labels.length == 2);
        check("games.txt hide", game(lib, "somegame") == null);
        check("unknown games.txt name noted", lib.notes.toString().contains("nothing here"));
        check("bad coins noted", lib.notes.toString().contains("not a number"));
        check("dump name tidied", game(lib, "Capcom vs. SNK") != null);
        Library.Game vf = game(lib, "Virtua Fighter 3tb");
        check("folder game launches the gdi", vf != null && vf.rom.endsWith("disc.gdi"));
        check("art matched by folder name", vf != null && vf.art != null);
        check("art match ignores case", game(lib, "Pac-Man").art != null);
        check("controls picture found", game(lib, "Pac-Man").controls != null);
        check("mame folder uses mamearcade", game(lib, "Primal Rage").core.equals("mamearcade"));
        check("missing core noted", game(lib, "Homebrew") == null
                && lib.notes.toString().contains("snes9x"));
        check("home pictures and music", lib.picture("", "background") != null
                && lib.picture("art/home", "mvc2") != null && lib.music() != null);
        check("catalog games come first, in menu order",
                lib.games.get(0).title.equals("Street Fighter Alpha 2"));

        file(cores, "snes9x_libretro_android.so", "x");
        check("extra core makes its folder work",
                game(Library.scan(internal, volumes, cores), "Homebrew") != null);

        // Copy to the cabinet, then pull the card.
        Library.Copied first = lib.copyToCabinet(null);
        check("copy worked", first.copied > 10 && first.failed == 0 && first.noRoom == 0);
        Library.Copied again = Library.scan(internal, volumes, cores).copyToCabinet(null);
        check("second copy copies nothing", again.copied == 0 && again.already == first.copied);
        Library without = Library.scan(internal, Arrays.<File>asList(), cores);
        check("games survive the card coming out", game(without, "My Game") != null
                && game(without, "Virtua Fighter 3tb") != null
                && game(without, "Pac-Man").art != null);
        Library both = Library.scan(internal, volumes, cores);
        check("no duplicates with card and copy", count(both, "Pac-Man") == 1);
        check("cabinet copy is the one launched", game(both, "Pac-Man").rom.startsWith(
                internal.getAbsolutePath()));

        // Player 1 remaps.
        File retro = new File(tmp, "RetroArch");
        Library.Game row4 = game(lib, "My Game");
        Library.writeRemap(retro, row4);
        File rmp = new File(retro, "config/remaps/FinalBurn Neo/My Homebrew_v2.rmp");
        check("4-button remap written", rmp.isFile() && new String(
                Files.readAllBytes(rmp.toPath()), StandardCharsets.UTF_8)
                .contains("input_player1_btn_x = \"8\""));
        row4.profile = Catalog.PROFILE_CPS;
        Library.writeRemap(retro, row4);
        check("our remap removed again", !rmp.exists());
        file(retro, "config/remaps/FinalBurn Neo/My Homebrew_v2.rmp", "someone's own\n");
        Library.writeRemap(retro, row4);
        check("a hand-made remap is left alone", rmp.isFile());

        file(card, ka + "bios/dc_boot.bin", "boot");
        file(card, ka + "bios/neogeo.zip", "neo");
        file(card, ka + "bios/notes.txt", "no");
        File system = new File(tmp, "system");
        Library.scan(internal, volumes, cores).installBios(system);
        check("BIOS files land where cores look", new File(system, "dc/dc_boot.bin").isFile()
                && new File(system, "neogeo.zip").isFile()
                && !new File(system, "notes.txt").exists());

        check("shipped button names", game(lib, "Mortal Kombat").labels[5].equals("Block")
                && game(lib, "Street Fighter Alpha 2").labels[0].equals("Light Punch")
                && game(lib, "Pac-Man").labels[0].length() == 0);
        for (Library.Game g : lib.games) {
            check("six labels for " + g.title, g.labels == null || g.key.equals("My Homebrew_v2")
                    || g.labels.length == 6);
        }

        file(card, ka + "games/dreamcast/Soul Calibur (USA).chd", "sc");
        Library dc = Library.scan(internal, volumes, cores);
        Library.Game sc = game(dc, "Soul Calibur");
        File ra = new File(tmp, "ra");
        file(ra, "config/Flycast/Flycast.opt", "reicast_enable_dsp = \"disabled\"\n"
                + "reicast_auto_skip_frame = \"some\"\nreicast_fog = \"enabled\"\n");
        Library.writeOptions(ra, sc);
        File opt = new File(ra, "config/Flycast/Soul Calibur (USA).opt");
        String written = new String(Files.readAllBytes(opt.toPath()), StandardCharsets.UTF_8);
        check("Soul Calibur gets sound and smooth frames",
                written.contains("reicast_enable_dsp = \"enabled\"")
                && written.contains("reicast_auto_skip_frame = \"disabled\"")
                && written.contains("reicast_fog = \"enabled\""));
        Library.writeOptions(ra, game(dc, "Capcom vs. SNK"));
        check("other games keep the shared settings",
                ra.toPath().resolve("config/Flycast").toFile().list().length == 2);

        System.out.println(failures == 0 ? "all library tests passed" : failures + " FAILED");
        System.exit(failures == 0 ? 0 : 1);
    }

    static int count(Library lib, String title) {
        int n = 0;
        for (Library.Game g : lib.games) {
            if (g.title.equals(title)) {
                n++;
            }
        }
        return n;
    }
}
