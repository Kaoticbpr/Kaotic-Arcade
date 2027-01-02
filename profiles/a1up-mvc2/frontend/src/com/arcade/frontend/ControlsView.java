package com.arcade.frontend;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.Typeface;
import android.view.View;

/** The control-panel screen for a game that has no picture of its own in controls/. */
final class ControlsView extends View {

    private final Library.Game game;
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);

    ControlsView(Context c, Library.Game game) {
        super(c);
        this.game = game;
    }

    private String[] labels() {
        if (game.labels != null) {
            return game.labels;
        }
        if (game.profile == Catalog.PROFILE_MK) {
            return new String[]{"Low Punch", "High Punch", "Block",
                    "Low Kick", "High Kick", "Run"};
        }
        String rom = game.rom.toLowerCase(java.util.Locale.US);
        if (rom.endsWith(".chd") || rom.endsWith(".cdi") || rom.endsWith(".gdi")
                || rom.endsWith(".cue") || rom.endsWith(".m3u")) {
            // A Dreamcast disc: the pad's own names. Its triggers are not on the panel.
            return new String[]{"X", "Y", "", "A", "B", ""};
        }
        return new String[]{"1", "2", "3", "4", "5", "6"};
    }

    @Override
    protected void onDraw(Canvas c) {
        // Drawn on a 1280x960 sheet and scaled to fit.
        c.drawColor(0xFF0A0E18);
        c.save();
        c.scale(getWidth() / 1280f, getHeight() / 960f);

        text(c, game.title, 640, 150, game.title.length() > 30 ? 52 : 72, Ui.GOLD);
        text(c, "GAME CONTROLS", 640, 220, 28, 0xFFB0B8C8);

        String[] labels = labels();
        boolean any = false;
        for (int player = 0; player < 2; player++) {
            int left = player == 0 ? 113 : 675;
            text(c, "PLAYER " + (player + 1), left + 246, 340, 30, Ui.GOLD);
            paint.setColor(0xFF1C222D);
            c.drawRoundRect(new RectF(left, 360, left + 492, 780), 16, 16, paint);

            paint.setColor(0xFF4A515C);
            c.drawCircle(left + 100, 580, 50, paint);
            text(c, "JOYSTICK", left + 100, 680, 20, 0xFFC9D2DE);

            for (int i = 0; i < 6; i++) {
                String label = i < labels.length ? labels[i].trim() : "";
                boolean used = label.length() > 0 && !label.equals("-");
                any |= used;
                int x = left + 232 + (i % 3) * 102;
                int y = i < 3 ? 500 : 650;
                int color = i % 3 == 0 ? 0xFFE02222 : i % 3 == 1 ? 0xFF28B432 : 0xFF2277DD;
                paint.setColor(used ? color : 0xFF2B303A);
                c.drawCircle(x, y, 42, paint);
                if (used) {
                    // Two words go on two lines, or neighbours run into each other.
                    int space = label.indexOf(' ');
                    if (space < 0) {
                        text(c, label, x, i < 3 ? y - 58 : y + 74, 22, 0xFFFFFFFF);
                    } else {
                        int top = i < 3 ? y - 78 : y + 70;
                        text(c, label.substring(0, space), x, top, 22, 0xFFFFFFFF);
                        text(c, label.substring(space + 1), x, top + 24, 22, 0xFFFFFFFF);
                    }
                }
            }
        }
        if (!any) {
            text(c, "Joystick only", 640, 820, 28, 0xFFDFE5EE);
        }
        text(c, "PRESS 1P START TO PLAY", 340, 900, 30, 0xFFFFFFFF);
        text(c, "PRESS 2P START TO GO BACK", 940, 900, 30, 0xFFFFFFFF);
        c.restore();
    }

    private void text(Canvas c, String s, float x, float y, float size, int color) {
        paint.setColor(color);
        paint.setTextSize(size);
        paint.setTextAlign(Paint.Align.CENTER);
        paint.setTypeface(Typeface.DEFAULT_BOLD);
        c.drawText(s, x, y, paint);
    }
}
