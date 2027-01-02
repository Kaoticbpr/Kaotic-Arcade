package com.arcade.frontend;

import android.Manifest;
import android.app.Activity;
import android.content.ComponentName;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.Bundle;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.View;
import android.view.ViewGroup;
import android.widget.FrameLayout;
import android.widget.LinearLayout;

/**
 * The home screen: one card for each cabinet app that is installed, plus EXTRA GAMES.
 *
 * Pictures, all optional, from the KaoticArcade folder:
 *   background.png                 behind everything
 *   art/home/mvc2.png  bigblue.png  yoga.png  extra.png  logo.png
 */
public class MainActivity extends Activity {

    private static final String ENTRY = "com.arcade.activity.legal.LegalActivity";
    private static final String XMEN_ENTRY = "com.arcade.activity.legal.XmenLegalActivity";

    private LinearLayout row;
    private String focused = "mvc2";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        // The installer grants this; asking covers someone who installed the APK by hand.
        if (Build.VERSION.SDK_INT >= 23
                && checkSelfPermission(Manifest.permission.READ_EXTERNAL_STORAGE)
                != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(new String[]{Manifest.permission.READ_EXTERNAL_STORAGE,
                    Manifest.permission.WRITE_EXTERNAL_STORAGE}, 1);
        }
    }

    /** Drawn on every return, so a card pushed in while playing shows up. */
    @Override
    protected void onResume() {
        super.onResume();
        build();
        MenuMusic.setMenuVisible(this, true);
    }

    private void build() {
        Library lib = Cabinet.scan();

        FrameLayout root = new FrameLayout(this);
        root.setBackground(Ui.background(this, lib.picture("", "background")));

        Ui.addLogo(this, root, lib, 330);

        row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        row.setGravity(Gravity.CENTER);
        row.setPadding(Ui.px(this, 12), 0, Ui.px(this, 12), 0);
        root.addView(row, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT,
                Ui.px(this, 520), Gravity.BOTTOM));

        if (installed("com.arcade.bigblue")) {
            appCard(lib, "bigblue", "Street Fighter II\nChampion Edition",
                    "com.arcade.bigblue", ENTRY);
        }
        if (installed("com.arcade")) {
            boolean xmen = hasActivity("com.arcade", XMEN_ENTRY);
            appCard(lib, "mvc2", xmen ? "X-Men '97" : "Marvel vs\nCapcom 2",
                    "com.arcade", xmen ? XMEN_ENTRY : ENTRY);
        }
        if (installed("com.arcade.yoga")) {
            appCard(lib, "yoga", "Street Fighter II\nHyper Fighting",
                    "com.arcade.yoga", ENTRY);
        }
        // Anything else built for this menu: any other app named com.arcade.something.
        for (android.content.pm.PackageInfo p : getPackageManager().getInstalledPackages(0)) {
            String name = p.packageName;
            if (name.startsWith("com.arcade.") && !name.equals(getPackageName())
                    && !name.equals("com.arcade.bigblue") && !name.equals("com.arcade.yoga")) {
                appCard(lib, name.substring("com.arcade.".length()),
                        String.valueOf(p.applicationInfo.loadLabel(getPackageManager())),
                        name, ENTRY);
            }
        }
        card(lib, "extra", "EXTRA\nGAMES", new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                startActivity(new Intent(MainActivity.this, ExtraGamesActivity.class));
            }
        });

        setContentView(root);
        View v = row.findViewWithTag(focused);
        if (v == null) {
            v = row.getChildAt(0);
        }
        v.requestFocus();
    }

    private void appCard(Library lib, String id, String title, final String pkg,
                         final String entry) {
        card(lib, id, title, new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Launcher.go(MainActivity.this, pkg, entry);
            }
        });
    }

    private void card(Library lib, final String id, String title, View.OnClickListener click) {
        FrameLayout c = Ui.tile(this, title, lib.picture("art/home", id), 400, 640,
                new Runnable() {
                    @Override
                    public void run() {
                        focused = id;
                    }
                });
        c.setTag(id);
        c.setOnClickListener(click);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(0, Ui.px(this, 480), 1f);
        row.addView(c, lp);
    }

    private boolean installed(String pkg) {
        try {
            getPackageManager().getPackageInfo(pkg, 0);
            return true;
        } catch (PackageManager.NameNotFoundException e) {
            return false;
        }
    }

    private boolean hasActivity(String pkg, String cls) {
        try {
            getPackageManager().getActivityInfo(new ComponentName(pkg, cls), 0);
            return true;
        } catch (PackageManager.NameNotFoundException e) {
            return false;
        }
    }

    @Override
    public boolean onKeyUp(int keyCode, KeyEvent event) {
        // The stick, Back, the volume rocker and the Start/LIVE block must never confirm a card.
        boolean ignored = (keyCode >= 19 && keyCode <= 22) || keyCode == 4
                || keyCode == 24 || keyCode == 25 || (keyCode > 103 && keyCode <= 110);
        if (!ignored) {
            View v = getCurrentFocus();
            if (v != null) {
                v.performClick();
                return true;
            }
        }
        return super.onKeyUp(keyCode, event);
    }
}
