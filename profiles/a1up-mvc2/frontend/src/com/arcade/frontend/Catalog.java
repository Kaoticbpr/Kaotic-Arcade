package com.arcade.frontend;

import java.util.Arrays;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;

/**
 * What the menu knows about common ROM set names: a proper title, which core runs it, which
 * button layout it wants and how many credits it needs. Names only -- no game data.
 *
 * A set that is not listed still works; it just gets its file name as a title and the six-button
 * layout, and games.txt can change either.
 */
final class Catalog {

    /** Button layouts. Player 1 gets these from a remap file, player 2 from P2BridgeService. */
    static final int PROFILE_CPS = 0;   // six buttons, RetroArch's default
    static final int PROFILE_ROW4 = 1;  // 1-4 button games: 1 2 3 across the top, 4 bottom-left
    static final int PROFILE_MK = 2;    // Mortal Kombat

    static final class Entry {
        final String title;
        final String core;
        final int profile;
        final int coins;
        final String[] labels;
        final int order;

        Entry(String title, String core, int profile, int coins, String labels, int order) {
            this.title = title;
            this.core = core;
            this.profile = profile;
            this.coins = coins;
            this.labels = labels == null ? null : labels.split(",", -1);
            this.order = order;
        }
    }

    private static final Map<String, Entry> SETS = new LinkedHashMap<String, Entry>();

    private static void add(String set, String title, String core, int profile, int coins,
                            String labels) {
        SETS.put(set, new Entry(title, core, profile, coins, labels, SETS.size()));
    }

    private static void cps(String set, String title) {
        add(set, title, "fbneo", PROFILE_CPS, 1, null);
    }

    private static void row4(String set, String title) {
        add(set, title, "fbneo", PROFILE_ROW4, 1, null);
    }

    private static void mk(String set, String title) {
        add(set, title, "fbneo", PROFILE_MK, 2, null);
    }

    static {
        // The order here is the order these appear in the menu.
        cps("sfa", "Street Fighter Alpha");
        cps("sfa2u", "Street Fighter Alpha 2");
        cps("sfa2", "Street Fighter Alpha 2");
        cps("sfa3u", "Street Fighter Alpha 3");
        cps("sfa3", "Street Fighter Alpha 3");
        cps("sfiii", "Street Fighter III: New Generation");
        cps("sfiii2", "Street Fighter III: 2nd Impact");
        cps("sfiii3", "Street Fighter III: 3rd Strike");
        cps("redearth", "Red Earth");
        row4("cybots", "Cyberbots: Fullmetal Madness");
        row4("punisher", "The Punisher");
        add("pstone", "Power Stone", "flycast", PROFILE_ROW4, 1, null);
        add("ggx", "Guilty Gear X", "flycast", PROFILE_ROW4, 1, null);
        row4("kof98", "The King of Fighters '98");
        row4("garou", "Garou: Mark of the Wolves");
        row4("rbffspec", "Real Bout Fatal Fury Special");
        row4("samsh5sp", "Samurai Shodown V Special");
        row4("svc", "SVC Chaos: SNK vs. Capcom");
        mk("mk", "Mortal Kombat");
        mk("mk2", "Mortal Kombat II");
        mk("mk3", "Mortal Kombat 3");
        mk("umk3", "Ultimate Mortal Kombat 3");
        cps("avsp", "Alien vs. Predator");
        cps("ghouls", "Ghouls'n Ghosts");
        cps("gng", "Ghosts'n Goblins");
        cps("megaman", "Mega Man: The Power Battle");
        cps("megaman2", "Mega Man 2: The Power Fighters");
        add("primrage", "Primal Rage", "mamearcade", PROFILE_CPS, 1, null);
        add("pacman", "Pac-Man", "fbneo", PROFILE_ROW4, 1, ",,,,,");
        add("galaga", "Galaga", "fbneo", PROFILE_ROW4, 1, "Fire,,,,,");
        add("digdug", "Dig Dug", "fbneo", PROFILE_ROW4, 1, "Pump,,,,,");

        // Neo Geo titles need the four-button layout.
        row4("kof94", "The King of Fighters '94");
        row4("kof95", "The King of Fighters '95");
        row4("kof96", "The King of Fighters '96");
        row4("kof97", "The King of Fighters '97");
        row4("kof99", "The King of Fighters '99");
        row4("kof2000", "The King of Fighters 2000");
        row4("kof2001", "The King of Fighters 2001");
        row4("kof2002", "The King of Fighters 2002");
        row4("kof2003", "The King of Fighters 2003");
        row4("samsho", "Samurai Shodown");
        row4("samsho2", "Samurai Shodown II");
        row4("samsho3", "Samurai Shodown III");
        row4("samsho4", "Samurai Shodown IV");
        row4("samsho5", "Samurai Shodown V");
        row4("fatfury1", "Fatal Fury");
        row4("fatfury2", "Fatal Fury 2");
        row4("fatfury3", "Fatal Fury 3");
        row4("fatfursp", "Fatal Fury Special");
        row4("rbff1", "Real Bout Fatal Fury");
        row4("rbff2", "Real Bout Fatal Fury 2");
        row4("lastblad", "The Last Blade");
        row4("lastbld2", "The Last Blade 2");
        row4("mslug", "Metal Slug");
        row4("mslug2", "Metal Slug 2");
        row4("mslug3", "Metal Slug 3");
        row4("mslug4", "Metal Slug 4");
        row4("mslug5", "Metal Slug 5");
        row4("mslugx", "Metal Slug X");
    }

    /** BIOS and device sets. They sit beside games but are not games. */
    private static final Set<String> BIOS = new HashSet<String>(Arrays.asList(
            "neogeo", "naomi", "naomi2", "naomigd", "awbios", "hod2bios", "f355bios",
            "airlbios", "segasp", "pgm", "qsound", "qsound_hle", "stvbios", "decocass",
            "isgsm", "skns", "cchip", "bubsys", "midssio", "msx", "ym2608", "nmk004",
            "namcoc69", "namcoc70", "namcoc75", "tms320c31", "c31boot"));

    /** Sets that only exist to support another one: {hide this, when this is present}. */
    private static final Map<String, String> SUPPORT = new HashMap<String, String>();

    static {
        SUPPORT.put("sfa2", "sfa2u");
        SUPPORT.put("sfa3", "sfa3u");
        SUPPORT.put("avspa", "avsp");
        SUPPORT.put("avspd", "avsp");
        SUPPORT.put("avspj", "avsp");
        SUPPORT.put("avspu", "avsp");
        SUPPORT.put("gnga", "gng");
        SUPPORT.put("gngc", "gng");
    }

    static Entry find(String set) {
        return SETS.get(set.toLowerCase(java.util.Locale.US));
    }

    static boolean isBios(String set) {
        return BIOS.contains(set.toLowerCase(java.util.Locale.US));
    }

    /** The set whose presence means this one is only a support file, or null. */
    static String supports(String set) {
        return SUPPORT.get(set.toLowerCase(java.util.Locale.US));
    }

    private Catalog() {
    }
}
