package com.arcade.frontend;

import android.app.Activity;
import android.graphics.Color;
import android.os.Bundle;
import android.os.Handler;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.widget.LinearLayout;
import android.widget.TextView;

import java.io.File;

/**
 * Says where games go, what was found, and why anything was left out -- the questions someone
 * has when a game does not show up -- and can copy a card or stick into the cabinet's memory.
 */
public class AddGamesActivity extends Activity {

    private static boolean copying;

    private final Handler handler = new Handler();
    private TextView status;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        build("");
    }

    private void build(String result) {
        Library lib = Cabinet.scan();
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setGravity(Gravity.CENTER_HORIZONTAL);
        root.setBackground(Ui.background(this, lib.picture("", "background_extra")));
        root.setPadding(Ui.px(this, 70), Ui.px(this, 40), Ui.px(this, 70), Ui.px(this, 30));

        root.addView(Ui.label(this, "ADD YOUR OWN GAMES", 48, Ui.GOLD));

        StringBuilder s = new StringBuilder();
        s.append("On a microSD card or USB stick, make this folder:\n\n");
        s.append("KaoticArcade/games/arcade      arcade .zip sets\n");
        s.append("KaoticArcade/games/naomi       NAOMI sets, with naomi.zip\n");
        s.append("KaoticArcade/games/dreamcast   .chd  .cdi  or a folder per game\n");
        s.append("KaoticArcade/art               pictures named like the game\n\n");
        s.append("Games found: ").append(lib.games.size()).append('\n');
        if (lib.roots.isEmpty()) {
            s.append("No KaoticArcade folder found yet.\n");
        }
        for (File f : lib.roots) {
            s.append("Reading ").append(f.getPath()).append('\n');
        }
        s.append("Free on the cabinet: ")
                .append(Cabinet.internal().getUsableSpace() / (1024 * 1024)).append(" MB\n");
        int shown = Math.min(6, lib.notes.size());
        for (int i = 0; i < shown; i++) {
            s.append("Note: ").append(lib.notes.get(i)).append('\n');
        }
        if (lib.notes.size() > shown) {
            s.append("...and ").append(lib.notes.size() - shown).append(" more notes\n");
        }
        TextView info = Ui.label(this, s.toString(), 24, Color.WHITE);
        info.setGravity(Gravity.START);
        root.addView(info, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        status = Ui.label(this, result, 26, Ui.GOLD);
        root.addView(status);

        View copy = button("COPY CARD TO CABINET", new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                copy();
            }
        });
        root.addView(copy);
        root.addView(button("LOOK AGAIN", new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!copying) {
                    build("");
                }
            }
        }));
        root.addView(Ui.label(this, "2P START goes back", 20, 0xFFB0B8C8));

        setContentView(root);
        copy.requestFocus();
    }

    private View button(String text, View.OnClickListener click) {
        int w = Ui.px(this, 520), h = Ui.px(this, 84);
        View cell = Ui.tile(this, text, null, w, h, null);
        cell.setOnClickListener(click);
        cell.setLayoutParams(new LinearLayout.LayoutParams(w, h + Ui.px(this, 20)));
        return cell;
    }

    private void copy() {
        if (copying) {
            return;
        }
        copying = true;
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        status.setText("Copying... keep the card in.");
        final Library lib = Cabinet.scan();
        new Thread(new Runnable() {
            @Override
            public void run() {
                final Library.Copied c = lib.copyToCabinet(new Library.Progress() {
                    @Override
                    public void at(final String file) {
                        handler.post(new Runnable() {
                            @Override
                            public void run() {
                                status.setText("Copying " + file);
                            }
                        });
                    }
                });
                handler.post(new Runnable() {
                    @Override
                    public void run() {
                        copying = false;
                        getWindow().clearFlags(
                                WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
                        String s = "Copied " + c.copied + ", already there " + c.already;
                        if (c.noRoom > 0) {
                            s += ", no room for " + c.noRoom;
                        }
                        if (c.failed > 0) {
                            s += ", failed " + c.failed;
                        }
                        if (c.copied + c.already + c.noRoom + c.failed == 0) {
                            s = "No card or stick with a KaoticArcade folder was found.";
                        }
                        build(s);
                    }
                });
            }
        }, "copy-card").start();
    }

    @Override
    public boolean onKeyUp(int keyCode, KeyEvent event) {
        if (keyCode == 104) {
            finish();
            return true;
        }
        if ((keyCode >= 96 && keyCode <= 103) || keyCode == 23 || keyCode == 66) {
            View v = getCurrentFocus();
            if (v != null) {
                v.performClick();
                return true;
            }
        }
        return super.onKeyUp(keyCode, event);
    }
}
