package de.bddha0.jesusbibel;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.os.Bundle;
import android.widget.RemoteViews;
import java.io.File;
import java.util.Calendar;
import java.util.LinkedHashMap;
import java.util.Map;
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

    static final Map<String, Class<? extends JesusWidget>> ALL = new LinkedHashMap<>();
    static {
        ALL.put("verse", Verse.class); ALL.put("calendar", Cal.class); ALL.put("tasks", Tasks.class); ALL.put("rank", Rank.class);
        ALL.put("saying", Saying.class); ALL.put("fav", Fav.class); ALL.put("bible", Bible.class); ALL.put("picture", Picture.class);
    }

    abstract String kind();

    static String page(String kind) {
        switch (kind) {
            case "calendar": return "kalender";
            case "tasks": case "rank": return "wachsen";
            case "saying": case "fav": return "sprueche";
            case "bible": return "bibel";
            case "picture": return "wallpaper";
            default: return "heute";
        }
    }
    static File pictureFile(Context c) { return new File(c.getFilesDir(), "widget-bild.jpg"); }

    @Override public void onUpdate(Context c, AppWidgetManager m, int[] ids) { for (int id : ids) render(c, m, id, kind()); }
    @Override public void onAppWidgetOptionsChanged(Context c, AppWidgetManager m, int id, Bundle o) { render(c, m, id, kind()); }

    static void refreshAll(Context c) {
        AppWidgetManager m = AppWidgetManager.getInstance(c);
        if (m == null) return;
        for (Map.Entry<String, Class<? extends JesusWidget>> e : ALL.entrySet())
            for (int id : m.getAppWidgetIds(new ComponentName(c, e.getValue()))) render(c, m, id, e.getKey());
    }

    static void render(Context c, AppWidgetManager m, int id, String kind) {
        Bundle o = m.getAppWidgetOptions(id);
        float dp = c.getResources().getDisplayMetrics().density;
        float wd = o == null ? 0 : o.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0), hd = o == null ? 0 : o.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0);
        if (wd < 60) wd = 250;
        if (hd < 60) hd = 120;
        float w = wd * dp, h = hd * dp, s = (float) Math.min(1, Math.sqrt(900000.0 / (w * h)));   // Speichergrenze für Widgets einhalten
        Bitmap b = Bitmap.createBitmap(Math.max(1, Math.round(w * s)), Math.max(1, Math.round(h * s)), Bitmap.Config.ARGB_8888);
        JSONObject data = null;
        try { String j = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString("data", null); if (j != null) data = new JSONObject(j); } catch (Exception ignored) { }
        Bitmap pic = null;
        if (kind.equals("picture") && pictureFile(c).exists()) { try { pic = BitmapFactory.decodeFile(pictureFile(c).getPath()); } catch (Throwable ignored) { } }
        WidgetArt.draw(new Canvas(b), b.getWidth(), b.getHeight(), kind, data, pic, Calendar.getInstance());

        RemoteViews v = new RemoteViews(c.getPackageName(), R.layout.jesus_widget);
        v.setImageViewBitmap(R.id.jesus_widget_image, b);
        Intent i = new Intent(c, MainActivity.class).putExtra("jesus_page", page(kind)).setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        v.setOnClickPendingIntent(R.id.jesus_widget_image, PendingIntent.getActivity(c, kind.hashCode(), i, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE));
        m.updateAppWidget(id, v);
    }
}
