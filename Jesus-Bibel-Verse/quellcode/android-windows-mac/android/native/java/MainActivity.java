package de.bddha0.jesusbibel;

import android.content.Intent;
import android.content.res.Configuration;
import android.os.Build;
import android.os.Bundle;
import android.view.Display;
import android.view.WindowManager;
import androidx.activity.OnBackPressedCallback;
import androidx.core.view.WindowCompat;
import androidx.core.view.WindowInsetsCompat;
import androidx.core.view.WindowInsetsControllerCompat;
import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {
    @Override public void onCreate(Bundle state) {
        registerPlugin(WidgetPlugin.class);
        registerPlugin(SoundPlugin.class);
        remember(getIntent());
        super.onCreate(state);
        smooth(); wake(getIntent()); quer(getResources().getConfiguration());
        // Zurück-Taste: erst in der App zurückgehen, nicht gleich die App verlassen
        getOnBackPressedDispatcher().addCallback(this, new OnBackPressedCallback(true) {
            @Override public void handleOnBackPressed() {
                if (getBridge() == null || getBridge().getWebView() == null) { moveTaskToBack(true); return; }
                getBridge().getWebView().evaluateJavascript("window.appBack ? appBack() : false", r -> { if (!"true".equals(r)) moveTaskToBack(true); });
            }
        });
    }
    @Override public void onConfigurationChanged(Configuration c) { super.onConfigurationChanged(c); quer(c); }
    /** Handy quer: Status- und Tastenleiste ausblenden, ein Wischen vom Rand holt sie kurz zurück. */
    private void quer(Configuration c) {
        try {
            WindowInsetsControllerCompat w = WindowCompat.getInsetsController(getWindow(), getWindow().getDecorView());
            w.setSystemBarsBehavior(WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
            if (c.orientation == Configuration.ORIENTATION_LANDSCAPE && c.smallestScreenWidthDp < 600) w.hide(WindowInsetsCompat.Type.systemBars()); else w.show(WindowInsetsCompat.Type.systemBars());
        } catch (Exception e) { /* dann bleiben die Leisten stehen */ }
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
