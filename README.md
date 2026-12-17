<div align="center">

# GOD – Holy Books

**Eine private iPhone-App für den Glauben – christlich und islamisch, in Deutsch, Englisch und Arabisch.**

![Vorschau der App](docs/vorschau.svg)

*Skizzen der App (Version 2.0)*

</div>

---

## Was die App kann

### ✝ Christlicher Bereich
- **Vers des Tages** mit Widgets für Home- und Sperrbildschirm
- **Ganze Bibel** offline (Luther 1912, King James Version) und Luther 2017 online
- **Gebete** in 11 Kategorien, eigene Gebete, Gebetstagebuch
- **Kalender** mit Kirchenjahr und Festen
- **„Näher zu Jesus“** – 20 Stufen vom Suchenden bis zum Propheten, über 180 Aufgaben, Quiz des Tages und ein **Abschlusstest für Stufe 20**
- **Jesus-KI** – ein KI-Chat für Fragen zu Jesus, Bibel, Gebet und Sorgen
- Wallpaper, Sprüche, Belohnungen (App-Icons, Farben, Schriften)

### ☪ Islamischer Bereich (Schwarz · Gold · Weiß)
- **Koran** – arabischer Text mit Übersetzung (Deutsch/Englisch), wird beim ersten Öffnen geladen und dann offline gespeichert
- **Gebetszeiten** – Fadschr, Dhuhr, Asr, Maghrib, Isha; offline berechnet, mit Standort oder Stadt-Auswahl
- **Hadithe** mit Quellenangabe (Bukhari, Muslim, Tirmidhi …)
- **Sprüche & Erinnerungen**, **Dhikr-Zähler**
- **„Der Weg zu Muhammad“** – 20 Stufen bis „Auf dem geraden Weg“, tägliche Aufgaben, Quiz und Abschlusstest
- **Islam-Assistent** – KI-Chat zu Koran, Hadith und Gebet
- Keine bildlichen Darstellungen des Propheten – stattdessen Moschee, Kalligrafie, geometrische Muster, Halbmond und Sterne

### Für beide
- Auswahl beim ersten Start, **jederzeit umschaltbar** in den Einstellungen – der Fortschritt bleibt in beiden Bereichen getrennt erhalten
- Sprachen: **Deutsch, Englisch, Arabisch** (mit Rechts-nach-links-Darstellung)
- Freischalt-Code für alle Belohnungen, Zurücksetzen von Fortschritt & Statistik
- Update-Prüfung in den Einstellungen

---

## Installieren

1. Unter [Releases](../../releases/latest) die Datei **`GOD-Holy-Books-vX.Y.ipa`** herunterladen
2. Mit **Sideloadly** (Windows/Mac) und einer kostenlosen Apple-ID aufs iPhone laden
3. Auf dem iPhone: *Einstellungen → Allgemein → VPN & Geräteverwaltung* → Entwickler vertrauen

> Mit einer kostenlosen Apple-ID läuft die App 7 Tage und muss dann neu signiert werden.

## KI-Chat einrichten

1. Auf [aistudio.google.com](https://aistudio.google.com) kostenlos einen **API-Schlüssel** erstellen („Get API key“)
2. In der App: *Mehr → KI-Schlüssel & Modelle* → Schlüssel einfügen → **Speichern**

Der Schlüssel wird **nur im Schlüsselbund des iPhones** gespeichert – nie im Code und nie auf GitHub.
Hauptmodell und Ausweichmodell lassen sich dort ebenfalls ändern.

## Eigene Bilder (Islam-Bereich)

In `App/Assets.xcassets` Bilder mit den Namen **`islam_bild_1`** bis **`islam_bild_6`** anlegen.
Sie ersetzen automatisch die gezeichneten Motive (1 = Startseite, 2 = Koran).

## So wird gebaut

Jede neue Datei **`GOD - Holy Books vX.Y.zip`** im Hauptordner startet automatisch den Bau bei GitHub Actions:
Das Projekt wird mit XcodeGen erzeugt, ohne Signatur gebaut und als **Release vX.Y** mit IPA-Datei veröffentlicht.

| Teil | Technik |
|---|---|
| App | Swift, SwiftUI (iOS 17) |
| Widgets | WidgetKit |
| Projekt | XcodeGen (`project.yml`) |
| Bau | GitHub Actions, macOS, Xcode 16 |
| KI | Google AI Studio (Gemini API, REST) |
| Koran | api.alquran.cloud |

## Quellen & Rechte

- Bibel: Luther 1912 und King James Version (gemeinfrei); Luther 2017 nur online über bibleserver.com
- Koran: Text und Übersetzungen über alquran.cloud (Uthmani, Saheeh International, Abu Rida)
- Gebetszeiten: astronomische Berechnung auf dem Gerät; kann um wenige Minuten vom Moscheekalender abweichen

---

<div align="center"><sub>Private App – nicht im App Store.</sub></div>
