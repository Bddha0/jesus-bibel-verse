package de.bddha0.jesusbibel;

import android.app.AlarmManager;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.ServiceInfo;
import android.content.res.AssetFileDescriptor;
import android.media.AudioAttributes;
import android.media.MediaPlayer;
import android.os.Build;
import android.os.Handler;
import android.os.IBinder;
import android.os.Looper;
import android.os.PowerManager;
import java.util.Calendar;

/** Hält die Töne bei ausgeschaltetem Bildschirm am Laufen und lässt den Wecker klingeln. */
public class TonService extends Service {
    static final String KEEP = "keep", STOP = "stop", RING = "ring", SNOOZE = "snooze", OFF = "off", PREFS = "jesus_wecker";
    static volatile boolean ringing = false;
    private final Handler hand = new Handler(Looper.getMainLooper());
    private MediaPlayer player; private PowerManager.WakeLock lock; private float vol = .05f;

    static SharedPreferences prefs(Context c) { return c.getSharedPreferences(PREFS, MODE_PRIVATE); }
    static PendingIntent act(Context c, String a, int id) { return PendingIntent.getService(c, id, new Intent(c, TonService.class).setAction(a), PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE); }
    static PendingIntent open(Context c, boolean ring) {
        Intent i = new Intent(c, MainActivity.class).setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_SINGLE_TOP).putExtra("jesus_page", "toene").putExtra("jesus_ring", ring);
        return PendingIntent.getActivity(c, ring ? 71 : 70, i, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    // ---------- Wecker stellen ----------
    static long next(SharedPreferences p, long now) {
        String days = "," + p.getString("days", "") + ","; boolean once = days.replace(",", "").isEmpty();
        for (int i = 0; i < 8; i++) {
            Calendar c = Calendar.getInstance(); c.setTimeInMillis(now); c.add(Calendar.DAY_OF_YEAR, i);
            c.set(Calendar.HOUR_OF_DAY, p.getInt("hour", 7)); c.set(Calendar.MINUTE, p.getInt("minute", 0)); c.set(Calendar.SECOND, 0); c.set(Calendar.MILLISECOND, 0);
            int d = (c.get(Calendar.DAY_OF_WEEK) + 5) % 7; // 0 = Montag
            if (c.getTimeInMillis() > now && (once || days.contains("," + d + ","))) return c.getTimeInMillis();
        }
        return 0;
    }
    static boolean plan(Context c) { SharedPreferences p = prefs(c); return p.getBoolean("on", false) ? at(c, next(p, System.currentTimeMillis())) : at(c, 0); }
    static boolean at(Context c, long when) {
        AlarmManager am = (AlarmManager) c.getSystemService(ALARM_SERVICE);
        PendingIntent ring = PendingIntent.getBroadcast(c, 72, new Intent(c, WeckerReceiver.class).setAction("de.bddha0.jesusbibel.WECKEN"), PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        am.cancel(ring); if (when <= 0) return true;
        if (Build.VERSION.SDK_INT >= 31 && !am.canScheduleExactAlarms()) return false;
        try { am.setAlarmClock(new AlarmManager.AlarmClockInfo(when, open(c, false)), ring); return true; } catch (SecurityException e) { return false; }
    }

    @Override public IBinder onBind(Intent i) { return null; }

    @Override public int onStartCommand(Intent in, int flags, int id) {
        String a = in == null || in.getAction() == null ? STOP : in.getAction();
        if (a.equals(KEEP)) {
            if (ringing) return START_NOT_STICKY;
            String title = in.getStringExtra("title"); int min = in.getIntExtra("minutes", 0);
            show(note("toene", title == null ? "Jesus" : title, de() ? "Endlosschleife" : "Endless loop", false));
            hand.removeCallbacksAndMessages(null);
            if (min > 0) hand.postDelayed(() -> { SoundPlugin.tell("stop"); end(); }, min * 60000L + 2000);
        } else if (a.equals(RING)) ring();
        else if (a.equals(SNOOZE)) { boolean ok = at(this, System.currentTimeMillis() + 9 * 60000L); quiet(); if (!ok) plan(this); end(); }
        else if (a.equals(OFF)) { quiet(); plan(this); end(); }
        else { if (!ringing) SoundPlugin.tell("stop"); quiet(); end(); }
        return START_NOT_STICKY;
    }
    private boolean de() { return java.util.Locale.getDefault().getLanguage().equals("de"); }

    private Notification note(String channel, String title, String text, boolean alarm) {
        NotificationManager nm = (NotificationManager) getSystemService(NOTIFICATION_SERVICE);
        if (Build.VERSION.SDK_INT >= 26) {
            NotificationChannel ch = new NotificationChannel(channel, alarm ? (de() ? "Wecker" : "Alarm") : (de() ? "Töne" : "Sounds"), alarm ? NotificationManager.IMPORTANCE_HIGH : NotificationManager.IMPORTANCE_LOW);
            ch.setSound(null, null); ch.setLockscreenVisibility(Notification.VISIBILITY_PUBLIC); nm.createNotificationChannel(ch);
        }
        Notification.Builder b = Build.VERSION.SDK_INT >= 26 ? new Notification.Builder(this, channel) : new Notification.Builder(this);
        b.setSmallIcon(alarm ? android.R.drawable.ic_lock_idle_alarm : android.R.drawable.ic_media_play).setContentTitle(title).setContentText(text).setOngoing(true).setVisibility(Notification.VISIBILITY_PUBLIC).setContentIntent(open(this, alarm));
        if (alarm) { b.setCategory(Notification.CATEGORY_ALARM).setPriority(Notification.PRIORITY_MAX).setFullScreenIntent(open(this, true), true);
            b.addAction(new Notification.Action.Builder(null, de() ? "Aufstehen" : "Get up", act(this, OFF, 73)).build()); b.addAction(new Notification.Action.Builder(null, de() ? "Noch 9 Min." : "9 more min", act(this, SNOOZE, 74)).build());
        } else b.setCategory(Notification.CATEGORY_TRANSPORT).addAction(new Notification.Action.Builder(null, de() ? "Stopp" : "Stop", act(this, STOP, 75)).build());
        return b.build();
    }
    private void show(Notification n) { if (Build.VERSION.SDK_INT >= 29) startForeground(7, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK); else startForeground(7, n); }

    private void ring() {
        ringing = true; SharedPreferences p = prefs(this); hand.removeCallbacksAndMessages(null); SoundPlugin.tell("stop");
        show(note("wecker", de() ? "Guten Morgen" : "Good morning", String.format("%02d:%02d", p.getInt("hour", 7), p.getInt("minute", 0)), true));
        lock = ((PowerManager) getSystemService(POWER_SERVICE)).newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "jesus:wecker"); lock.acquire(21 * 60000L);
        if (p.getString("days", "").isEmpty()) { p.edit().putBoolean("on", false).apply(); SoundPlugin.tell("alarmOff"); } else plan(this);
        if (!start(p.getString("tone", "wecker"))) start("wecker");
        vol = .05f; hand.postDelayed(new Runnable() { @Override public void run() { if (player == null) return; vol = Math.min(1f, vol + .02f); try { player.setVolume(vol, vol); } catch (IllegalStateException e) { return; } if (vol < 1f) hand.postDelayed(this, 900); } }, 900);
        hand.postDelayed(() -> { quiet(); end(); }, 20 * 60000L);
    }
    private boolean start(String tone) {
        if (player != null) { player.release(); player = null; }
        try (AssetFileDescriptor f = getAssets().openFd("public/data/sounds/" + tone.replaceAll("[^a-z_]", "") + ".m4a")) {
            player = new MediaPlayer(); player.setAudioAttributes(new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build());
            player.setDataSource(f.getFileDescriptor(), f.getStartOffset(), f.getLength()); player.setLooping(true); player.setVolume(.05f, .05f); player.prepare(); player.start(); return true;
        } catch (Exception e) { return false; }
    }
    private void quiet() { ringing = false; hand.removeCallbacksAndMessages(null); if (player != null) { try { player.stop(); } catch (IllegalStateException e) { /* war schon aus */ } player.release(); player = null; } if (lock != null && lock.isHeld()) lock.release(); lock = null; }
    private void end() { if (Build.VERSION.SDK_INT >= 24) stopForeground(STOP_FOREGROUND_REMOVE); stopSelf(); }
    @Override public void onTaskRemoved(Intent i) { if (!ringing) end(); }
    @Override public void onDestroy() { quiet(); super.onDestroy(); }
}
