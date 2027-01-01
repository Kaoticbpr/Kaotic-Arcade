package com.arcade.frontend;

import android.os.Environment;

import java.io.File;
import java.util.ArrayList;
import java.util.List;

/** Where this cabinet keeps things, and the last look at what is on it. */
final class Cabinet {

    /** Where the installer puts libretro cores. */
    static final File CORES = new File("/data/local/tmp/cores");

    private static Library last;

    /** Goes up on every scan, so a screen can tell whether what it drew is out of date. */
    static int generation;

    static File internal() {
        return Environment.getExternalStorageDirectory();
    }

    /** Every mounted microSD card and USB stick: they appear as /storage/XXXX-XXXX. */
    private static List<File> volumes() {
        List<File> out = new ArrayList<File>();
        File[] all = new File("/storage").listFiles();
        if (all != null) {
            java.util.Arrays.sort(all);
            for (File v : all) {
                String n = v.getName();
                if (!n.equals("emulated") && !n.equals("self") && !n.equals("sdcard0")) {
                    out.add(v);
                }
            }
        }
        return out;
    }

    static synchronized Library scan() {
        last = Library.scan(internal(), volumes(), CORES);
        generation++;
        return last;
    }

    static synchronized Library library() {
        return last != null ? last : scan();
    }

    private Cabinet() {
    }
}
