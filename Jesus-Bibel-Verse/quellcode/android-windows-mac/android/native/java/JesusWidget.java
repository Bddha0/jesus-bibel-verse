package de.bddha0.jesusbibel;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.appwidget.AppWidgetProviderInfo;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Typeface;
import android.os.Build;
import android.os.Bundle;
import android.util.DisplayMetrics;
import android.util.SizeF;
import android.util.TypedValue;
import android.widget.RemoteViews;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/** Startbildschirm-Widgets. Die Inhalte legt die App als JSON ab (siehe WidgetPlugin.update). */
public abstract class JesusWidget extends AppWidgetProvider {
    static final String PREFS = "jesus_widgets";

    public static class Verse extends JesusWidget { @Override String kind() { return "verse"; } }
    public static class Cal extends JesusWidget { @Override String kind() { return "calendar"; } }
    public static class Tasks extends JesusWidget { @Override String kind() { return "tasks"; } }
    public static class Rank extends JesusWidget { @Override String kind() { return "rank"; } }
    public static class Saying extends JesusWidget { @Override String kind() { return "saying"; } }
    public static class Fav extends JesusWidget { @Override String kind() { return "fav"; } }
    public static class Bible extends JesusWidget { @Override String kind() { return "bible"; } }
    public static class Picture extends JesusWidget { @Override String kind() { return "picture"; } }

    public static class Clock extends JesusWidget { @Override String kind() { return "clock"; } }
    public static class Day extends JesusWidget { @Override String kind() { return "day"; } }

    public static class Weather extends JesusWidget { @Override String kind() { return "weather"; } }

    /** Klickspiel: jede Berührung zündet eine Kerze an. Die App holt sich die Zahl beim Öffnen ab (WidgetPlugin.takeCandles). */
    public static class Candle extends JesusWidget {
        static final String TAP = "de.bddha0.jesusbibel.KERZE";
        @Override String kind() { return "candle"; }
        @Override public void onReceive(Context c, Intent i) {
            if (!TAP.equals(i.getAction())) { super.onReceive(c, i); return; }
            synchronized (JesusWidget.class) { SharedPreferences s = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE); s.edit().putInt("candles", s.getInt("candles", 0) + 1).commit(); }
            AppWidgetManager m = AppWidgetManager.getInstance(c); if (m != null) for (int id : m.getAppWidgetIds(new ComponentName(c, Candle.class))) render(c, m, id, "candle");
        }
    }

    static final Map<String, Class<? extends JesusWidget>> ALL = new LinkedHashMap<>();
    static {
        ALL.put("verse", Verse.class); ALL.put("calendar", Cal.class); ALL.put("tasks", Tasks.class); ALL.put("rank", Rank.class);
        ALL.put("saying", Saying.class); ALL.put("fav", Fav.class); ALL.put("bible", Bible.class); ALL.put("picture", Picture.class);
        ALL.put("clock", Clock.class); ALL.put("day", Day.class); ALL.put("weather", Weather.class); ALL.put("candle", Candle.class);
    }

    abstract String kind();

    static String page(String kind) {
        switch (kind) {
            case "calendar": case "day": return "kalender";
            case "tasks": case "rank": return "wachsen";
            case "saying": case "fav": return "sprueche";
            case "bible": return "bibel";
            case "picture": return "wallpaper";
            case "weather": return "widgets";
            case "candle": return "spiele";
            default: return "heute";
        }
    }
    static File pictureFile(Context c) { return new File(c.getFilesDir(), "widget-bild.jpg"); }

    @Override public void onUpdate(Context c, AppWidgetManager m, int[] ids) {
        for (int id : ids) render(c, m, id, kind());
        if (kind().equals("weather")) loadWeather(c);
    }

    // ---------- Wetter (Open-Meteo, ohne Konto und Schlüssel) ----------

    /** Daten der App; beim Wetter gewinnt der neuere Stand (App oder Widget selbst). */
    private static JSONObject data(Context c) {
        try {
            SharedPreferences s = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE); String j = s.getString("data", null); if (j == null) return null;
            JSONObject d = new JSONObject(j), a = d.optJSONObject("w"); d.put("candles", d.optInt("candles") + s.getInt("candles", 0)); String k = s.getString("weather", null);
            if (a != null && k != null) { JSONObject b = new JSONObject(k); if (a.optDouble("lat") == b.optDouble("lat") && a.optDouble("lon") == b.optDouble("lon") && b.optLong("at") > a.optLong("at")) d.put("w", b); }
            return d;
        } catch (Exception e) { return null; }
    }
    /** Holt höchstens alle 45 Minuten neues Wetter – im Hintergrund, auch wenn die App zu ist. */
    private void loadWeather(final Context c) {
        JSONObject d = data(c); final JSONObject w = d == null ? null : d.optJSONObject("w");
        if (w == null || !w.has("lat") || System.currentTimeMillis() - w.optLong("at") < 45 * 60000L) return;
        final PendingResult done = goAsync();
        new Thread(() -> {
            HttpURLConnection h = null;
            try {
                h = (HttpURLConnection) new URL("https://api.open-meteo.com/v1/forecast?latitude=" + w.optDouble("lat") + "&longitude=" + w.optDouble("lon") + "&current=temperature_2m,weather_code,is_day&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max&timezone=auto&forecast_days=7").openConnection();
                h.setConnectTimeout(4000); h.setReadTimeout(4000);
                if (h.getResponseCode() == 200) {
                    ByteArrayOutputStream o = new ByteArrayOutputStream(); byte[] b = new byte[4096]; int n; try (InputStream i = h.getInputStream()) { while ((n = i.read(b)) > 0) o.write(b, 0, n); }
                    c.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString("weather", parseWeather(new JSONObject(o.toString("UTF-8")), w).toString()).commit();
                    AppWidgetManager m = AppWidgetManager.getInstance(c); for (int id : m.getAppWidgetIds(new ComponentName(c, Weather.class))) render(c, m, id, "weather");
                }
            } catch (Exception ignored) { } // kein Internet: das letzte Wetter bleibt stehen
            finally { if (h != null) h.disconnect(); if (done != null) done.finish(); }
        }).start();
    }
    static JSONObject parseWeather(JSONObject r, JSONObject place) throws JSONException {
        JSONObject k = r.getJSONObject("current"), d = r.getJSONObject("daily"), w = new JSONObject().put("city", place.optString("city")).put("lat", place.optDouble("lat")).put("lon", place.optDouble("lon")).put("at", System.currentTimeMillis());
        w.put("t", k.getDouble("temperature_2m")).put("c", k.getInt("weather_code")).put("day", k.optInt("is_day", 1)); JSONArray l = new JSONArray(), t = d.getJSONArray("time");
        for (int i = 0; i < t.length(); i++) l.put(new JSONObject().put("d", t.getString(i)).put("c", d.getJSONArray("weather_code").optInt(i)).put("hi", d.getJSONArray("temperature_2m_max").optDouble(i, 0)).put("lo", d.getJSONArray("temperature_2m_min").optDouble(i, 0)).put("r", d.getJSONArray("precipitation_probability_max").optInt(i, 0)));
        return w.put("d", l);
    }
    /** Kurz nach Mitternacht alle Widgets erneuern – neuer Tag, neuer Vers. */
    static final String MIDNIGHT = "de.bddha0.jesusbibel.NEUER_TAG";
    @Override public void onReceive(Context c, Intent i) { if (MIDNIGHT.equals(i.getAction())) refreshAll(c); else super.onReceive(c, i); }
    private static void planMidnight(Context c) {
        try {
            AlarmManager a = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE); if (a == null) return;
            Calendar k = Calendar.getInstance(); k.add(Calendar.DAY_OF_MONTH, 1); k.set(Calendar.HOUR_OF_DAY, 0); k.set(Calendar.MINUTE, 0); k.set(Calendar.SECOND, 3);
            a.setAndAllowWhileIdle(AlarmManager.RTC, k.getTimeInMillis(), PendingIntent.getBroadcast(c, 7, new Intent(c, Verse.class).setAction(MIDNIGHT), PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE));
        } catch (Exception ignored) { } // dann erneuert Android die Widgets wie bisher alle 30 Minuten
    }
    @Override public void onAppWidgetOptionsChanged(Context c, AppWidgetManager m, int id, Bundle o) { render(c, m, id, kind()); }

    static void refreshAll(Context c) {
        AppWidgetManager m = AppWidgetManager.getInstance(c);
        if (m == null) return;
        for (Map.Entry<String, Class<? extends JesusWidget>> e : ALL.entrySet())
            for (int id : m.getAppWidgetIds(new ComponentName(c, e.getValue()))) render(c, m, id, e.getKey());
    }

    /**
     * Jede Größe bekommt ihr eigenes, pixelgenaues Bild – nichts wird mehr gezogen oder gestaucht.
     * Hochformat = schmalste Breite × größte Höhe, Querformat = größte Breite × kleinste Höhe. Ab Android 12 nennt das System die genauen Größen.
     */
    static void render(Context c, AppWidgetManager m, int id, String kind) {
        planMidnight(c);
        Bundle o = m.getAppWidgetOptions(id);
        DisplayMetrics dm = c.getResources().getDisplayMetrics();
        JSONObject data = data(c);
        Bitmap pic = null;
        if (kind.equals("picture") && pictureFile(c).exists()) { try { pic = BitmapFactory.decodeFile(pictureFile(c).getPath()); } catch (Throwable ignored) { } }

        List<float[]> sizes = new ArrayList<>(); boolean exact = false;
        if (o != null && Build.VERSION.SDK_INT >= 31) {
            ArrayList<SizeF> l = null; try { l = o.getParcelableArrayList(AppWidgetManager.OPTION_APPWIDGET_SIZES); } catch (Exception ignored) { }
            if (l != null) for (SizeF z : l) if (z.getWidth() >= 30 && z.getHeight() >= 30 && sizes.size() < 4) sizes.add(new float[] {z.getWidth(), z.getHeight()});
            exact = !sizes.isEmpty();
        }
        boolean known = exact;
        if (!exact) {
            float a = opt(o, AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH), b = opt(o, AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT), x = opt(o, AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH), y = opt(o, AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT);
            if (a >= 30 && b >= 30) sizes.add(new float[] {a, b});                                                  // Hochformat
            if (x >= 30 && y >= 30 && (sizes.isEmpty() || x != a || y != b)) sizes.add(new float[] {x, y});         // Querformat
            known = !sizes.isEmpty();
        }
        if (!known) { // Startbildschirm verrät die Größe nicht: Standardgröße, ohne Verzerren eingepasst
            AppWidgetProviderInfo info = m.getAppWidgetInfo(id);
            sizes.add(new float[] {info == null ? 250 : Math.max(110, info.minWidth / dm.density), info == null ? 110 : Math.max(60, info.minHeight / dm.density)});
        }
        // Android erlaubt je Widget rund 1,5 Bildschirme an Bilddaten. Erst wenn das nicht reicht, wird etwas gröber gezeichnet.
        double px = 0; for (float[] z : sizes) px += (double) z[0] * z[1] * dm.density * dm.density;
        float scale = dm.density * (float) Math.min(1, Math.sqrt(1.25 * dm.widthPixels * dm.heightPixels / px));

        RemoteViews all;
        if (exact) {
            Map<SizeF, RemoteViews> map = new HashMap<>();
            for (float[] z : sizes) map.put(new SizeF(z[0], z[1]), view(c, kind, data, pic, z, scale, true));
            all = new RemoteViews(map);
        } else if (sizes.size() == 2) all = new RemoteViews(view(c, kind, data, pic, sizes.get(1), scale, true), view(c, kind, data, pic, sizes.get(0), scale, true));
        else all = view(c, kind, data, pic, sizes.get(0), scale, known);
        try { m.updateAppWidget(id, all); }
        catch (Exception e) { // Zu groß für das Gerät: ein Bild mit halber Auflösung statt gar keinem
            m.updateAppWidget(id, view(c, kind, data, pic, sizes.get(0), scale * 0.5f, known));
        }
    }

    private static float opt(Bundle o, String key) { return o == null ? 0 : o.getInt(key, 0); }

    private static RemoteViews view(Context c, String kind, JSONObject data, Bitmap pic, float[] z, float scale, boolean fill) {
        int w = Math.max(1, Math.round(z[0] * scale)), h = Math.max(1, Math.round(z[1] * scale));
        Bitmap b = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888);
        WidgetArt.draw(new Canvas(b), w, h, scale, kind, data, pic, Calendar.getInstance());
        RemoteViews v = new RemoteViews(c.getPackageName(), kind.equals("clock") ? R.layout.jesus_clock : fill ? R.layout.jesus_widget : R.layout.jesus_widget_fit);
        if (kind.equals("clock")) { // echte, selbst laufende Uhr über dem Bild
            float d = c.getResources().getDisplayMetrics().density; float[] k = WidgetArt.clockBox(z[0], z[1]);
            Paint t = new Paint(); t.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL)); t.setTextSize(k[3] * d);
            v.setTextViewTextSize(R.id.jesus_clock, TypedValue.COMPLEX_UNIT_PX, k[3] * d);
            v.setTextColor(R.id.jesus_clock, WidgetArt.textColor(kind, data));
            v.setViewPadding(R.id.jesus_clock, Math.round(k[0] * d), Math.max(0, Math.round(k[2] * d + t.getFontMetrics().ascent)), Math.round((z[0] - k[1]) * d), 0);
        }
        v.setImageViewBitmap(R.id.jesus_widget_image, b);
        Intent i = new Intent(c, MainActivity.class).putExtra("jesus_page", page(kind)).setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        if (kind.equals("candle") && data != null)
            v.setOnClickPendingIntent(R.id.jesus_widget_image, PendingIntent.getBroadcast(c, 11, new Intent(c, Candle.class).setAction(Candle.TAP).addFlags(Intent.FLAG_RECEIVER_FOREGROUND), PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE));
        else v.setOnClickPendingIntent(R.id.jesus_widget_image, PendingIntent.getActivity(c, kind.hashCode(), i, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE));
        return v;
    }
}
