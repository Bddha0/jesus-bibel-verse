package de.bddha0.jesusbibel;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.os.Build;

/** Startet den Wecker zur richtigen Zeit und stellt ihn nach einem Neustart des Handys wieder. */
public class WeckerReceiver extends BroadcastReceiver {
    @Override public void onReceive(Context c, Intent i) {
        String a = String.valueOf(i.getAction());
        if (!a.equals("de.bddha0.jesusbibel.WECKEN")) { TonService.plan(c); return; }
        Intent s = new Intent(c, TonService.class).setAction(TonService.RING);
        if (Build.VERSION.SDK_INT >= 26) c.startForegroundService(s); else c.startService(s);
    }
}
