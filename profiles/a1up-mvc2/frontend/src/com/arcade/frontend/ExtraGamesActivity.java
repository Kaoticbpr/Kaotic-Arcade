package com.arcade.frontend;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Color;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.View;
import android.view.ViewGroup;
import android.widget.FrameLayout;
import android.widget.GridLayout;
import android.widget.LinearLayout;
import android.widget.TextView;

import java.util.List;

/**
 * "EXTRA GAMES": every game found by {@link Library}, twenty to a page, followed by one
 * ADD GAMES item that explains where to put more.
 *
 * Input matches the home screen: any action button confirms, P2 Start (104) goes back, and
 * pushing the stick past the edge of the grid turns the page.
 */
public class ExtraGamesActivity extends Activity {

    private static final int COLS = 5;
    private static final int PAGE_SIZE = 20;
    private static final int CELL_W = 248;
    private static final int CELL_H = 190;
    private static final int GRID_TOP = 140;

    private TextView nameLabel;
    private int page;
    private int pages;
    private int drawn;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        // Coming from the home screen there is no page number: look at the card again.
        if (!getIntent().hasExtra("page")) {
            Cabinet.scan();
        }
        build();
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (drawn != Cabinet.generation) {
            build();
        }
        MenuMusic.setMenuVisible(this, true);
    }

    private void build() {
        Library lib = Cabinet.library();
        drawn = Cabinet.generation;
        List<Library.Game> games = lib.games;
        int items = games.size() + 1;
        pages = (items + PAGE_SIZE - 1) / PAGE_SIZE;
        page = Math.max(0, Math.min(pages - 1, getIntent().getIntExtra("page", 0)));

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        java.io.File picture = lib.picture("", "background_extra");
        if (picture == null) {
            picture = lib.picture("", "background");
        }
        root.setBackground(Ui.background(this, picture));

        LinearLayout wrap = new LinearLayout(this);
        wrap.setOrientation(LinearLayout.VERTICAL);
        wrap.setGravity(Gravity.CENTER_HORIZONTAL | Gravity.TOP);
        wrap.setPadding(0, Ui.px(this, GRID_TOP), 0, 0);
        wrap.setBackground(new Ui.Wash(Ui.px(this, GRID_TOP - 18)));
        root.addView(wrap, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        int first = page * PAGE_SIZE;
        int count = Math.min(PAGE_SIZE, items - first);
        GridLayout grid = new GridLayout(this);
        grid.setColumnCount(COLS);
        grid.setRowCount((count + COLS - 1) / COLS);
        wrap.addView(grid, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT));

        if (games.isEmpty()) {
            TextView none = Ui.label(this, "No games yet. Choose ADD GAMES to see how.",
                    28, Color.WHITE);
            none.setPadding(0, Ui.px(this, 40), 0, 0);
            wrap.addView(none);
        }

        nameLabel = Ui.label(this, "", 30, Ui.GOLD);
        root.addView(nameLabel, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        root.addView(dots(), new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, Ui.px(this, 20)));

        View firstCell = null;
        for (int i = 0; i < count; i++) {
            final Library.Game game = first + i < games.size() ? games.get(first + i) : null;
            final String title = game != null ? game.title : "ADD GAMES";
            FrameLayout cell = Ui.tile(this, title,
                    game != null ? game.art : lib.picture("art", "add-games"), CELL_W, CELL_H,
                    new Runnable() {
                        @Override
                        public void run() {
                            nameLabel.setText(title);
                        }
                    });
            cell.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    if (game == null) {
                        startActivity(new Intent(ExtraGamesActivity.this, AddGamesActivity.class));
                    } else {
                        Intent i = new Intent(ExtraGamesActivity.this, ControlsActivity.class);
                        i.putExtra("gameId", game.id());
                        startActivity(i);
                    }
                }
            });
            GridLayout.LayoutParams lp = new GridLayout.LayoutParams();
            lp.width = Ui.px(this, CELL_W);
            lp.height = Ui.px(this, CELL_H);
            lp.columnSpec = GridLayout.spec(i % COLS);
            lp.rowSpec = GridLayout.spec(i / COLS);
            grid.addView(cell, lp);
            if (firstCell == null) {
                firstCell = cell;
            }
        }

        FrameLayout screen = new FrameLayout(this);
        screen.addView(root);
        Ui.addLogo(this, screen, lib, 125);
        setContentView(screen);
        if (firstCell != null) {
            firstCell.requestFocus();
        }
    }

    /** One dot per page, the current one filled. */
    private View dots() {
        LinearLayout row = new LinearLayout(this);
        row.setGravity(Gravity.CENTER);
        for (int p = 0; p < pages && pages > 1; p++) {
            View dot = new View(this);
            GradientDrawable d = new GradientDrawable();
            d.setShape(GradientDrawable.OVAL);
            if (p == page) {
                d.setColor(Ui.GOLD);
            } else {
                d.setColor(Color.TRANSPARENT);
                d.setStroke(2, 0x99FFFFFF);
            }
            dot.setBackground(d);
            LinearLayout.LayoutParams lp =
                    new LinearLayout.LayoutParams(Ui.px(this, 12), Ui.px(this, 12));
            lp.leftMargin = Ui.px(this, 5);
            lp.rightMargin = Ui.px(this, 5);
            row.addView(dot, lp);
        }
        return row;
    }

    @Override
    public boolean onKeyDown(int keyCode, KeyEvent event) {
        if (keyCode == KeyEvent.KEYCODE_DPAD_RIGHT || keyCode == KeyEvent.KEYCODE_DPAD_LEFT) {
            View current = getCurrentFocus();
            if (current != null) {
                boolean right = keyCode == KeyEvent.KEYCODE_DPAD_RIGHT;
                // focusSearch() returns null at a true edge without moving anything.
                if (current.focusSearch(right ? View.FOCUS_RIGHT : View.FOCUS_LEFT) == null) {
                    int next = page + (right ? 1 : -1);
                    if (next >= 0 && next < pages) {
                        turnTo(next);
                        return true;
                    }
                }
            }
        }
        return super.onKeyDown(keyCode, event);
    }

    private void turnTo(int next) {
        boolean forward = next > page;
        Intent i = new Intent(this, ExtraGamesActivity.class);
        i.putExtra("page", next);
        startActivity(i);
        finish();
        overridePendingTransition(
                anim(forward ? "page_slide_in_right" : "page_slide_in_left"),
                anim(forward ? "page_slide_out_left" : "page_slide_out_right"));
    }

    private int anim(String name) {
        return getResources().getIdentifier(name, "anim", getPackageName());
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
