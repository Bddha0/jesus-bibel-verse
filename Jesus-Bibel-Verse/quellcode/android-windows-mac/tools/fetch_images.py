"""Lädt die gemeinfreien Gemälde (Wikimedia Commons) für die Wallpaper-Seite."""
import hashlib, os, sys, time, unicodedata, urllib.parse, urllib.request
OUT = sys.argv[1] if len(sys.argv) > 1 else 'web/data/img'
os.makedirs(OUT, exist_ok=True)
PHOTOS = {
    "photo_bloch_gethsemane": "Gethsemane_Carl_Bloch.jpg",
    "photo_bloch_bergpredigt": "Bloch-SermonOnTheMount.jpg",
    "photo_bloch_verklaerung": "Raphael_-_The_Transfiguration_-_Google_Art_Project.jpg",
    "photo_bloch_kreuz": "Christ_at_the_Cross_-_Cristo_en_la_Cruz.jpg",
    "photo_bloch_grablegung": "BurialofChrist_CarlBloch.jpg",
    "photo_bloch_auferstehung": "Bartolomé_Esteban_Murillo_-_Resurrección_del_Señor_-_Google_Art_Project.jpg",
    "photo_hofmann_gethsemane": "Christ_in_Gethsemane.jpg",
    "photo_cranach_oelberg": "Lucas_Cranach_d.Ä._-_Christus_am_Ölberg_(Tokyo).jpg",
    "photo_ge_gethsemane": "Nikolaj_Nikolajewitsch_Ge_001.jpg",
}
UA = {"User-Agent": "JesusBibelVerse-Build/1.1 (github.com/Bddha0/jesus-bibel-verse)"}
ok = 0
for asset, name in PHOTOS.items():
    n = unicodedata.normalize("NFC", name); h = hashlib.md5(n.encode()).hexdigest(); q = urllib.parse.quote(n)
    urls = [f"https://upload.wikimedia.org/wikipedia/commons/thumb/{h[0]}/{h[:2]}/{q}/{w}px-{q}" for w in (1280, 960)]
    urls.append(f"https://upload.wikimedia.org/wikipedia/commons/{h[0]}/{h[:2]}/{q}")
    data = None
    for attempt in range(3):
        for u in urls:
            try:
                with urllib.request.urlopen(urllib.request.Request(u, headers=UA), timeout=60) as r:
                    data = r.read()
                if len(data) > 20000: break
                data = None
            except Exception as e:
                print(f"  {asset}: {e}")
                time.sleep(25 if '429' in str(e) else 3)
        if data: break
        time.sleep(20 * (attempt + 1))
    if data:
        # kleine Vorschau für die Übersicht – spart viel Arbeitsspeicher
        try:
            with urllib.request.urlopen(urllib.request.Request(urls[0].replace('1280px-', '330px-'), headers=UA), timeout=60) as r:
                open(os.path.join(OUT, asset + '_s.jpg'), 'wb').write(r.read())
            time.sleep(1)
        except Exception as e:
            print(f"  Vorschau {asset}: {e}")
        open(os.path.join(OUT, asset + '.jpg'), 'wb').write(data); ok += 1; print(f"Bild: {asset} ({len(data)//1024} KB)"); time.sleep(4)
    else:
        print(f"WARNUNG: {asset} fehlt")
print(f"{ok}/{len(PHOTOS)} Gemälde geladen")
