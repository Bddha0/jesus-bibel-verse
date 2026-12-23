#!/usr/bin/env python3
"""Lädt gemeinfreie Bibeltexte (Luther 1912, King James) und legt sie kompakt
als JSON in das Projekt. Läuft beim Bauen auf GitHub (nicht auf deinem PC).

Quellen (der Reihe nach probiert):
  1. eBible.org – „VPL“-Textdateien (ein Vers pro Zeile)
  2. getbible.net – API v2

Ausgabe:
  App/Resources/bible_de.json, App/Resources/bible_en.json
      {"books": [ [ [vers1, vers2, ...], ...Kapitel ], ...66 Bücher ]}
  Shared/Resources/daily_verses.json
      Tagesverse mit vollem Text (de + en) für App und Widget
"""
import io
import json
import os
import re
import sys
import time
import urllib.request
import zipfile
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
USFM = ["GEN", "EXO", "LEV", "NUM", "DEU", "JOS", "JDG", "RUT", "1SA", "2SA", "1KI", "2KI", "1CH", "2CH", "EZR",
        "NEH", "EST", "JOB", "PSA", "PRO", "ECC", "SNG", "ISA", "JER", "LAM", "EZK", "DAN", "HOS", "JOL", "AMO",
        "OBA", "JON", "MIC", "NAM", "HAB", "ZEP", "HAG", "ZEC", "MAL", "MAT", "MRK", "LUK", "JHN", "ACT", "ROM",
        "1CO", "2CO", "GAL", "EPH", "PHP", "COL", "1TH", "2TH", "1TI", "2TI", "TIT", "PHM", "HEB", "JAS", "1PE",
        "2PE", "1JN", "2JN", "3JN", "JUD", "REV"]
KJV_CHAPTERS = [50, 40, 27, 36, 34, 24, 21, 4, 31, 24, 22, 25, 29, 36, 10, 13, 10, 42, 150, 31, 12, 8, 66, 52, 5,
                48, 12, 14, 3, 9, 1, 4, 7, 3, 3, 3, 2, 14, 4, 28, 16, 24, 21, 28, 16, 16, 13, 6, 6, 4, 4, 5, 3, 6, 4,
                3, 1, 13, 5, 5, 3, 5, 1, 1, 1, 22]
SOURCES = {
    "de": {"ebible": ["deu1912"], "getbible": ["luther1912", "luther"]},
    "en": {"ebible": ["eng-kjv2006", "eng-kjv"], "getbible": ["kjv"]},
}


def download(url, tries=4):
    last = None
    for i in range(tries):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "Tagesvers-Build/1.0"})
            with urllib.request.urlopen(req, timeout=90) as r:
                return r.read()
        except Exception as e:  # noqa: BLE001
            last = e
            time.sleep(2 * (i + 1))
    raise RuntimeError(f"{url}: {last}")


def clean(text):
    text = re.sub(r"<[^>]+>", "", text or "")
    text = text.replace("¶", "").replace("\u200b", "")
    return re.sub(r"\s+", " ", text).strip()


def to_books(store):
    """store: {(book, chapter, verse): text} -> Listen-Struktur."""
    nested = {}
    for (b, c, v), t in store.items():
        nested.setdefault(b, {}).setdefault(c, {})[v] = t
    books = []
    for b in range(1, 67):
        chs = nested.get(b, {})
        book = []
        for c in range(1, (max(chs) if chs else 0) + 1):
            verses = chs.get(c, {})
            book.append([verses.get(v, "") for v in range(1, max(verses) + 1)] if verses else [])
        books.append(book)
    return books


def complete(books):
    return len(books) == 66 and sum(1 for b in books for c in b if c) >= 1180


def from_ebible(key):
    data = download(f"https://eBible.org/Scriptures/{key}_vpl.zip")
    store = {}
    with zipfile.ZipFile(io.BytesIO(data)) as z:
        names = [n for n in z.namelist() if n.lower().endswith(".txt")]
        if not names:
            raise RuntimeError("keine VPL-Textdatei im Archiv")
        for name in names:
            for line in z.read(name).decode("utf-8-sig", errors="replace").splitlines():
                m = re.match(r"^\s*([1-4A-Z]{3})\s+(\d+):(\d+)\s+(.*)$", line)
                if not m or m.group(1) not in USFM:
                    continue
                b = USFM.index(m.group(1)) + 1
                store[(b, int(m.group(2)), int(m.group(3)))] = clean(m.group(4))
    return to_books(store)


def from_getbible(key):
    store = {}
    jobs = [(b, c) for b in range(1, 67) for c in range(1, KJV_CHAPTERS[b - 1] + 2)]

    def load(job):
        b, c = job
        try:
            d = json.loads(download(f"https://api.getbible.net/v2/{key}/{b}/{c}.json", tries=1))
            return b, c, d.get("verses", [])
        except Exception:  # noqa: BLE001
            return b, c, []

    with ThreadPoolExecutor(max_workers=12) as ex:
        for b, c, verses in ex.map(load, jobs):
            for v in verses:
                try:
                    store[(b, int(v["chapter"]), int(v["verse"]))] = clean(v.get("text", ""))
                except (KeyError, ValueError, TypeError):
                    pass
    return to_books(store)


MIDVASH = {"de": "de/luth1912/luth1912", "en": "en/kjv/kjv"}


def from_midvash(path):
    data = json.loads(download(f"https://raw.githubusercontent.com/midvash/bible-data/main/versions/{path}.json"))
    books_in = data["books"] if isinstance(data, dict) else data
    store = {}
    for bi, book in enumerate(books_in[:66]):
        b = bi + 1
        for ci, ch in enumerate(book.get("chapters", [])):
            c = int(ch.get("chapter", ci + 1)) if isinstance(ch, dict) else ci + 1
            verses = ch.get("verses", []) if isinstance(ch, dict) else ch
            for vi, v in enumerate(verses):
                if isinstance(v, dict):
                    store[(b, c, int(v.get("number", v.get("verse", vi + 1))))] = clean(v.get("text", ""))
                else:
                    store[(b, c, vi + 1)] = clean(str(v))
    return to_books(store)


def local(code):
    """Liegt der Text schon vollständig im Paket, muss nichts geladen werden (spart beim Bauen etwa 6 Minuten)."""
    try:
        with open(os.path.join(ROOT, "App", "Resources", f"bible_{code}.json"), encoding="utf-8") as f:
            books = json.load(f)["books"]
        if complete(books):
            print(f"[{code}] liegt schon im Paket", flush=True)
            return books
    except (OSError, ValueError, KeyError):
        pass
    return None


def fetch(lang):
    if (books := local(lang)):
        return books
    print(f"[{lang}] GitHub midvash/bible-data …", flush=True)
    try:
        books = from_midvash(MIDVASH[lang])
        if complete(books):
            return books
        print("   unvollständig", flush=True)
    except Exception as e:  # noqa: BLE001
        print(f"   nicht verfügbar: {e}", flush=True)
    for key in SOURCES[lang]["ebible"]:
        print(f"[{lang}] eBible.org: {key} …")
        try:
            books = from_ebible(key)
            if complete(books):
                return books
            print("   unvollständig")
        except Exception as e:  # noqa: BLE001
            print(f"   nicht verfügbar: {e}")
    for key in SOURCES[lang]["getbible"]:
        print(f"[{lang}] getbible.net: {key} …")
        try:
            books = from_getbible(key)
            if complete(books):
                return books
            print("   unvollständig")
        except Exception as e:  # noqa: BLE001
            print(f"   nicht verfügbar: {e}")
    sys.exit(f"FEHLER: Bibeltext für '{lang}' konnte nicht geladen werden.")


EXTRA = {"elb": ["elberfelder1905", "elberfelder"], "sch": ["schlachter"]}
EXTRA_EBIBLE = {"elb": ["deuelo", "deu1905"], "sch": ["deusch51", "deuschl"]}


def fetch_extra(code):
    """Zusätzliche gemeinfreie Übersetzungen (Elberfelder 1905, Schlachter 1951). Fehler brechen den Bau nicht ab."""
    if (books := local(code)):
        return books
    for key in EXTRA_EBIBLE[code]:
        print(f"[{code}] eBible.org: {key} …", flush=True)
        try:
            books = from_ebible(key)
            if complete(books):
                return books
        except Exception as e:  # noqa: BLE001
            print(f"   nicht verfügbar: {e}", flush=True)
    for key in EXTRA[code]:
        print(f"[{code}] getbible.net: {key} …", flush=True)
        try:
            books = from_getbible(key)
            if complete(books):
                return books
            print("   unvollständig", flush=True)
        except Exception as e:  # noqa: BLE001
            print(f"   nicht verfügbar: {e}", flush=True)
    return None


def norm(s):
    s = s.lower().replace("ß", "ss")
    return re.sub(r"[^a-zäöü0-9 ]", "", s)


def main():
    icon = os.path.join(ROOT, "App", "Assets.xcassets", "AppIcon.appiconset", "icon.png")
    if not os.path.exists(icon):
        import subprocess
        subprocess.check_call([sys.executable, os.path.join(ROOT, "scripts", "make_icon.py")])
    os.makedirs(os.path.join(ROOT, "App", "Resources"), exist_ok=True)
    bibles = {}
    for lang in ("de", "en"):
        bibles[lang] = fetch(lang)
        path = os.path.join(ROOT, "App", "Resources", f"bible_{lang}.json")
        with open(path, "w", encoding="utf-8") as f:
            json.dump({"books": bibles[lang]}, f, ensure_ascii=False, separators=(",", ":"))
        print(f"Gespeichert: {path} ({os.path.getsize(path) // 1024} KB)")

    for code in ("elb", "sch"):
        books = fetch_extra(code)
        if books:
            path = os.path.join(ROOT, "App", "Resources", f"bible_{code}.json")
            with open(path, "w", encoding="utf-8") as f:
                json.dump({"books": books}, f, ensure_ascii=False, separators=(",", ":"))
            print(f"Gespeichert: {path} ({os.path.getsize(path) // 1024} KB)")
        else:
            print(f"WARNUNG: {code} konnte nicht geladen werden")

    try:
        sys.path.insert(0, os.path.join(ROOT, "scripts"))
        import fetch_photos
        fetch_photos.main()
    except Exception as e:  # noqa: BLE001
        print(f"WARNUNG: Gemälde nicht geladen: {e}")

    src = os.path.join(ROOT, "Shared", "Resources", "verses_source.json")
    with open(src, encoding="utf-8") as f:
        source = json.load(f)
    out = []
    for v in source:
        item = dict(v)
        for lang in ("de", "en"):
            try:
                text = bibles[lang][v["b"] - 1][v["c"] - 1][v["v"] - 1]
            except IndexError:
                text = ""
            item[f"text_{lang}"] = text
            kern = v.get(f"kern_{lang}", "")
            if text and kern and norm(kern.split(",")[0])[:12] not in norm(text):
                print(f"   Hinweis: Kernsatz passt evtl. nicht zu {v['b']} {v['c']}:{v['v']} ({lang}): {text[:60]}")
        item.setdefault("date", None)
        if item["text_de"] and item["text_en"]:
            out.append(item)
        else:
            print(f"   Übersprungen (kein Text): {v['b']} {v['c']}:{v['v']}")
    path = os.path.join(ROOT, "Shared", "Resources", "daily_verses.json")
    with open(path, "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, indent=1)
    print(f"Tagesverse: {len(out)} gespeichert")
    if len(out) < 20:
        sys.exit("FEHLER: zu wenige Tagesverse")


if __name__ == "__main__":
    main()
