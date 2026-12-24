package de.bddha0.jesusbibel;

import android.content.Intent;
import android.os.Build;
import android.os.Bundle;
import android.view.Display;
import android.view.WindowManager;
import androidx.activity.OnBackPressedCallback;
import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {
    @Override public void onCreate(Bundle state) {
        registerPlugin(WidgetPlugin.class);
        registerPlugin(SoundPlugin.class);
        remember(getIntent());
        super.onCreate(state);
        smooth(); wake(getIntent());
        // Zurück-Taste: erst in der App zurückgehen, nicht gleich die App verlassen
        getOnBackPressedDispatcher().addCallback(this, new OnBackPressedCallback(true) {
            @Override public void handleOnBackPressed() {
                if (getBridge() == null || getBridge().getWebView() == null) { moveTaskToBack(true); return; }
                getBridge().getWebView().evaluateJavascript("window.appBack ? appBack() : false", r -> { if (!"true".equals(r)) moveTaskToBack(true); });
            }
        });
    }
    /** Klingelt der Wecker, darf die App über dem Sperrbildschirm erscheinen. */
    private void wake(Intent i) { boolean on = i != null && i.getBooleanExtra("jesus_ring", false) && TonService.ringing; if (Build.VERSION.SDK_INT >= 27) { setShowWhenLocked(on); setTurnScreenOn(on); } }
    /** Schnellste Bildrate des Handys nutzen (90/120 Hz), damit das Scrollen flüssig ist. */
    @SuppressWarnings("deprecation")
    private void smooth() {
        try {
            Display d = Build.VERSION.SDK_INT >= 30 ? getDisplay() : getWindowManager().getDefaultDisplay();
            if (d == null) return;
            Display.Mode now = d.getMode(), best = now;
            for (Display.Mode m : d.getSupportedModes())
                if (m.getPhysicalWidth() == now.getPhysicalWidth() && m.getPhysicalHeight() == now.getPhysicalHeight() && m.getRefreshRate() > best.getRefreshRate()) best = m;
            if (best == now) return;
            WindowManager.LayoutParams p = getWindow().getAttributes();
            p.preferredDisplayModeId = best.getModeId();
            getWindow().setAttributes(p);
        } catch (Exception e) { /* dann bleibt die normale Bildrate */ }
    }
    @Override protected void onNewIntent(Intent i) { remember(i); wake(i); super.onNewIntent(i); }
    /** Ein Widget wurde angetippt → die App öffnet die passende Seite. */
    private void remember(Intent i) { String p = i == null ? null : i.getStringExtra("jesus_page"); if (p != null) { WidgetPlugin.openPage = p; i.removeExtra("jesus_page"); } }
}
