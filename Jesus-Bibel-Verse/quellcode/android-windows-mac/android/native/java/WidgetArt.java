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

/**
 * Zeichnet alle Widgets (gleiche Inhalte wie auf Windows, Mac und iPhone).
 * v3.1: Alle Maße sind in dp – die Schrift bleibt in jeder Größe lesbar. Ist wenig Platz, wird nicht verkleinert,
 * sondern anders aufgebaut (z. B. Kalender: Monat → Woche → nur der heutige Tag).
 */
final class WidgetArt {
    private final Canvas c;
    private final float w, h, pad, ts;
    private final Paint p = new Paint(1 | 2 | 128); // Kantenglättung, Bildfilter, feine Buchstabenabstände
    private int accent = 0xFFE6BE85, text = 0xFFFFFFFF;

    private WidgetArt(Canvas c, float w, float h) {
        this.c = c; this.w = w; this.h = h;
        pad = clamp(Math.min(w, h) * 0.09f, 9, 20);
        ts = clamp(Math.min(w * 0.052f, h * 0.085f), 11, 15);
    }

    private static float clamp(float v, float a, float b) { return Math.max(a, Math.min(b, v)); }

    static String key(Calendar d) {
        return String.format(Locale.US, "%04d-%02d-%02d", d.get(Calendar.YEAR), d.get(Calendar.MONTH) + 1, d.get(Calendar.DAY_OF_MONTH));
    }

    /** pxW/pxH: Bildgröße in Pixeln, scale: Pixel je dp. */
    static void draw(Canvas canvas, int pxW, int pxH, float scale, String kind, JSONObject data, Bitmap picture, Calendar now) {
        canvas.scale(scale, scale);
        WidgetArt a = new WidgetArt(canvas, pxW / scale, pxH / scale);
        try { a.paint(kind, data, picture, now); } catch (Exception e) { a.background(0xFF2A3554, 0xFF151B2A, null); a.title("Jesus", a.pad, a.w - 2 * a.pad); }
    }

    static int textColor(String kind, JSONObject d) {
        try { String id = d.optJSONObject("style") == null ? "" : d.optJSONObject("style").optString(kind, ""); if (id.isEmpty()) id = d.optString("styleAll", "nacht"); return Color.parseColor(d.optJSONObject("styles").optJSONArray(id).optString(3)); }
        catch (Exception e) { return 0xFFFFFFFF; }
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
            body(en ? "Verse of the day" : "Vers des Tages", en ? "The LORD is my shepherd; I shall not want." : "Der HERR ist mein Hirte; mir wird nichts mangeln.", en ? "Psalm 23:1 · open the app once" : "Psalm 23,1 · App einmal öffnen");
            return;
        }
        String today = key(now);
        JSONArray days = d.optJSONArray("days");
        JSONObject day = null;
        for (int i = 0; days != null && i < days.length(); i++) if (today.equals(days.optJSONObject(i).optString("d"))) day = days.optJSONObject(i);
        if (day == null && days != null && days.length() > 0) day = days.optJSONObject((int) ((now.getTimeInMillis() / 86400000L) % days.length()));
        if (day == null) day = new JSONObject();

        switch (kind) {
            case "saying": { String[] s = pair(day.optJSONArray("s")); body(en ? "Quote of the day" : "Spruch des Tages", s[0], s[1]); break; }
            case "fav": {
                JSONArray f = d.optJSONArray("fav"); String[] s = pair(f);
                String t = en ? "Favorite quote" : "Lieblingsspruch";
                if (f == null) body(t, en ? "Tap the heart on a quote – it will appear here." : "Tippe bei einem Spruch auf das Herz – dann steht er hier.", ""); else body(t, s[0], s[1]);
                break;
            }
            case "bible": bible(pair(d.optJSONArray("bible")), en); break;
            case "rank": rank(d.optJSONObject("rank"), now, en); break;
            case "candle": candle(d.optInt("candles"), en); break;
            case "tasks": tasks(day.optJSONArray("t"), d.optJSONObject("done"), today, en); break;
            case "calendar": calendar(d.optJSONObject("cal"), d.optJSONObject("ci"), now, day.optString("z"), en); break;
            case "day": sheet(d.optJSONObject("cal"), d.optJSONObject("ci"), now, day.optString("z"), en); break;
            case "weather": weather(d.optJSONObject("w"), now, en); break;
            case "clock": { String[] s = pair(day.optJSONArray("v")); clock(s[0], s[1], now, en); break; }
            case "picture": { String[] s = pair(day.optJSONArray("v")); picture(s[0], s[1]); break; }
            default: { String[] s = pair(day.optJSONArray("v")); body(en ? "Verse of the day" : "Vers des Tages", s[0], s[1]); }
        }
    }

    // ---------- Grundlagen ----------

    private void background(int top, int bottom, Bitmap pic) {
        RectF r = new RectF(0, 0, w, h);
        float rad = Math.min(22, Math.min(w, h) * 0.2f);
        p.setStyle(Paint.Style.FILL);
        p.setColor(0xFF000000);
        p.setShader(new LinearGradient(0, 0, w * 0.6f, h, top, bottom, Shader.TileMode.CLAMP));
        c.drawRoundRect(r, rad, rad, p);
        p.setShader(null);
        if (pic != null) {
            float s = Math.max(w / pic.getWidth(), h / pic.getHeight());
            int sw = Math.min(pic.getWidth(), Math.round(w / s)), sh = Math.min(pic.getHeight(), Math.round(h / s)), x = (pic.getWidth() - sw) / 2, y = Math.round((pic.getHeight() - sh) * 0.4f); // Gesichter sind meist oben
            p.setXfermode(new android.graphics.PorterDuffXfermode(android.graphics.PorterDuff.Mode.SRC_ATOP));
            c.drawBitmap(pic, new Rect(x, y, x + sw, y + sh), r, p);
            p.setShader(new LinearGradient(0, h * 0.35f, 0, h, 0x00000000, 0xCC000000, Shader.TileMode.CLAMP));
            c.drawRect(r, p);
            p.setShader(null);
            p.setXfermode(null);
        }
    }

    private void font(float size, int color, boolean serif, boolean bold) {
        // Serifen sind klein schlecht zu lesen – unter 15 dp deshalb immer die gerade Schrift
        p.setTypeface(Typeface.create(serif && size >= 15 ? Typeface.SERIF : Typeface.SANS_SERIF, bold ? Typeface.BOLD : Typeface.NORMAL));
        p.setTextSize(size); p.setColor(color); p.setStyle(Paint.Style.FILL); p.setTextAlign(Paint.Align.LEFT);
    }
    private int onAccent() { return Color.red(accent) * 0.3f + Color.green(accent) * 0.59f + Color.blue(accent) * 0.11f > 140 ? 0xFF1B150B : 0xFFFFFFFF; }
    private static int alpha(int col, float a) { return (col & 0x00FFFFFF) | (Math.round(255 * a) << 24); }

    /** Überschrift; gibt die Unterkante zurück. */
    private float title(String t, float x, float max) {
        font(ts, accent, false, true); p.setLetterSpacing(0.06f);
        c.drawText(fit(t.toUpperCase(Locale.getDefault()), max), x, pad + ts * 0.85f, p); p.setLetterSpacing(0);
        return pad + ts * 1.05f;
    }
    private String fit(String t, float max) {
        if (p.measureText(t) <= max) return t;
        while (t.length() > 1 && p.measureText(t + "…") > max) t = t.substring(0, t.length() - 1);
        return t.trim() + "…";
    }
    private List<String> wrap(String t, float max) {
        List<String> out = new ArrayList<>(); String l = "";
        for (String word : t.trim().split("\\s+")) { String n = l.isEmpty() ? word : l + " " + word; if (p.measureText(n) > max && !l.isEmpty()) { out.add(l); l = word; } else l = n; }
        if (!l.isEmpty()) out.add(l);
        return out;
    }
    private boolean wordsFit(List<String> lines, float max) { for (String l : lines) if (p.measureText(l) > max) return false; return true; }
    /** Zeichnet höchstens n Zeilen in der eingestellten Schrift, die letzte bei Bedarf mit „…“. Gibt die Unterkante zurück. */
    private float lines(List<String> l, float x, float y, float size, float lead, int n, float max) {
        int k = Math.min(n, l.size());
        for (int i = 0; i < k; i++) c.drawText(i == n - 1 && l.size() > n ? fit(l.get(i) + " …", max) : fit(l.get(i), max), x, y + size * 0.86f + i * size * lead, p);
        return y + (k == 0 ? 0 : size + (k - 1) * size * lead);
    }

    // ---------- Vers, Spruch ----------

    /** Text in der größten passenden Schrift. Wird es eng, fällt erst die Überschrift weg, dann die Quelle – die Schrift bleibt groß genug. */
    private void body(String title, String t, String ref) {
        float max = w - 2 * pad, rs = clamp(ts, 12, 15), big = clamp(Math.min(w * 0.105f, h * 0.2f), 15, 34), lead = 1.32f;
        for (int mode = 0; mode < 3; mode++) {
            boolean tit = mode == 0, src = mode < 2 && !ref.isEmpty();
            float y0 = tit ? pad + ts * 1.05f + ts * 0.7f : pad, y1 = h - pad - (src ? rs * 1.6f : 0), min = mode == 0 ? 15 : mode == 1 ? 14 : 13, size = big;
            List<String> l;
            while (true) { font(size, text, true, false); l = wrap(t, max); if ((l.size() - 1) * size * lead + size <= y1 - y0 && wordsFit(l, max) || size <= min) break; size = Math.max(min, size - 0.5f); }
            float need = (l.size() - 1) * size * lead + size; boolean ok = need <= y1 - y0;
            if (!ok && mode < 2) continue;
            int n = Math.max(1, (int) ((y1 - y0 - size) / (size * lead)) + 1);
            if (tit) { title(title, pad, max); font(size, text, true, false); }
            lines(l, pad, y0 + Math.max(0, (y1 - y0 - need) * (tit ? 0.4f : 0.5f)), size, lead, n, max);
            if (src) { font(rs, alpha(text, 0.82f), false, false); c.drawText(fit(ref, max), pad, h - pad - rs * 0.12f, p); }
            return;
        }
    }

    private void bible(String[] s, boolean en) {
        float max = w - 2 * pad, y = pad;
        if (h >= 130) y = title(en ? "Keep reading" : "Weiterlesen", pad, max) + ts * 0.5f;
        float b = clamp(Math.min(w * 0.1f, h * 0.16f), 17, 30);
        font(b, text, true, true); while (b > 13 && p.measureText(s[0]) > max) { b -= 0.5f; font(b, text, true, true); }
        c.drawText(fit(s[0], max), pad, y + b * 0.86f, p); y += b * 1.3f;
        float size = clamp(Math.min(w * 0.055f, h * 0.09f), 14, 19), lead = 1.38f;
        int n = (int) ((h - pad - y - size) / (size * lead)) + 1;
        if (h - pad - y >= size) { font(size, alpha(text, 0.92f), true, false); lines(wrap(s[1], max), pad, y, size, lead, n, max); }
    }

    // ---------- Rang ----------

    /** Licht der Welt: antippen zündet eine Kerze an (siehe JesusWidget.Candle). */
    private void candle(int n, boolean en) {
        float max = w - 2 * pad, y = h >= 120 ? title(en ? "Light of the world" : "Licht der Welt", pad, max) + ts * 0.3f : pad, room = h - pad - y;
        boolean side = w >= h * 1.6f; String no = String.format(en ? Locale.US : Locale.GERMANY, "%,d", n), sub = en ? "candles lit" : "Kerzen";
        float f = side ? clamp(Math.min(room * 0.92f, max * 0.36f), 26, 130) : clamp(Math.min(room * 0.52f, max * 0.7f), 26, 130), b = clamp(side ? room * 0.34f : room * 0.17f, 16, 40), s = clamp(ts, 12, 16);
        p.setStyle(Paint.Style.FILL); font(f, text, false, false); float fw = p.measureText("🔥"), cx = side ? pad + fw + (max - fw) / 2 : w / 2, ty;
        if (side) { c.drawText("🔥", pad, y + (room - f) / 2 + f * 0.86f, p); ty = y + (room - b * 1.1f - s * 2.4f) / 2; }
        else { float need = f * 1.08f + b * 1.1f + s * 2.4f; float t0 = y + Math.max(0, (room - need) / 2); c.drawText("🔥", (w - fw) / 2, t0 + f * 0.86f, p); ty = t0 + f * 1.08f; }
        font(b, text, false, true); c.drawText(no, cx - p.measureText(no) / 2, ty + b * 0.86f, p); ty += b * 1.1f;
        font(s, alpha(text, 0.85f), false, false); if (ty + s <= h - pad * 0.4f) c.drawText(sub, cx - p.measureText(sub) / 2, ty + s * 0.86f, p); ty += s * 1.6f;
        float r = s * 0.2f, g = r * 3.1f, x0 = cx - g * 4.5f;
        for (int i = 0; i < 10 && ty + 2 * r <= h - pad * 0.5f; i++) { p.setColor(i < n % 10 ? accent : alpha(text, 0.25f)); c.drawRoundRect(new RectF(x0 + i * g - r, ty, x0 + i * g + r, ty + 2 * r), r, r, p); }
    }

    /** Tage in Folge – reißt die Serie ab, zeigt das Widget das auch ohne die App. */
    private static int streak(JSONObject r, Calendar now) {
        String l = r.optString("sl", ""); if (!r.has("sl")) return r.optInt("s");
        Calendar y = (Calendar) now.clone(); y.add(Calendar.DAY_OF_MONTH, -1);
        return l.equals(key(now)) || l.equals(key(y)) ? r.optInt("s") : 0;
    }

    private void rank(JSONObject r, Calendar now, boolean en) {
        if (r == null) return;
        float max = w - 2 * pad, fs = clamp(ts * 1.05f, 12, 16), barH = clamp(h * 0.035f, 5, 9), y;
        String no = (en ? "Rank " : "Rang ") + r.optInt("l") + (en ? " of " : " von ") + r.optInt("of");
        font(ts * 1.08f, accent, false, true); if (p.measureText(no.toUpperCase(Locale.getDefault())) > max) no = (en ? "Rank " : "Rang ") + r.optInt("l");
        boolean foot = h >= 95;
        float by = h - pad - (foot ? fs * 1.7f : 0) - barH;
        p.setStyle(Paint.Style.FILL); p.setColor(alpha(text, 0.2f)); c.drawRoundRect(new RectF(pad, by, w - pad, by + barH), barH / 2, barH / 2, p);
        p.setColor(accent); c.drawRoundRect(new RectF(pad, by, pad + Math.max(barH, max * r.optInt("p") / 100f), by + barH), barH / 2, barH / 2, p);
        if (foot) {
            font(fs, text, false, true); String xp = "🌱 " + String.format(en ? Locale.US : Locale.GERMANY, "%,d", r.optInt("xp")), lang = xp + (en ? " seeds in total" : " Senfkörner insgesamt"), st = "🔥 " + streak(r, now);
            if (p.measureText(lang) + p.measureText(st) + 16 < max) xp = lang;
            c.drawText(xp, pad, h - pad - fs * 0.12f, p); if (p.measureText(xp) + p.measureText(st) + 8 < max) c.drawText(st, w - pad - p.measureText(st), h - pad - fs * 0.12f, p);
        }
        y = title(no, pad, max) + ts * 0.45f;
        float room = by - 6 - y, b = clamp(Math.min(w * 0.125f, room * 0.62f), 15, 38);
        List<String> l;
        while (true) { font(b, text, true, true); l = wrap(r.optString("n"), max); if (wordsFit(l, max) && l.size() * b * 1.12f <= room || b <= 15) break; b -= 0.5f; }
        String ds = r.optString("d"); float need = l.size() * b * 1.12f, dz = clamp(ts, 12.5f, 16); int dn = (int) ((room - need - 4) / (dz * 1.3f)); if (dn > 2) dn = 2;
        float free = room - need - (dn > 0 ? 4 + dn * dz * 1.3f : 0);
        y = lines(l, pad, y + Math.max(0, free * 0.35f), b, 1.12f, Math.max(1, (int) (room / (b * 1.12f))), max);
        if (dn > 0) { font(dz, alpha(text, 0.8f), false, false); lines(wrap(ds, max), pad, y + 6, dz, 1.3f, dn, max); }
    }

    // ---------- Aufgaben ----------

    private void tasks(JSONArray t, JSONObject done, String today, boolean en) {
        JSONArray d = done == null ? null : done.optJSONArray(today); int n = t == null ? 0 : t.length(), ok = 0; boolean[] f = new boolean[n];
        for (int i = 0; i < n; i++) { for (int k = 0; d != null && k < d.length(); k++) f[i] |= d.optInt(k, -1) == i; if (f[i]) ok++; }
        float max = w - 2 * pad, y0 = pad;
        String cnt = ok + "/" + n;
        boolean tit = h - 2 * pad - ts * 1.7f >= n * 21;
        if (!tit && h - 2 * pad < n * 17) { // sehr flach: Zähler groß und die nächste offene Aufgabe
            float b = clamp(h * 0.42f, 18, 34); font(b, accent, false, true); c.drawText(cnt, pad, h / 2 + b * 0.35f, p); float x = pad + p.measureText(cnt) + 10;
            int k = 0; while (k < n - 1 && f[k]) k++;
            float s = clamp(h * 0.2f, 13, 16); font(s, text, false, false); List<String> l = wrap(ok == n ? (en ? "All done for today 🙏" : "Alles geschafft für heute 🙏") : t.optString(k), w - pad - x); int m = Math.max(1, (int) ((h - 2 * pad) / (s * 1.25f))); int z = Math.min(m, l.size());
            lines(l, x, h / 2 - (z * s * 1.25f) / 2 + s * 0.1f, s, 1.25f, m, w - pad - x);
            return;
        }
        if (tit) {
            font(ts, accent, false, true); float cw = p.measureText(cnt);
            c.drawText(cnt, w - pad - cw, pad + ts * 0.85f, p);
            y0 = title(w < 140 ? (en ? "Today" : "Heute") : w < 190 ? (en ? "Tasks" : "Aufgaben") : en ? "Today’s tasks" : "Aufgaben für heute", pad, max - cw - 10) + ts * 0.55f;
        }
        float row = Math.min((h - pad - y0) / Math.max(1, n), 64), s = clamp(Math.min(row * 0.42f, w * 0.062f), 13, 19), rad = s * 0.6f, tx = pad + rad * 2 + 9, off = Math.max(0, (h - pad - y0 - row * n) / 2);
        for (int i = 0; i < n; i++) {
            float cy = y0 + off + row * (i + 0.5f);
            p.setStyle(f[i] ? Paint.Style.FILL : Paint.Style.STROKE); p.setStrokeWidth(1.8f); p.setColor(accent);
            c.drawCircle(pad + rad, cy, f[i] ? rad : rad - 0.9f, p);
            if (f[i]) { p.setStyle(Paint.Style.STROKE); p.setStrokeWidth(2); p.setColor(onAccent()); c.drawLine(pad + rad * 0.55f, cy, pad + rad * 0.88f, cy + rad * 0.36f, p); c.drawLine(pad + rad * 0.88f, cy + rad * 0.36f, pad + rad * 1.48f, cy - rad * 0.38f, p); }
            font(s, f[i] ? alpha(text, 0.6f) : text, false, false);
            List<String> l = wrap(t.optString(i), w - pad - tx); int m = Math.max(1, Math.min(2, (int) ((row - 2) / (s * 1.2f)))), z = Math.min(m, l.size());
            lines(l, tx, cy - (s + (z - 1) * s * 1.2f) / 2, s, 1.2f, m, w - pad - tx);
        }
    }

    // ---------- Kalender ----------

    private static String cap(String s) { return s.isEmpty() ? s : s.substring(0, 1).toUpperCase(Locale.getDefault()) + s.substring(1); }
    private static String fmt(String f, Locale lo, Calendar d) { return cap(new java.text.SimpleDateFormat(f, lo).format(d.getTime())); }

    private void calendar(JSONObject ev, JSONObject info, Calendar now, String season, boolean en) {
        Locale lo = en ? Locale.US : Locale.GERMANY;
        String e = ev == null ? "" : ev.optString(key(now), ""), line = e.isEmpty() ? season : e, why = e.isEmpty() || info == null ? "" : info.optString(key(now), ""), one = one(ev, now, e, season, en), num = String.valueOf(now.get(Calendar.DAY_OF_MONTH));
        float max = w - 2 * pad, in = h - 2 * pad;
        if (w >= 330 && in >= 140 && w > h * 1.2f) { // breit: links heute, rechts der Monat
            float gw = clamp(Math.min(w * 0.56f, in * 1.35f), 190, 460), lw = max - gw - 16, b = clamp(Math.min(lw * 0.5f, in * 0.38f), 40, 96);
            float y = title(fmt("EEEE", lo, now), pad, lw);
            font(b, text, true, true); c.drawText(num, pad - b * 0.04f, y + b * 0.92f, p); y += b * 1.08f;
            float s = clamp(in * 0.085f, 13, 18); font(s, alpha(text, 0.85f), false, false); c.drawText(fit(fmt("LLLL yyyy", lo, now), lw), pad, y + s, p); y += s * 1.7f;
            agenda(ev, info, now, line, why, en, pad, y, lw, h - pad, s);
            month(ev, now, en, w - pad - gw, pad, gw, in);
        } else if (max >= 145 && in >= 140) { // Monat
            float y = title(fmt("LLLL yyyy", lo, now), pad, max) + 3, fs = clamp(ts, 12.5f, 16), rest = h - pad - y;
            int rows = rows(now) + 1; float grid = rows * max / 7 * 1.02f, want = rest - rows * 17 >= fs * 5.6f ? fs * 5.6f : rest - rows * 17 >= fs * 3f ? fs * 3f : rest - rows * 17 >= fs * 1.6f ? fs * 1.6f : 0, gh = Math.min(rest - want, grid);
            month(ev, now, en, pad, y, max, gh); y += gh;
            if (h - pad - y >= fs * 2.8f) agenda(ev, info, now, line, why, en, pad, y + fs * 0.5f, max, h - pad, fs);
            else if (h - pad - y >= fs * 1.2f) { font(fs, accent, false, true); c.drawText(fit(one, max), pad, h - pad - fs * 0.12f, p); }
        } else if (w >= 215 && in >= 34) { // flach: heute + diese Woche
            float fs = clamp(in * 0.16f, 12.5f, 15); boolean foot = in >= 62, foot2 = in >= 84 && !why.isEmpty(); float up = in - (foot2 ? fs * 2.85f : foot ? fs * 1.6f : 0);
            float b = clamp(up * 0.72f, 26, 58), s = clamp(up * 0.2f, 11.5f, 15);
            font(b, accent, true, true); float nw = p.measureText(num); String mo = fmt("LLL", lo, now).replace(".", ""); font(s, alpha(text, 0.85f), false, false); float lw = Math.max(nw, p.measureText(mo));
            boolean two = up >= b * 0.74f + s * 1.3f; float bh = b * 0.74f + (two ? s * 1.3f : 0), y = pad + (up - bh) / 2;
            font(b, accent, true, true); c.drawText(num, pad + (lw - nw) / 2, y + b * 0.74f, p);
            if (two) { font(s, alpha(text, 0.85f), false, false); c.drawText(mo, pad + (lw - p.measureText(mo)) / 2, y + b * 0.74f + s * 1.2f, p); }
            float x = pad + lw + 14; week(ev, now, en, x, pad, w - pad - x, up);
            if (foot) { // heute – und wenn es passt, auch morgen
                font(fs, accent, false, true); String z = one; Calendar k = (Calendar) now.clone(); k.add(Calendar.DAY_OF_MONTH, 1); String n = nextName(ev, k);
                String more = "  ·  " + when(1, k, en) + ": " + n; if (!e.isEmpty() && !n.isEmpty() && p.measureText(z + more) <= max) z += more;
                c.drawText(fit(z, max), pad, h - pad - fs * (foot2 ? 1.37f : 0.12f), p);
                if (foot2) { font(fs, alpha(text, 0.88f), false, false); c.drawText(fit(why, max), pad, h - pad - fs * 0.12f, p); }
            }
        } else { // klein: nur heute
            float s = clamp(Math.min(in * 0.15f, max * 0.13f), 11.5f, 16), y = pad; boolean top = in >= 58;
            if (!top) { // sehr klein: Zahl links, Wochentag und Monat rechts
                float b = clamp(Math.min(in * 1.05f, max * 0.42f), 22, 54), q = clamp(in * 0.36f, 11.5f, 15); font(b, text, true, true); c.drawText(num, pad, h / 2 + b * 0.36f, p); float x = pad + p.measureText(num) + 8, m = w - pad - x;
                font(q, accent, false, true); c.drawText(fit(fmt(m >= 78 ? "EEEE" : "EEE", lo, now).replace(".", ""), m), x, h / 2 - q * 0.22f, p); font(q, alpha(text, 0.85f), false, false); c.drawText(fit(fmt(m >= 78 ? "LLLL" : "LLL", lo, now).replace(".", ""), m), x, h / 2 + q * 1.02f, p);
                return;
            }
            if (top) { font(s, accent, false, true); String wd = fit(fmt(max >= 85 ? "EEEE" : "EEE", lo, now), max); c.drawText(wd, (w - p.measureText(wd)) / 2, y + s * 0.86f, p); y += s * 1.25f; }
            boolean mo = in >= 76; List<String> l = null; int n = 0; float bot = h - pad - (mo ? s * 1.3f : 0);
            if (in >= 125) { font(s, accent, false, true); l = wrap(one, max); n = Math.min(in >= 150 ? 3 : 2, l.size()); bot -= n * s * 1.25f + 2; }
            float b = clamp(Math.min((bot - y) / 0.84f, max * 0.75f), 24, 110); font(b, text, true, true); c.drawText(num, (w - p.measureText(num)) / 2, (y + bot) / 2 + b * 0.36f, p);
            y = bot;
            if (mo) { font(s, alpha(text, 0.85f), false, false); String m = fit(fmt(max >= 105 ? "LLLL yyyy" : "LLLL", lo, now), max); c.drawText(m, (w - p.measureText(m)) / 2, y + s, p); y += s * 1.4f; }
            for (int i = 0; i < n; i++) { font(s, accent, false, true); String z = i == n - 1 && l.size() > n ? fit(l.get(i) + " …", max) : fit(l.get(i), max); c.drawText(z, (w - p.measureText(z)) / 2, y + s * 0.86f, p); y += s * 1.25f; }
        }
    }
    private static String nextName(JSONObject ev, Calendar k) { return ev == null ? "" : ev.optString(key(k), ""); }
    /** Eine Zeile: das Fest von heute, sonst was als Nächstes kommt, sonst die Zeit im Kirchenjahr. */
    private static String one(JSONObject ev, Calendar now, String today, String season, boolean en) {
        if (!today.isEmpty()) return today;
        Calendar k = (Calendar) now.clone();
        for (int i = 1; i <= 3; i++) { k.add(Calendar.DAY_OF_MONTH, 1); String n = nextName(ev, k); if (!n.isEmpty()) return when(i, k, en) + ": " + n; }
        return season;
    }
    private static String when(int days, Calendar k, boolean en) { return days == 1 ? (en ? "Tomorrow" : "Morgen") : days == 2 ? (en ? "In 2 days" : "Übermorgen") : fmt(en ? "MMM d" : "d.M.", en ? Locale.US : Locale.GERMANY, k); }

    /** Heute: Name und woran wir denken – danach, was als Nächstes kommt. So viel, wie Platz ist. */
    private void agenda(JSONObject ev, JSONObject info, Calendar now, String line, String why, boolean en, float x, float y, float max, float end, float fs) {
        float lead = 1.25f, step = fs * lead; Calendar k = (Calendar) now.clone(); int days = 0; String n = "";
        while (days < 120 && n.isEmpty()) { k.add(Calendar.DAY_OF_MONTH, 1); days++; n = nextName(ev, k); }
        int room = (int) ((end - y + fs * 0.25f) / step); if (room < 1) return;
        boolean next = !n.isEmpty() && room >= 2; int used = next ? 1 : 0;
        font(fs, accent, false, true); List<String> a = wrap(line, max); int an = Math.min(a.size(), Math.max(1, Math.min(2, room - used))); y = lines(a, x, y, fs, lead, an, max) + fs * 0.25f; used += an;
        if (!why.isEmpty() && room - used >= 1) { font(fs, alpha(text, 0.9f), false, false); List<String> b = wrap(why, max); if (next && b.size() == room - used + 1) { next = false; used--; } int bn = Math.min(b.size(), Math.min(4, room - used)); y = lines(b, x, y, fs, lead, bn, max) + fs * 0.25f; }
        for (boolean first = true; next && y + fs <= end + 1; first = false) {
            if (first && end - y > fs * 1.7f) y += fs * 0.45f;
            String w1 = when(days, k, en) + ": "; font(fs, alpha(text, 0.7f), false, false); c.drawText(w1, x, y + fs * 0.86f, p); float dw = p.measureText(w1);
            font(fs, text, false, true); c.drawText(fit(n, max - dw), x + dw, y + fs * 0.86f, p); y += step;
            String wi = first && info != null ? info.optString(key(k), "") : "";
            if (!wi.isEmpty() && end - y >= step * 2) { font(fs, alpha(text, 0.75f), false, false); y = lines(wrap(wi, max), x, y, fs, lead, 2, max) + fs * 0.25f; }
            n = ""; while (days < 200 && n.isEmpty()) { k.add(Calendar.DAY_OF_MONTH, 1); days++; n = nextName(ev, k); }
            next = !n.isEmpty();
        }
    }
    private static int offset(Calendar now) { Calendar f = (Calendar) now.clone(); f.set(Calendar.DAY_OF_MONTH, 1); return (f.get(Calendar.DAY_OF_WEEK) + 5) % 7; }
    private static int rows(Calendar now) { return (offset(now) + now.getActualMaximum(Calendar.DAY_OF_MONTH) + 6) / 7; }

    private void center(String t, float cx, float cy, float s) { c.drawText(t, cx - p.measureText(t) / 2, cy + s * 0.36f, p); }
    private void dayCell(String z, float cx, float cy, float s, float r, boolean today, boolean event) {
        if (today) { p.setStyle(Paint.Style.FILL); p.setColor(accent); c.drawCircle(cx, cy, r, p); }
        font(s, today ? onAccent() : event ? accent : text, false, today || event); center(z, cx, cy, s);
    }
    private static final String[][] DAYS = {{"M", "D", "M", "D", "F", "S", "S"}, {"M", "T", "W", "T", "F", "S", "S"}};

    private void month(JSONObject ev, Calendar now, boolean en, float x, float y, float gw, float gh) {
        Calendar f = (Calendar) now.clone(); f.set(Calendar.DAY_OF_MONTH, 1);
        int off = offset(now), n = now.getActualMaximum(Calendar.DAY_OF_MONTH), today = now.get(Calendar.DAY_OF_MONTH);
        float cw = gw / 7, rh = gh / (rows(now) + 1), s = clamp(Math.min(rh * 0.66f, cw * 0.56f), 9, 22), r = Math.min(Math.min(rh, cw) * 0.5f, s * 0.95f);
        for (int i = 0; i < 7; i++) { font(Math.max(10, s * 0.8f), alpha(text, 0.62f), false, true); center(DAYS[en ? 1 : 0][i], x + cw * (i + 0.5f), y + rh * 0.5f, s * 0.8f); }
        for (int d = 1; d <= n; d++) { int k = off + d - 1; f.set(Calendar.DAY_OF_MONTH, d); dayCell(String.valueOf(d), x + cw * (k % 7 + 0.5f), y + rh * (k / 7 + 1.5f), s, r, d == today, ev != null && ev.has(key(f))); }
    }
    private void week(JSONObject ev, Calendar now, boolean en, float x, float y, float gw, float gh) {
        Calendar k = (Calendar) now.clone(); int di = (now.get(Calendar.DAY_OF_WEEK) + 5) % 7; k.add(Calendar.DAY_OF_MONTH, -di);
        float cw = gw / 7, s = clamp(Math.min(gh * 0.36f, cw * 0.56f), 11, 21), ls = Math.max(10, s * 0.75f); boolean two = gh >= s * 1.5f + ls * 1.4f; float bh = (two ? ls * 1.5f : 0) + s * 1.7f, y0 = y + (gh - bh) / 2;
        for (int i = 0; i < 7; i++) {
            float cx = x + cw * (i + 0.5f);
            if (two) { font(ls, alpha(text, 0.62f), false, true); center(DAYS[en ? 1 : 0][i], cx, y0 + ls * 0.6f, ls); }
            dayCell(String.valueOf(k.get(Calendar.DAY_OF_MONTH)), cx, y0 + bh - s * 0.85f, s, Math.min(s * 0.92f, cw * 0.5f), i == di, ev != null && ev.has(key(k)));
            k.add(Calendar.DAY_OF_MONTH, 1);
        }
    }

    // ---------- Tagesblatt: Zahl und Wochentag ----------

    private void sheet(JSONObject ev, JSONObject info, Calendar now, String season, boolean en) {
        Locale lo = en ? Locale.US : Locale.GERMANY; String num = String.valueOf(now.get(Calendar.DAY_OF_MONTH)), e = nextName(ev, now), why = e.isEmpty() || info == null ? "" : info.optString(key(now), "");
        boolean side = w >= h * 1.55f && w >= 190; float pw = side ? Math.min(h * 1.05f, w * 0.42f) : w, band = clamp(h * 0.24f, 18, 46), rad = Math.min(22, Math.min(w, h) * 0.2f);
        // farbiger Streifen wie bei einem Abreißkalender
        p.setStyle(Paint.Style.FILL); p.setColor(accent); p.setXfermode(new android.graphics.PorterDuffXfermode(android.graphics.PorterDuff.Mode.SRC_ATOP)); c.drawRect(new RectF(0, 0, w, band), p); p.setXfermode(null);
        float s = clamp(band * 0.56f, 11.5f, 24); font(s, onAccent(), false, true); String wd = fmt("EEEE", lo, now); if (p.measureText(wd) > pw - 12 && !side) wd = fmt("EEE", lo, now).replace(".", "");
        if (side) { c.drawText(wd, pad, band / 2 + s * 0.36f, p); } else center(wd, w / 2, band / 2, s);
        float f = clamp((h - band) * 0.15f, 11.5f, 20); boolean foot = h - band >= 58; float bot = h - (foot ? f * 1.9f : 4), b = clamp(Math.min((bot - band) * 1.02f, pw * 0.72f), 24, 220);
        font(b, text, true, true); center(num, pw / 2, (band + bot) / 2, b);
        font(f, alpha(text, 0.85f), false, true); String m = fmt("LLLL", lo, now); if (p.measureText(m) > pw - 12) m = fmt("LLL", lo, now).replace(".", "");
        if (foot) center(fit(m, pw - 8), pw / 2, h - f * 1.15f, f);
        if (side) { float q = clamp(Math.min(h * 0.12f, w * 0.05f), 12.5f, 18), top = band + q * 0.7f; agenda(ev, info, now, e.isEmpty() ? season : e, why, en, pw + 4, top, w - pw - 4 - pad, h - pad * 0.7f, q); }
    }

    // ---------- Uhr mit Datum und Vers ----------

    /** Wo die Uhrzeit steht: links, rechts, Grundlinie, Schriftgröße (alles in dp). Die Ziffern zeichnet Androids eigene TextClock darüber. */
    static float[] clockBox(float w, float h) {
        float pad = clamp(Math.min(w, h) * 0.09f, 9, 20); boolean side = h < 150 && w >= 300;
        float bw = side ? w * 0.42f : w, date = clamp(h * 0.1f, 12, 20), size;
        if (side || h < 150) size = Math.min((bw - 2 * pad) / 2.75f, (h - 2 * pad - (h >= 62 ? date * 1.5f : 0)) / 0.76f); else size = Math.min((bw - 2 * pad) / 2.75f, h * 0.38f);
        size = clamp(size, 20, 170); float all = size * 0.72f + (h >= 62 ? date * 1.55f : 0), top = side || h < 150 ? (h - all) / 2 : pad + size * 0.04f;
        return new float[] {side ? pad : 0, side ? bw : w, top + size * 0.72f, size, side ? 1 : 0, date};
    }
    private void clock(String verse, String ref, Calendar now, boolean en) {
        Locale lo = en ? Locale.US : Locale.GERMANY; float[] b = clockBox(w, h); boolean side = b[4] > 0; float cx = (b[0] + b[1]) / 2, bw = b[1] - b[0] - (side ? 0 : 2 * pad), ds = b[5], y = b[2];
        if (h >= 62) {
            String[] f = en ? new String[] {"EEEE, MMMM d", "EEE, MMM d"} : new String[] {"EEEE, d. MMMM", "EEE, d. MMM"}; font(ds, accent, false, true);
            String t = fmt(f[0], lo, now); while (p.measureText(t) > bw && ds > 12) { ds -= 0.5f; font(ds, accent, false, true); } if (p.measureText(t) > bw) t = fmt(f[1], lo, now); while (p.measureText(t) > bw && ds > 10.5f) { ds -= 0.5f; font(ds, accent, false, true); }
            c.drawText(fit(t, bw), cx - Math.min(bw, p.measureText(t)) / 2, y + b[5] * 1.45f, p); y += b[5] * 1.55f;
        }
        float x = side ? b[1] + pad : pad, max = w - pad - x, y0 = side ? pad : y + b[5] * 0.75f, y1 = h - pad, rs = clamp(ts, 12, 15), lead = 1.3f, size = clamp(Math.min(w * 0.075f, h * 0.1f), 14, 28);
        if (y1 - y0 < 32 || (!side && h < 150)) return;
        boolean src = y1 - y0 >= 52; float end = y1 - (src ? rs * 1.6f : 0); List<String> l;
        while (true) { font(size, text, true, false); l = wrap(verse, max); if ((l.size() - 1) * size * lead + size <= end - y0 || size <= 13) break; size = Math.max(13, size - 0.5f); }
        int n = Math.max(1, (int) ((end - y0 - size) / (size * lead)) + 1), z = Math.min(n, l.size()); float need = (z - 1) * size * lead + size, yy = y0 + Math.max(0, (end - y0 - need) / 2);
        for (int i = 0; i < z; i++) { String q = i == n - 1 && l.size() > n ? fit(l.get(i) + " …", max) : l.get(i); c.drawText(q, side ? x : (w - p.measureText(q)) / 2, yy + size * 0.86f + i * size * lead, p); }
        if (src) { font(rs, alpha(text, 0.82f), false, false); String q = fit(ref, max); c.drawText(q, side ? x : (w - p.measureText(q)) / 2, h - pad - rs * 0.12f, p); }
    }

    // ---------- Wetter ----------

    /** Wetterzeichen und Name zum WMO-Code. */
    static String[] sky(int k, boolean day, boolean en) {
        if (k == 0) return new String[] {day ? "☀️" : "🌙", en ? "Clear" : "Klar"};
        if (k == 1) return new String[] {day ? "🌤️" : "🌙", en ? "Mostly clear" : "Meist klar"};
        if (k == 2) return new String[] {day ? "⛅" : "☁️", en ? "Partly cloudy" : "Teils bewölkt"};
        if (k == 3) return new String[] {"☁️", en ? "Overcast" : "Bedeckt"};
        if (k == 45 || k == 48) return new String[] {"🌫️", en ? "Fog" : "Nebel"};
        if (k >= 51 && k <= 57) return new String[] {"🌦️", en ? "Drizzle" : "Nieselregen"};
        if (k >= 61 && k <= 67) return new String[] {"🌧️", en ? "Rain" : "Regen"};
        if (k >= 71 && k <= 77) return new String[] {"🌨️", en ? "Snow" : "Schnee"};
        if (k >= 80 && k <= 82) return new String[] {"🌧️", en ? "Showers" : "Schauer"};
        if (k == 85 || k == 86) return new String[] {"🌨️", en ? "Snow showers" : "Schneeschauer"};
        if (k >= 95) return new String[] {"⛈️", en ? "Thunderstorm" : "Gewitter"};
        return new String[] {"☁️", ""};
    }
    private static String deg(double t) { long r = Math.round(t); return (r == 0 ? 0 : r) + "°"; }
    private void weather(JSONObject x, Calendar now, boolean en) {
        JSONArray days = x == null ? null : x.optJSONArray("d"); float max = w - 2 * pad, in = h - 2 * pad;
        if (days == null || !x.has("t")) { body(en ? "Weather" : "Wetter", x != null && x.has("city") ? (en ? "Loading the weather for " : "Wetter wird geladen für ") + x.optString("city") + " …" : en ? "Tap and choose your city in the app." : "Antippen und in der App deinen Ort wählen.", ""); return; }
        int from = 0; String today = key(now); while (from < days.length() - 1 && days.optJSONObject(from).optString("d").compareTo(today) < 0) from++;
        JSONObject t0 = days.optJSONObject(from); boolean old = now.getTimeInMillis() - x.optLong("at") > 6 * 3600000L; int rain = t0.optInt("r", -1);
        String[] sk = old ? sky(t0.optInt("c"), true, en) : sky(x.optInt("c"), x.optInt("day", 1) == 1, en); String temp = old ? deg(t0.optDouble("hi")) : deg(x.optDouble("t")), hl = deg(t0.optDouble("hi")) + " / " + deg(t0.optDouble("lo"));
        int left = days.length() - from; float fs = clamp(ts, 12, 16);
        boolean list = in >= 200 && left > 2, strip = !list && in >= 128 && w >= 200 && left > 2, side = !list && !strip && w >= 235 && left > 2;
        float headH = list ? clamp(in * 0.36f, 84, 130) : strip ? in * 0.5f : in, headW = side ? max * 0.46f : max;
        // Kopf: Ort, Temperatur, Zeichen
        float y = pad; boolean name = headH >= 58; if (name) y = title(x.optString("city"), pad, headW) + 2;
        float room = pad + headH - y, foot = room >= 62 ? fs * 1.35f * (list || strip || room < 88 ? 1 : 2) : 0, b = clamp(Math.min((room - foot) * 0.98f, headW * 0.42f), 22, 92), cy = y + (room - foot) / 2;
        font(b, text, false, true); c.drawText(temp, pad, cy + b * 0.36f, p); float tw = p.measureText(temp), e = Math.min(b * 0.86f, headW - tw - 8);
        if (e >= 16) { font(e, text, false, false); c.drawText(sk[0], pad + headW - p.measureText(sk[0]), cy + e * 0.36f, p); }
        if (foot > 0) {
            font(fs, alpha(text, 0.92f), false, false); String rn = rain >= 20 ? "  ·  ☔ " + rain + " %" : "", ln = sk[1] + "  ·  " + hl;
            if (foot < fs * 2) { if (p.measureText(ln + rn) <= headW) ln += rn; else if (p.measureText(ln) > headW) ln = hl; c.drawText(fit(ln, headW), pad, pad + headH - fs * 0.25f, p); }
            else { c.drawText(fit(sk[1], headW), pad, pad + headH - fs * 1.55f, p); c.drawText(fit(p.measureText(hl + rn) <= headW ? hl + rn : hl, headW), pad, pad + headH - fs * 0.2f, p); }
        }
        if (!list && !strip && !side) return;
        // die nächsten Tage
        Locale lo = en ? Locale.US : Locale.GERMANY; Calendar k = (Calendar) now.clone(); float y0 = side ? pad : pad + headH + fs * 0.4f, x0 = side ? pad + headW + 14 : pad, gw = w - pad - x0, gh = h - pad - y0;
        if (!side) { p.setStyle(Paint.Style.FILL); p.setColor(alpha(text, 0.18f)); c.drawRect(new RectF(pad, y0 - 1, w - pad, y0), p); y0 += fs * 0.3f; gh -= fs * 0.3f; }
        int n = list ? Math.min(left - 1, Math.max(1, (int) (gh / 25))) : Math.min(left - 1, Math.min(5, Math.max(1, (int) (gw / 42))));
        for (int i = 1; i <= n; i++) {
            JSONObject q = days.optJSONObject(from + i); k.add(Calendar.DAY_OF_MONTH, 1); String wd = fmt("EEE", lo, k).replace(".", ""), ic = sky(q.optInt("c"), true, en)[0], hi = deg(q.optDouble("hi")), lw = deg(q.optDouble("lo"));
            if (list) {
                float rh = gh / n, s = clamp(rh * 0.5f, 13, 18), my = y0 + rh * (i - 0.5f); font(s, text, false, true); c.drawText(max >= 210 ? fmt("EEEE", lo, k) : wd, pad, my + s * 0.36f, p);
                font(s, alpha(text, 0.62f), false, false); float a = w - pad - Math.max(p.measureText("-88°"), p.measureText(lw)); c.drawText(lw, w - pad - p.measureText(lw), my + s * 0.36f, p);
                font(s, text, false, true); c.drawText(hi, a - 6 - p.measureText(hi), my + s * 0.36f, p); float hx = a - 6 - Math.max(p.measureText("-88°"), p.measureText(hi)); font(s * 1.15f, text, false, false); c.drawText(ic, hx - 8 - p.measureText(ic), my + s * 0.42f, p);
            } else {
                float cw = gw / n, cx = x0 + cw * (i - 0.5f), s = clamp(Math.min(gh * 0.19f, cw * 0.32f), 11.5f, 17), g = clamp(Math.min(gh * 0.34f, cw * 0.62f), 15, 34); boolean two = gh >= s * 2.5f + g + 6; float all = s * (two ? 2.5f : 1.25f) + g, t = y0 + Math.max(0, (gh - all) / 2);
                font(s, alpha(text, 0.75f), false, true); center(wd, cx, t + s * 0.5f, s); font(g, text, false, false); center(ic, cx, t + s * 1.2f + g * 0.5f, g); if (two) { font(s, text, false, true); center(hi, cx, t + s * 1.95f + g, s); }
            }
        }
    }

    // ---------- Bild mit Vers ----------

    private void picture(String t, String ref) {
        float max = w - 2 * pad, rs = clamp(ts, 12, 15), s = clamp(Math.min(w * 0.08f, h * 0.085f), 14, 28), lead = 1.28f, room = Math.max(s, h * 0.52f - rs * 1.6f); List<String> l;
        while (true) { font(s, text, true, false); l = wrap(t, max); if ((l.size() - 1) * s * lead + s <= room || s <= 14) break; s = Math.max(14, s - 0.5f); }
        int n = Math.max(1, (int) ((room - s) / (s * lead)) + 1); float need = (Math.min(n, l.size()) - 1) * s * lead + s;
        if (text == 0xFFFFFFFF) p.setShadowLayer(4, 0, 1, 0xB0000000);
        lines(l, pad, h - pad - rs * 1.7f - need, s, lead, n, max);
        font(rs, accent, false, true); c.drawText(fit(ref, max), pad, h - pad - rs * 0.12f, p);
        p.clearShadowLayer();
    }
}
