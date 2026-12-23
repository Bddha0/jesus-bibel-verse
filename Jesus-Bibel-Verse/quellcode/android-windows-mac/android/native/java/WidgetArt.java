package de.bddha0.jesusbibel;

import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Rect;
import android.graphics.RectF;
import android.graphics.Shader;
import android.graphics.Typeface;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.List;
import java.util.Locale;
import org.json.JSONArray;
import org.json.JSONObject;

/** Zeichnet alle Widgets (gleiche Inhalte wie auf Windows, Mac und iPhone). */
final class WidgetArt {
    private final Canvas c;
    private final float w, h, u, pad;
    private final Paint p = new Paint(3);
    private int accent = 0xFFE6BE85, text = 0xFFFFFFFF;

    private WidgetArt(Canvas c, int w, int h) {
        this.c = c; this.w = w; this.h = h;
        this.u = Math.min(w, h * 1.25f) / 100f;
        this.pad = Math.max(u * 7.5f, 8);
    }

    static String key(Calendar d) {
        return String.format(Locale.US, "%04d-%02d-%02d", d.get(Calendar.YEAR), d.get(Calendar.MONTH) + 1, d.get(Calendar.DAY_OF_MONTH));
    }

    static void draw(Canvas canvas, int w, int h, String kind, JSONObject data, Bitmap picture, Calendar now) {
        WidgetArt a = new WidgetArt(canvas, w, h);
        try { a.paint(kind, data, picture, now); } catch (Exception e) { a.background(0xFF2A3554, 0xFF151B2A, null); a.title("Jesus"); }
    }

    private static String[] pair(JSONArray a) { return a == null ? new String[] {"", ""} : new String[] {a.optString(0), a.optString(1)}; }

    private void paint(String kind, JSONObject d, Bitmap picture, Calendar now) {
        boolean en = d == null ? !Locale.getDefault().getLanguage().equals("de") : "en".equals(d.optString("lang"));
        int top = 0xFF2A3554, bottom = 0xFF151B2A;
        if (d != null) {
            JSONObject own = d.optJSONObject("style"), all = d.optJSONObject("styles");
            String id = own == null ? "" : own.optString(kind, "");
            if (id.isEmpty()) id = d.optString("styleAll", "nacht");
            JSONArray st = all == null ? null : all.optJSONArray(id);
            if (st != null) { top = Color.parseColor(st.optString(0)); bottom = Color.parseColor(st.optString(1)); accent = Color.parseColor(st.optString(2)); text = Color.parseColor(st.optString(3)); }
        }
        boolean pic = kind.equals("picture") && picture != null;
        if (pic) { accent = 0xFFF6D49C; text = 0xFFFFFFFF; }
        background(top, bottom, pic ? picture : null);

        if (d == null) {
            title(en ? "Verse of the day" : "Vers des Tages");
            body(en ? "The LORD is my shepherd; I shall not want." : "Der HERR ist mein Hirte; mir wird nichts mangeln.", en ? "Psalm 23:1 · open the app once" : "Psalm 23,1 · App einmal öffnen", false);
            return;
        }
        String today = key(now);
        JSONArray days = d.optJSONArray("days");
        JSONObject day = null;
        for (int i = 0; days != null && i < days.length(); i++) if (today.equals(days.optJSONObject(i).optString("d"))) day = days.optJSONObject(i);
        if (day == null && days != null && days.length() > 0) day = days.optJSONObject((int) ((now.getTimeInMillis() / 86400000L) % days.length()));
        if (day == null) day = new JSONObject();

        switch (kind) {
            case "saying": { String[] s = pair(day.optJSONArray("s")); title(en ? "Quote of the day" : "Spruch des Tages"); body(s[0], s[1], false); break; }
            case "fav": {
                JSONArray f = d.optJSONArray("fav"); String[] s = pair(f);
                title(en ? "Favorite quote" : "Lieblingsspruch");
                if (f == null) body(en ? "Tap the heart on a quote – it will appear here." : "Tippe bei einem Spruch auf das Herz – dann steht er hier.", "", false); else body(s[0], s[1], false);
                break;
            }
            case "bible": { String[] s = pair(d.optJSONArray("bible")); title(en ? "Keep reading" : "Weiterlesen"); float y = big(s[0], pad + u * 11); flow(s[1], y + u * 3, h - pad, u * 6.6f, true); break; }
            case "rank": rank(d.optJSONObject("rank"), en); break;
            case "tasks": tasks(day.optJSONArray("t"), d.optJSONObject("done"), today, en); break;
            case "calendar": calendar(d.optJSONObject("cal"), now, day.optString("z"), en); break;
            case "picture": { String[] s = pair(day.optJSONArray("v")); picture(s[0], s[1]); break; }
            default: { String[] s = pair(day.optJSONArray("v")); title(en ? "Verse of the day" : "Vers des Tages"); body(s[0], s[1], false); }
        }
    }

    private void background(int top, int bottom, Bitmap pic) {
        RectF r = new RectF(0, 0, w, h);
        float rad = Math.min(u * 11, Math.min(w, h) * 0.16f);
        p.setStyle(Paint.Style.FILL);
        p.setColor(0xFF000000);
        p.setShader(new LinearGradient(0, 0, w * 0.6f, h, top, bottom, Shader.TileMode.CLAMP));
        c.drawRoundRect(r, rad, rad, p);
        p.setShader(null);
        if (pic != null) {
            float s = Math.max(w / pic.getWidth(), h / pic.getHeight());
            int sw = Math.round(w / s), sh = Math.round(h / s), x = (pic.getWidth() - sw) / 2, y = (pic.getHeight() - sh) / 2;
            p.setXfermode(new android.graphics.PorterDuffXfermode(android.graphics.PorterDuff.Mode.SRC_ATOP));
            c.drawBitmap(pic, new Rect(x, y, x + sw, y + sh), r, p);
            p.setShader(new LinearGradient(0, h * 0.3f, 0, h, 0x00000000, 0xC0000000, Shader.TileMode.CLAMP));
            c.drawRect(r, p);
            p.setShader(null);
            p.setXfermode(null);
        }
    }

    private void font(float size, int color, boolean serif, boolean bold) {
        p.setTypeface(Typeface.create(serif ? Typeface.SERIF : Typeface.SANS_SERIF, bold ? Typeface.BOLD : Typeface.NORMAL));
        p.setTextSize(size); p.setColor(color); p.setStyle(Paint.Style.FILL); p.setTextAlign(Paint.Align.LEFT);
    }
    private int onAccent() { return Color.red(accent) * 0.3f + Color.green(accent) * 0.59f + Color.blue(accent) * 0.11f > 140 ? 0xFF1B150B : 0xFFFFFFFF; }
    private static int alpha(int col, float a) { return (col & 0x00FFFFFF) | (Math.round(255 * a) << 24); }

    private void title(String t) { font(u * 5.2f, accent, false, true); p.setLetterSpacing(0.08f); c.drawText(fit(t.toUpperCase(Locale.getDefault()), w - 2 * pad), pad, pad + u * 4.6f, p); p.setLetterSpacing(0); }

    private String fit(String t, float max) {
        if (p.measureText(t) <= max) return t;
        while (t.length() > 1 && p.measureText(t + "…") > max) t = t.substring(0, t.length() - 1);
        return t.trim() + "…";
    }
    private List<String> wrap(String t, float max) {
        List<String> out = new ArrayList<>(); String l = "";
        for (String word : t.split("\\s+")) { String n = l.isEmpty() ? word : l + " " + word; if (p.measureText(n) > max && !l.isEmpty()) { out.add(l); l = word; } else l = n; }
        if (!l.isEmpty()) out.add(l);
        return out;
    }

    /** Text in der größten Schrift, die in den Platz passt; Quelle unten. */
    private void body(String t, String ref, boolean bottomUp) {
        float refH = ref.isEmpty() ? 0 : u * 7.5f, y0 = pad + u * 9, y1 = h - pad - refH;
        flow(t, y0, y1, u * 13f, false);
        if (!ref.isEmpty()) { font(u * 5.2f, alpha(text, 0.78f), false, false); c.drawText(fit(ref, w - 2 * pad), pad, h - pad, p); }
    }
    private void flow(String t, float y0, float y1, float size, boolean fixed) {
        List<String> lines; float min = u * 4.6f;
        while (true) { font(size, text, true, false); lines = wrap(t, w - 2 * pad); if (fixed || lines.size() * size * 1.34f <= y1 - y0 || size <= min) break; size *= 0.94f; }
        int max = Math.max(1, (int) ((y1 - y0) / (size * 1.34f)));
        for (int i = 0; i < Math.min(max, lines.size()); i++) {
            String l = lines.get(i);
            if (i == max - 1 && lines.size() > max) l = fit(l + " …", w - 2 * pad);
            c.drawText(l, pad, y0 + size + i * size * 1.34f, p);
        }
    }
    private float big(String t, float y) { float s = u * 12; font(s, text, true, true); while (p.measureText(t) > w - 2 * pad && s > u * 6) { s *= 0.94f; font(s, text, true, true); } c.drawText(t, pad, y + s, p); return y + s * 1.15f; }

    private void rank(JSONObject r, boolean en) {
        if (r == null) return;
        title((en ? "Rank " : "Rang ") + r.optInt("l") + (en ? " of " : " von ") + r.optInt("of"));
        float y = big(r.optString("n"), pad + u * 7);
        if (h > u * 62) { font(u * 5.4f, alpha(text, 0.78f), false, false); c.drawText(fit(r.optString("d"), w - 2 * pad), pad, y + u * 7, p); }
        float by = h - pad - u * 11, bh = u * 3.6f;
        p.setColor(alpha(text, 0.18f)); c.drawRoundRect(new RectF(pad, by, w - pad, by + bh), bh, bh, p);
        p.setColor(accent); c.drawRoundRect(new RectF(pad, by, pad + Math.max(bh, (w - 2 * pad) * r.optInt("p") / 100f), by + bh), bh, bh, p);
        font(u * 5.6f, text, false, true); c.drawText("🌱 " + r.optInt("xp"), pad, h - pad, p);
        String s = "🔥 " + r.optInt("s"); c.drawText(s, w - pad - p.measureText(s), h - pad, p);
    }

    private void tasks(JSONArray t, JSONObject done, String today, boolean en) {
        title(en ? "Today’s tasks" : "Aufgaben für heute");
        JSONArray d = done == null ? null : done.optJSONArray(today); int n = t == null ? 0 : t.length(), ok = 0;
        float y0 = pad + u * 9, y1 = h - pad - u * 7, row = (y1 - y0) / Math.max(1, n), s = Math.min(u * 6.6f, row * 0.5f);
        for (int i = 0; i < n; i++) {
            boolean f = false; for (int k = 0; d != null && k < d.length(); k++) f |= d.optInt(k, -1) == i;
            if (f) ok++;
            float cy = y0 + row * (i + 0.5f), rad = s * 0.62f;
            p.setStyle(f ? Paint.Style.FILL : Paint.Style.STROKE); p.setStrokeWidth(Math.max(1.5f, u * 0.6f)); p.setColor(accent);
            c.drawCircle(pad + rad, cy, rad, p);
            if (f) { p.setStyle(Paint.Style.STROKE); p.setStrokeWidth(u * 0.9f); p.setColor(onAccent()); c.drawLine(pad + rad * 0.55f, cy, pad + rad * 0.9f, cy + rad * 0.4f, p); c.drawLine(pad + rad * 0.9f, cy + rad * 0.4f, pad + rad * 1.5f, cy - rad * 0.4f, p); }
            font(s, f ? alpha(text, 0.55f) : text, false, false); c.drawText(fit(t.optString(i), w - 2 * pad - rad * 3), pad + rad * 3, cy + s * 0.35f, p);
        }
        font(u * 5.2f, alpha(text, 0.78f), false, false); c.drawText(ok + "/" + n + (en ? " done" : " erledigt"), pad, h - pad, p);
    }

    private void calendar(JSONObject ev, Calendar now, String season, boolean en) {
        Locale lo = en ? Locale.US : Locale.GERMANY;
        title(new java.text.SimpleDateFormat("LLLL yyyy", lo).format(now.getTime()));
        Calendar f = (Calendar) now.clone(); f.set(Calendar.DAY_OF_MONTH, 1);
        int off = (f.get(Calendar.DAY_OF_WEEK) + 5) % 7, n = now.getActualMaximum(Calendar.DAY_OF_MONTH), rows = (off + n + 6) / 7, today = now.get(Calendar.DAY_OF_MONTH);
        float y0 = pad + u * 8, y1 = h - pad - u * 8, cw = (w - 2 * pad) / 7, rh = (y1 - y0) / (rows + 1), s = Math.min(rh * 0.62f, cw * 0.5f);
        String[] wd = (en ? "M T W T F S S" : "M D M D F S S").split(" ");
        for (int i = 0; i < 7; i++) { font(s * 0.85f, alpha(text, 0.6f), false, false); c.drawText(wd[i], pad + cw * (i + 0.5f) - p.measureText(wd[i]) / 2, y0 + rh * 0.68f, p); }
        for (int d = 1; d <= n; d++) {
            int k = off + d - 1; float cx = pad + cw * (k % 7 + 0.5f), cy = y0 + rh * (k / 7 + 1.5f);
            f.set(Calendar.DAY_OF_MONTH, d); boolean e = ev != null && ev.has(key(f)), t = d == today;
            if (t) { p.setStyle(Paint.Style.FILL); p.setColor(accent); c.drawCircle(cx, cy, Math.min(rh, cw) * 0.5f, p); }
            font(s, t ? onAccent() : e ? accent : text, false, t || e); String z = String.valueOf(d); c.drawText(z, cx - p.measureText(z) / 2, cy + s * 0.36f, p);
        }
        String e = ev == null ? "" : ev.optString(key(now), ""); font(u * 5.2f, alpha(text, 0.85f), false, false); c.drawText(fit(e.isEmpty() ? season : e, w - 2 * pad), pad, h - pad, p);
    }

    private void picture(String t, String ref) {
        float s = u * 8.5f; List<String> lines;
        while (true) { font(s, text, true, false); lines = wrap(t, w - 2 * pad); if (lines.size() * s * 1.32f <= h * 0.5f || s < u * 4) break; s *= 0.94f; }
        p.setShadowLayer(u * 2, 0, 0, 0x90000000);
        float y = h - pad - u * 8 - (lines.size() - 1) * s * 1.32f;
        for (String l : lines) { c.drawText(l, pad, y, p); y += s * 1.32f; }
        font(u * 5.2f, accent, false, true); c.drawText(fit(ref, w - 2 * pad), pad, h - pad, p);
        p.clearShadowLayer();
    }
}
