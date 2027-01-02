package com.arcade.frontend;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.PixelFormat;
import android.graphics.Rect;
import android.graphics.Shader;
import android.graphics.Typeface;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.GradientDrawable;
import android.view.Gravity;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.TextView;

import java.io.File;

/**
 * Drawing shared by the menu screens. Everything is made in code, and every picture can be
 * replaced by a file in the KaoticArcade folder, so the app itself ships no artwork.
 */
final class Ui {

    static final int GOLD = 0xFFFFD24A;

    /** The cabinet panel is 1280x960; sizes below are written for that and scaled. */
    static float scale(Context c) {
        return c.getResources().getDisplayMetrics().widthPixels / 1280f;
    }

    static int px(Context c, int atPanelSize) {
        return Math.round(atPanelSize * scale(c));
    }

    /** Decodes a picture no bigger than needed: a player's 6000px logo must not run us out of memory. */
    static Bitmap load(File f, int maxW, int maxH) {
        if (f == null) {
            return null;
        }
        try {
            BitmapFactory.Options o = new BitmapFactory.Options();
            o.inJustDecodeBounds = true;
            BitmapFactory.decodeFile(f.getPath(), o);
            int sample = 1;
            while (o.outWidth / (sample * 2) >= maxW || o.outHeight / (sample * 2) >= maxH) {
                sample *= 2;
            }
            o.inJustDecodeBounds = false;
            o.inSampleSize = sample;
            return BitmapFactory.decodeFile(f.getPath(), o);
        } catch (Throwable t) {
            return null;
        }
    }

    /**
     * The header logo: art/home/logo.png if the player has one, else the Kaotic Arcade mark.
     * A player who brings a background but no logo gets their background left alone.
     */
    static void addLogo(Context c, FrameLayout root, Library lib, int height) {
        Bitmap own = load(lib.picture("art/home", "logo"), 900, height);
        if (own == null && lib.picture("", "background") != null) {
            return;
        }
        ImageView logo = new ImageView(c);
        if (own != null) {
            logo.setImageBitmap(own);
        } else {
            int id = c.getResources()
                    .getIdentifier("kaotic_logo", "drawable", c.getPackageName());
            logo.setImageResource(id);
        }
        logo.setScaleType(ImageView.ScaleType.FIT_CENTER);
        FrameLayout.LayoutParams lp = new FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT, px(c, height), Gravity.TOP);
        lp.topMargin = px(c, 10);
        root.addView(logo, lp);
    }

    static Drawable background(Context c, File picture) {
        Bitmap b = load(picture, 1280, 960);
        if (b != null) {
            return new BitmapDrawable(c.getResources(), b);
        }
        return new GradientDrawable(GradientDrawable.Orientation.TOP_BOTTOM,
                new int[]{0xFF1B1140, 0xFF0A0A1C, 0xFF05060A});
    }

    /**
     * One selectable item: the player's picture if there is one, otherwise the name on a plate.
     * Focus shows as gold corner brackets, and unfocused items are held back a little.
     */
    static FrameLayout tile(Context c, String title, File picture, int maxW, int maxH,
                            final Runnable onFocus) {
        FrameLayout cell = new FrameLayout(c);
        int pad = px(c, 16);
        Bitmap art = load(picture, maxW, maxH);
        if (art != null) {
            ImageView iv = new ImageView(c);
            iv.setImageBitmap(art);
            iv.setScaleType(ImageView.ScaleType.FIT_CENTER);
            cell.addView(iv, inside(pad));
        } else {
            TextView t = label(c, title, title.length() > 24 ? 24 : 30, Color.WHITE);
            t.setTypeface(Typeface.DEFAULT_BOLD);
            t.setMaxLines(4);
            t.setPadding(px(c, 10), px(c, 10), px(c, 10), px(c, 10));
            GradientDrawable plate = new GradientDrawable();
            plate.setColor(0x99101626);
            plate.setCornerRadius(px(c, 14));
            plate.setStroke(px(c, 2), 0x66FFFFFF);
            t.setBackground(plate);
            cell.addView(t, inside(pad));
        }
        cell.setFocusable(true);
        cell.setFocusableInTouchMode(true);
        cell.setClickable(true);
        cell.setAlpha(0.72f);
        cell.setOnFocusChangeListener(new View.OnFocusChangeListener() {
            @Override
            public void onFocusChange(View v, boolean hasFocus) {
                v.setAlpha(hasFocus ? 1f : 0.72f);
                v.setBackground(hasFocus ? new Brackets() : null);
                if (hasFocus && onFocus != null) {
                    onFocus.run();
                }
            }
        });
        return cell;
    }

    private static FrameLayout.LayoutParams inside(int margin) {
        FrameLayout.LayoutParams lp = new FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT);
        lp.setMargins(margin, margin, margin, margin);
        return lp;
    }

    static TextView label(Context c, String text, int size, int color) {
        TextView t = new TextView(c);
        t.setText(text);
        t.setTextSize(android.util.TypedValue.COMPLEX_UNIT_PX, px(c, size));
        t.setTextColor(color);
        t.setGravity(Gravity.CENTER);
        t.setShadowLayer(px(c, 6), 0, px(c, 2), Color.BLACK);
        return t;
    }

    /** Four gold corner brackets around the highlighted item. */
    static final class Brackets extends Drawable {
        private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);

        @Override
        public void draw(Canvas c) {
            paint.setColor(GOLD);
            Rect b = getBounds();
            int l = b.left + 8, t = b.top + 8, r = b.right - 8, o = b.bottom - 8, k = 34, w = 6;
            c.drawRect(l, t, l + k, t + w, paint);
            c.drawRect(l, t, l + w, t + k, paint);
            c.drawRect(r - k, t, r, t + w, paint);
            c.drawRect(r - w, t, r, t + k, paint);
            c.drawRect(l, o - w, l + k, o, paint);
            c.drawRect(l, o - k, l + w, o, paint);
            c.drawRect(r - k, o - w, r, o, paint);
            c.drawRect(r - w, o - k, r, o, paint);
        }

        @Override
        public void setAlpha(int a) {
            paint.setAlpha(a);
        }

        @Override
        public void setColorFilter(android.graphics.ColorFilter f) {
            paint.setColorFilter(f);
        }

        @Override
        public int getOpacity() {
            return PixelFormat.TRANSLUCENT;
        }
    }

    /** A dark tint behind the grid, clear across the top so a background's header art shows. */
    static final class Wash extends Drawable {
        private final Paint paint = new Paint();
        private final int fadeFrom;
        private int builtFor = -1;

        Wash(int fadeFrom) {
            this.fadeFrom = fadeFrom;
        }

        @Override
        public void draw(Canvas c) {
            Rect b = getBounds();
            if (b.height() != builtFor) {
                builtFor = b.height();
                float h = Math.max(1, b.height());
                paint.setShader(new LinearGradient(0, 0, 0, h,
                        new int[]{0x00000000, 0x00000000, 0x7A000000, 0x85000000},
                        new float[]{0f, fadeFrom / h, (fadeFrom + 44) / h, 1f},
                        Shader.TileMode.CLAMP));
            }
            c.drawRect(b, paint);
        }

        @Override
        public void setAlpha(int a) {
            paint.setAlpha(a);
        }

        @Override
        public void setColorFilter(android.graphics.ColorFilter f) {
            paint.setColorFilter(f);
        }

        @Override
        public int getOpacity() {
            return PixelFormat.TRANSLUCENT;
        }
    }

    private Ui() {
    }
}
