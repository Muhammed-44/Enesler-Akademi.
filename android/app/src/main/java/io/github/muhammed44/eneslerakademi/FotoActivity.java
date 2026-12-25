package io.github.muhammed44.eneslerakademi;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Color;
import android.os.Bundle;
import android.util.Base64;
import android.util.TypedValue;
import android.view.GestureDetector;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.ScaleGestureDetector;
import android.view.WindowManager;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;

/**
 * Başkasının profil fotoğrafını tam ekran gösterir. FLAG_SECURE açık olduğu için ekran
 * görüntüsü ve ekran kaydı siyah çıkar. Site, intent:// bağlantısıyla açar (index.html: yerel()).
 */
public class FotoActivity extends Activity {
    static final String SUNUCU = "obmaexhbhkcvcndxbmzt.supabase.co";
    private static final int EN_COK = 8 * 1024 * 1024;

    ImageView foto;
    private TextView ad;
    private float olcek = 1f;
    private int sira;

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        getWindow().setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE);
        getWindow().setStatusBarColor(Color.BLACK);
        getWindow().setNavigationBarColor(Color.BLACK);

        FrameLayout kok = new FrameLayout(this);
        kok.setBackgroundColor(Color.BLACK);
        foto = new ImageView(this);
        foto.setScaleType(ImageView.ScaleType.FIT_CENTER);
        kok.addView(foto, new FrameLayout.LayoutParams(-1, -1));

        LinearLayout ust = new LinearLayout(this);
        ust.setGravity(Gravity.CENTER_VERTICAL);
        ust.setPadding(px(6), px(6), px(16), px(6));
        ust.setBackgroundColor(0x66000000);
        TextView geri = new TextView(this);
        geri.setText("\u2190");
        geri.setTextColor(Color.WHITE);
        geri.setTextSize(TypedValue.COMPLEX_UNIT_SP, 26);
        geri.setGravity(Gravity.CENTER);
        geri.setContentDescription("Geri");
        geri.setOnClickListener(v -> finish());
        ust.addView(geri, new LinearLayout.LayoutParams(px(48), px(48)));
        ad = new TextView(this);
        ad.setTextColor(Color.WHITE);
        ad.setTextSize(TypedValue.COMPLEX_UNIT_SP, 19);
        ad.setSingleLine(true);
        ad.setPadding(px(6), 0, 0, 0);
        ust.addView(ad, new LinearLayout.LayoutParams(0, -2, 1f));
        kok.addView(ust, new FrameLayout.LayoutParams(-1, -2, Gravity.TOP));
        kok.setFitsSystemWindows(true);
        setContentView(kok);

        ScaleGestureDetector iki = new ScaleGestureDetector(this, new ScaleGestureDetector.SimpleOnScaleGestureListener() {
            @Override
            public boolean onScale(ScaleGestureDetector d) {
                yakinlas(olcek * d.getScaleFactor());
                return true;
            }
        });
        GestureDetector tek = new GestureDetector(this, new GestureDetector.SimpleOnGestureListener() {
            @Override
            public boolean onDown(MotionEvent e) {
                return true;
            }

            @Override
            public boolean onDoubleTap(MotionEvent e) {
                yakinlas(olcek > 1f ? 1f : 2.5f);
                return true;
            }

            @Override
            public boolean onScroll(MotionEvent a, MotionEvent c, float dx, float dy) {
                if (olcek > 1f) kaydir(foto.getTranslationX() - dx, foto.getTranslationY() - dy);
                return true;
            }
        });
        kok.setOnTouchListener((v, e) -> {
            iki.onTouchEvent(e);
            if (e.getPointerCount() == 1) tek.onTouchEvent(e);
            return true;
        });
        goster(getIntent());
    }

    @Override
    protected void onNewIntent(Intent i) {
        super.onNewIntent(i);
        setIntent(i);
        goster(i);
    }

    private void goster(Intent i) {
        final int bu = ++sira;
        yakinlas(1f);
        foto.setImageDrawable(null);
        String n = i.getStringExtra("n"), t = i.getStringExtra("t");
        final String u = i.getStringExtra("u");
        ad.setText(n == null ? "" : n);
        try {
            if (t != null && !t.isEmpty() && t.length() <= 60000) {
                byte[] k = Base64.decode(t, Base64.DEFAULT);
                foto.setImageBitmap(BitmapFactory.decodeByteArray(k, 0, k.length));
            }
        } catch (IllegalArgumentException ignored) {
        }
        if (!izinli(u)) return;
        new Thread(() -> {
            final Bitmap r = indir(u);
            if (r != null) runOnUiThread(() -> {
                if (!isFinishing() && bu == sira) foto.setImageBitmap(r);
            });
        }).start();
    }

    /** Yalnız kendi sunucumuzdaki profil fotoğrafları açılır. */
    static boolean izinli(String u) {
        try {
            if (u == null || u.isEmpty()) return false;
            URL a = new URL(u);
            return "https".equals(a.getProtocol()) && SUNUCU.equals(a.getHost()) && a.getUserInfo() == null
                    && (a.getPort() == -1 || a.getPort() == 443)
                    && a.getPath().startsWith("/storage/v1/object/sign/profil/") && !a.getPath().contains("..");
        } catch (Exception e) {
            return false;
        }
    }

    private static Bitmap indir(String u) {
        HttpURLConnection c = null;
        try {
            c = (HttpURLConnection) new URL(u).openConnection();
            c.setInstanceFollowRedirects(false);
            c.setConnectTimeout(10000);
            c.setReadTimeout(20000);
            if (c.getResponseCode() != 200) return null;
            ByteArrayOutputStream o = new ByteArrayOutputStream();
            try (InputStream g = c.getInputStream()) {
                byte[] t = new byte[16384];
                int n;
                while ((n = g.read(t)) > 0) {
                    o.write(t, 0, n);
                    if (o.size() > EN_COK) return null;
                }
            }
            return coz(o.toByteArray());
        } catch (Exception | OutOfMemoryError e) {
            return null;
        } finally {
            if (c != null) c.disconnect();
        }
    }

    static Bitmap coz(byte[] v) {
        BitmapFactory.Options s = new BitmapFactory.Options();
        s.inJustDecodeBounds = true;
        BitmapFactory.decodeByteArray(v, 0, v.length, s);
        int k = 1;
        while (Math.max(s.outWidth, s.outHeight) / k > 4096) k *= 2;
        s.inJustDecodeBounds = false;
        s.inSampleSize = k;
        return BitmapFactory.decodeByteArray(v, 0, v.length, s);
    }

    void yakinlas(float o) {
        olcek = Math.max(1f, Math.min(5f, o));
        foto.setScaleX(olcek);
        foto.setScaleY(olcek);
        kaydir(foto.getTranslationX(), foto.getTranslationY());
    }

    private void kaydir(float x, float y) {
        float mx = foto.getWidth() * (olcek - 1f) / 2f, my = foto.getHeight() * (olcek - 1f) / 2f;
        foto.setTranslationX(Math.max(-mx, Math.min(mx, x)));
        foto.setTranslationY(Math.max(-my, Math.min(my, y)));
    }

    private int px(int d) {
        return Math.round(d * getResources().getDisplayMetrics().density);
    }
}
