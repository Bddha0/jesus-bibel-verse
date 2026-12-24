package de.bddha0.jesusbibel;

import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;
import com.getcapacitor.JSObject;
import com.getcapacitor.PermissionState;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;
import com.getcapacitor.annotation.Permission;
import com.getcapacitor.annotation.PermissionCallback;

/** Brücke für Töne und Wecker. */
@CapacitorPlugin(name = "JesusSound", permissions = @Permission(alias = "notify", strings = { "android.permission.POST_NOTIFICATIONS" }))
public class SoundPlugin extends Plugin {
    private static volatile SoundPlugin me;
    @Override public void load() { me = this; }
    static void tell(String event) { SoundPlugin p = me; if (p != null) p.notifyListeners(event, new JSObject()); }

    @PluginMethod public void keep(PluginCall call) {
        Context c = getContext(); Intent s = new Intent(c, TonService.class);
        try {
            if (Boolean.TRUE.equals(call.getBoolean("on", false))) {
                s.setAction(TonService.KEEP).putExtra("title", call.getString("title", "")).putExtra("minutes", (int) call.getInt("minutes", 0));
                if (Build.VERSION.SDK_INT >= 26) c.startForegroundService(s); else c.startService(s);
            } else if (!TonService.ringing) c.stopService(s);
        } catch (RuntimeException e) { /* der Ton läuft trotzdem, solange die App offen ist */ }
        call.resolve();
    }
    @PluginMethod public void alarm(PluginCall call) {
        if (Boolean.TRUE.equals(call.getBoolean("on", false)) && Build.VERSION.SDK_INT >= 33 && getPermissionState("notify") != PermissionState.GRANTED) { requestPermissionForAlias("notify", call, "asked"); return; }
        store(call, true);
    }
    @PermissionCallback private void asked(PluginCall call) { store(call, getPermissionState("notify") == PermissionState.GRANTED); }
    private void store(PluginCall call, boolean allowed) {
        TonService.prefs(getContext()).edit().putBoolean("on", Boolean.TRUE.equals(call.getBoolean("on", false))).putInt("hour", (int) call.getInt("hour", 7)).putInt("minute", (int) call.getInt("minute", 0))
            .putString("days", call.getString("days", "")).putString("tone", call.getString("tone", "wecker")).apply();
        JSObject r = new JSObject(); r.put("ok", TonService.plan(getContext()) && allowed); call.resolve(r);
    }
    @PluginMethod public void state(PluginCall call) { SharedPreferences p = TonService.prefs(getContext()); JSObject r = new JSObject(); r.put("on", p.getBoolean("on", false)); r.put("ringing", TonService.ringing); call.resolve(r); }
    @PluginMethod public void ring(PluginCall call) { getContext().startService(new Intent(getContext(), TonService.class).setAction("snooze".equals(call.getString("action")) ? TonService.SNOOZE : TonService.OFF)); call.resolve(); }
}
