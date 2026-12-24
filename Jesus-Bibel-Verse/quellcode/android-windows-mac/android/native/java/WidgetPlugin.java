package de.bddha0.jesusbibel;

import android.app.WallpaperManager;
import android.appwidget.AppWidgetManager;
import android.content.ComponentName;
import android.content.ContentResolver;
import android.content.ContentValues;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.net.Uri;
import android.os.Build;
import android.provider.MediaStore;
import android.util.Base64;
import androidx.core.content.FileProvider;
import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;
import java.io.File;
import java.io.FileOutputStream;
import java.io.OutputStream;

/** Brücke zwischen App und Android: Widgets, App-Symbol, Bild speichern/teilen, Hintergrundbild. */
@CapacitorPlugin(name = "JesusWidgets")
public class WidgetPlugin extends Plugin {
    static volatile String openPage = "";
    static final String[] ICONS = {/*ICONS*/};

    @PluginMethod public void update(PluginCall call) {
        getContext().getSharedPreferences(JesusWidget.PREFS, Context.MODE_PRIVATE).edit().putString("data", call.getString("json", "{}")).commit();
        JesusWidget.refreshAll(getContext());
        call.resolve();
    }

    /** Im Widget angezündete Kerzen an die App übergeben (danach zählt die App sie mit). */
    @PluginMethod public void takeCandles(PluginCall call) {
        JSObject r = new JSObject();
        synchronized (JesusWidget.class) { android.content.SharedPreferences s = getContext().getSharedPreferences(JesusWidget.PREFS, Context.MODE_PRIVATE); r.put("n", s.getInt("candles", 0)); s.edit().putInt("candles", 0).commit(); }
        call.resolve(r);
    }

    @PluginMethod public void getOpen(PluginCall call) {
        JSObject r = new JSObject(); r.put("page", openPage); openPage = "";
        call.resolve(r);
    }

    @PluginMethod public void pin(PluginCall call) {
        JSObject r = new JSObject(); boolean ok = false;
        Class<? extends JesusWidget> k = JesusWidget.ALL.get(call.getString("kind", "verse"));
        if (k != null && Build.VERSION.SDK_INT >= 26) {
            AppWidgetManager m = getContext().getSystemService(AppWidgetManager.class);
            ok = m != null && m.isRequestPinAppWidgetSupported() && m.requestPinAppWidget(new ComponentName(getContext(), k), null, null);
        }
        r.put("ok", ok); call.resolve(r);
    }

    private static byte[] bytes(PluginCall call) { return Base64.decode(call.getString("data", ""), Base64.DEFAULT); }

    @PluginMethod public void setPicture(PluginCall call) {
        try (FileOutputStream o = new FileOutputStream(JesusWidget.pictureFile(getContext()))) { o.write(bytes(call)); }
        catch (Exception e) { call.reject("Bild konnte nicht gespeichert werden"); return; }
        JesusWidget.refreshAll(getContext());
        call.resolve();
    }

    @PluginMethod public void saveImage(PluginCall call) {
        if (Build.VERSION.SDK_INT < 29) { call.reject("alte Android-Version"); return; }
        ContentResolver cr = getContext().getContentResolver();
        ContentValues v = new ContentValues();
        v.put(MediaStore.MediaColumns.DISPLAY_NAME, call.getString("name", "Jesus.png"));
        v.put(MediaStore.MediaColumns.MIME_TYPE, "image/png");
        v.put(MediaStore.MediaColumns.RELATIVE_PATH, "Pictures/Jesus");
        Uri u = cr.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, v);
        if (u == null) { call.reject("Galerie nicht erreichbar"); return; }
        try (OutputStream o = cr.openOutputStream(u)) { if (o == null) throw new java.io.IOException(); o.write(bytes(call)); call.resolve(); }
        catch (Exception e) { cr.delete(u, null, null); call.reject("Speichern fehlgeschlagen"); }
    }

    @PluginMethod public void shareImage(PluginCall call) {
        try {
            File f = new File(getContext().getCacheDir(), "teilen.png");
            try (FileOutputStream o = new FileOutputStream(f)) { o.write(bytes(call)); }
            Uri u = FileProvider.getUriForFile(getContext(), getContext().getPackageName() + ".fileprovider", f);
            Intent i = new Intent(Intent.ACTION_SEND).setType("image/png").putExtra(Intent.EXTRA_STREAM, u).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            i.setClipData(android.content.ClipData.newRawUri("", u));
            getActivity().startActivity(Intent.createChooser(i, null).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION));
            call.resolve();
        } catch (Exception e) { call.reject("Teilen fehlgeschlagen"); }
    }

    @PluginMethod public void setWallpaper(PluginCall call) {
        try {
            byte[] b = bytes(call); Bitmap bm = BitmapFactory.decodeByteArray(b, 0, b.length);
            WallpaperManager.getInstance(getContext()).setBitmap(bm);
            call.resolve();
        } catch (Exception e) { call.reject("Hintergrund konnte nicht gesetzt werden"); }
    }

    /** App-Symbol wechseln: genau ein „activity-alias“ ist eingeschaltet. */
    @PluginMethod public void setIcon(PluginCall call) {
        String want = call.getString("name", "standard"); boolean known = false;
        for (String n : ICONS) known |= n.equals(want);
        if (!known) { call.reject("unbekanntes Symbol"); return; }
        PackageManager pm = getContext().getPackageManager(); String pk = getContext().getPackageName();
        pm.setComponentEnabledSetting(new ComponentName(pk, "de.bddha0.jesusbibel.Icon_" + want), PackageManager.COMPONENT_ENABLED_STATE_ENABLED, PackageManager.DONT_KILL_APP);
        for (String n : ICONS) if (!n.equals(want))
            pm.setComponentEnabledSetting(new ComponentName(pk, "de.bddha0.jesusbibel.Icon_" + n), PackageManager.COMPONENT_ENABLED_STATE_DISABLED, PackageManager.DONT_KILL_APP);
        call.resolve();
    }
}
