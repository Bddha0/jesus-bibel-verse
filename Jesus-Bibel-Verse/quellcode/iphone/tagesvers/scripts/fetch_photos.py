"""Lädt gemeinfreie christliche Gemälde (Wikimedia Commons) als Wallpaper in die App.
Fehler brechen den Bau nicht ab – fehlende Bilder werden in der App einfach ausgeblendet."""
import hashlib
import json
import time
import unicodedata
import os
import urllib.parse
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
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


def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "JesusBibelVerse-Build/1.7 (github.com/Bddha0/jesus-bibel-verse)"})
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read()


def main():
    base = os.path.join(ROOT, "App", "Assets.xcassets")
    ok = 0
    for asset, name in PHOTOS.items():
        n = unicodedata.normalize("NFC", name)
        h = hashlib.md5(n.encode("utf-8")).hexdigest()
        q = urllib.parse.quote(n)
        urls = []
        for wiki in ("commons", "en"):
            for w in (1280, 960):
                urls.append(f"https://upload.wikimedia.org/wikipedia/{wiki}/thumb/{h[0]}/{h[:2]}/{q}/{w}px-{q}")
            urls.append(f"https://upload.wikimedia.org/wikipedia/{wiki}/{h[0]}/{h[:2]}/{q}")
        data = None
        for attempt in range(3):
            for u in urls:
                try:
                    data = get(u)
                    if len(data) > 20000:
                        break
                    data = None
                except Exception as e:  # noqa: BLE001
                    print(f"   {asset}: {u.split('/wikipedia/')[1][:40]} … {e}")
                    if "429" in str(e):
                        time.sleep(8)
                time.sleep(1.5)
            if data:
                break
            time.sleep(10 * (attempt + 1))
        if not data:
            print(f"WARNUNG: {asset} nicht geladen")
            continue
        folder = os.path.join(base, asset + ".imageset")
        os.makedirs(folder, exist_ok=True)
        with open(os.path.join(folder, "p.jpg"), "wb") as f:
            f.write(data)
        with open(os.path.join(folder, "Contents.json"), "w") as f:
            json.dump({"images": [{"filename": "p.jpg", "idiom": "universal"}], "info": {"author": "xcode", "version": 1}}, f)
        ok += 1
        print(f"Bild geladen: {asset} ({len(data) // 1024} KB)")
        time.sleep(2)
    print(f"{ok}/{len(PHOTOS)} Gemälde geladen")


if __name__ == "__main__":
    main()
