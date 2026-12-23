package de.bddha0.jesusbibel;

import android.content.Intent;
import android.os.Bundle;
import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {
    @Override public void onCreate(Bundle state) {
        registerPlugin(WidgetPlugin.class);
        remember(getIntent());
        super.onCreate(state);
    }
    @Override protected void onNewIntent(Intent i) { remember(i); super.onNewIntent(i); }
    /** Ein Widget wurde angetippt → die App öffnet die passende Seite. */
    private void remember(Intent i) { String p = i == null ? null : i.getStringExtra("jesus_page"); if (p != null) { WidgetPlugin.openPage = p; i.removeExtra("jesus_page"); } }
}
