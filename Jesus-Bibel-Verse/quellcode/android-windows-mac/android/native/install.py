#!/usr/bin/env python3
"""Baut Widgets, Symbole und die Brücke in das von Capacitor erzeugte Android-Projekt ein.
Läuft automatisch nach „npx cap sync“ (siehe package.json → capacitor:sync:after). Mehrfach ausführbar."""
import os, re, shutil, sys
HERE = os.path.dirname(os.path.abspath(__file__)); APP = os.path.join(os.path.dirname(HERE), 'android', 'app', 'src', 'main')
if not os.path.isdir(APP): sys.exit(0)
PK = 'de.bddha0.jesusbibel'
KINDS = [  # Klasse, Kürzel, deutsch, englisch, Breite, Höhe (Zellen)
    ('Verse', 'verse', 'Vers des Tages', 'Verse of the day', 4, 2), ('Cal', 'calendar', 'Kalender', 'Calendar', 4, 4), ('Tasks', 'tasks', 'Aufgaben für heute', 'Today’s tasks', 4, 2),
    ('Rank', 'rank', 'Mein Rang', 'My rank', 4, 2), ('Saying', 'saying', 'Spruch des Tages', 'Quote of the day', 4, 2), ('Fav', 'fav', 'Lieblingsspruch', 'Favorite quote', 4, 2),
    ('Bible', 'bible', 'Weiterlesen', 'Keep reading', 4, 3), ('Picture', 'picture', 'Bild mit Vers', 'Picture with verse', 3, 4)]
icons = ['standard'] + sorted(f[3:-4] for f in os.listdir(os.path.join(HERE, 'res', 'drawable-nodpi')) if f.startswith('ji_'))

def write(path, text):
    p = os.path.join(APP, path); os.makedirs(os.path.dirname(p), exist_ok=True); open(p, 'w', encoding='utf-8').write(text)

J = os.path.join(APP, 'java', *PK.split('.')); os.makedirs(J, exist_ok=True)
for f in os.listdir(os.path.join(HERE, 'java')):
    s = open(os.path.join(HERE, 'java', f), encoding='utf-8').read().replace('/*ICONS*/', ', '.join('"%s"' % i for i in icons)); open(os.path.join(J, f), 'w', encoding='utf-8').write(s)
shutil.copytree(os.path.join(HERE, 'res'), os.path.join(APP, 'res'), dirs_exist_ok=True)
X = '<?xml version="1.0" encoding="utf-8"?>\n'
write('res/layout/jesus_widget.xml', X + '<ImageView xmlns:android="http://schemas.android.com/apk/res/android" android:id="@+id/jesus_widget_image" android:layout_width="match_parent" android:layout_height="match_parent" android:scaleType="fitXY" android:contentDescription="@string/app_name" />\n')
for cls, k, de, en, cw, ch in KINDS:
    write(f'res/xml/jw_{k}.xml', X + f'<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android" android:minWidth="{70*cw-30}dp" android:minHeight="{70*ch-30}dp" android:minResizeWidth="110dp" android:minResizeHeight="60dp" android:targetCellWidth="{cw}" android:targetCellHeight="{ch}" android:resizeMode="horizontal|vertical" android:updatePeriodMillis="1800000" android:widgetCategory="home_screen" android:initialLayout="@layout/jesus_widget" android:previewImage="@drawable/jw_prev_{k}" />\n')
for i in icons[1:]:
    write(f'res/mipmap-anydpi-v26/ji_{i}.xml', X + f'<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android"><background android:drawable="@drawable/ja_{i}" /><foreground android:drawable="@android:color/transparent" /></adaptive-icon>\n')
    os.makedirs(os.path.join(APP, 'res/mipmap-xxhdpi'), exist_ok=True); shutil.copy(os.path.join(HERE, 'res/drawable-nodpi', f'ji_{i}.png'), os.path.join(APP, 'res/mipmap-xxhdpi', f'ji_{i}.png')); 
for i in icons[1:]:
    p = os.path.join(APP, 'res/drawable-nodpi', f'ji_{i}.png')
    if os.path.exists(p): os.remove(p)
esc = lambda s: s.replace("'", "\\'")
write('res/values/jesus_widgets.xml', X + '<resources>' + ''.join(f'<string name="jw_{k}">{esc(en)}</string>' for _, k, _, en, _, _ in KINDS) + '</resources>\n')
write('res/values-de/jesus_widgets.xml', X + '<resources>' + ''.join(f'<string name="jw_{k}">{esc(de)}</string>' for _, k, de, _, _, _ in KINDS) + '</resources>\n')

M = os.path.join(APP, 'AndroidManifest.xml'); m = open(M, encoding='utf-8').read()
m = re.sub(r'\s*<!-- jesus:start -->.*?<!-- jesus:end -->', '', m, flags=re.S)
F = '<intent-filter><action android:name="android.intent.action.MAIN" /><category android:name="android.intent.category.LAUNCHER" /></intent-filter>'
# Startsymbol wandert von der Activity in die „activity-alias“-Einträge (sonst wäre es nicht wechselbar)
m = re.sub(r'<intent-filter>\s*<action android:name="android.intent.action.MAIN" />\s*<category android:name="android.intent.category.LAUNCHER" />\s*</intent-filter>', '<!-- Start über activity-alias -->', m)
add = ['<!-- jesus:start -->']
for i in icons:
    ic = ('android:icon="@mipmap/ic_launcher" android:roundIcon="@mipmap/ic_launcher_round"' if i == 'standard' else f'android:icon="@mipmap/ji_{i}" android:roundIcon="@mipmap/ji_{i}"')
    add.append(f'<activity-alias android:name="{PK}.Icon_{i}" android:targetActivity=".MainActivity" android:enabled="{"true" if i == "standard" else "false"}" android:exported="true" android:label="@string/app_name" {ic}>{F}</activity-alias>')
for cls, k, *_ in KINDS:
    add.append(f'<receiver android:name=".JesusWidget${cls}" android:exported="false" android:label="@string/jw_{k}"><intent-filter><action android:name="android.appwidget.action.APPWIDGET_UPDATE" /></intent-filter><meta-data android:name="android.appwidget.provider" android:resource="@xml/jw_{k}" /></receiver>')
add.append('<!-- jesus:end -->')
m = m.replace('</application>', '    ' + '\n        '.join(add) + '\n    </application>')
if 'SET_WALLPAPER' not in m: m = m.replace('</manifest>', '    <uses-permission android:name="android.permission.SET_WALLPAPER" />\n</manifest>')
open(M, 'w', encoding='utf-8').write(m)
print(f'Android: {len(KINDS)} Widgets und {len(icons)} Symbole eingebaut')
