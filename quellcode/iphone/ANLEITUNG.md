# Tagesvers – App aufs iPhone bringen (nur mit Windows, kostenlos)

Du brauchst keinen Mac. Gebaut wird die App kostenlos auf einem Mac in der Cloud (GitHub).
Du installierst sie dann mit **Sideloadly** auf dein iPhone.

## Was du brauchst

- Windows-PC + USB-Kabel fürs iPhone
- iPhone mit **iOS 17 oder neuer**
- Deine Apple-ID (die normale, kostenlos)
- Ein kostenloses Konto bei **github.com**

---

## Teil 1: App bauen lassen (einmalig ca. 15 Minuten)

1. Auf **github.com** ein kostenloses Konto anlegen und einloggen.
2. Oben rechts **+ → New repository**.
   - Name: `tagesvers`
   - **Private** anklicken
   - **Create repository**
3. Auf der neuen Seite auf **„uploading an existing file“** klicken.
4. Den entpackten Ordner `tagesvers` öffnen, **alle Dateien und Ordner darin markieren**
   (auch den Ordner `.github`) und ins Browserfenster ziehen.
   Unten auf **Commit changes** klicken.
5. Prüfen: Siehst du in der Dateiliste den Ordner **`.github`**?
   - **Ja** → weiter mit Schritt 6.
   - **Nein** → **Add file → Create new file**, als Namen
     `.github/workflows/build.yml` eintippen, den Inhalt der Datei
     `.github/workflows/build.yml` aus dem Ordner hineinkopieren, **Commit changes**.
6. Oben auf **Actions** klicken. Falls gefragt: **„I understand my workflows, go ahead and enable them“**.
7. Links **„iPhone-App bauen“** wählen → rechts **Run workflow → Run workflow**.
8. Ca. 10 Minuten warten, bis ein **grüner Haken** erscheint.
   Den Lauf anklicken → ganz unten bei **Artifacts** auf **Tagesvers-ipa** klicken.
9. Die heruntergeladene ZIP entpacken → darin liegt **`Tagesvers.ipa`**.

> Roter Haken statt grün? Den Lauf öffnen, auf den roten Schritt klicken
> und mir einen Screenshot der Fehlermeldung schicken.

---

## Teil 2: Aufs iPhone installieren

1. **iTunes** und **iCloud für Windows** installieren – die Versionen
   **direkt von apple.com**, nicht aus dem Microsoft Store (sonst erkennt Sideloadly das iPhone nicht).
2. **Sideloadly** von **sideloadly.io** herunterladen und installieren.
3. iPhone per USB anschließen, entsperren, **„Diesem Computer vertrauen“** antippen.
4. Sideloadly öffnen:
   - Oben sollte dein iPhone stehen.
   - **Apple-ID** eintragen.
   - Die Datei **`Tagesvers.ipa`** in das Fenster ziehen.
   - **Start** drücken und beim Fragen dein Apple-ID-Passwort eingeben
     (geht direkt an Apple, nicht an Sideloadly).
5. Auf dem iPhone:
   - **Einstellungen → Datenschutz & Sicherheit → Entwicklermodus** einschalten
     → iPhone startet neu → „Einschalten“ bestätigen.
   - **Einstellungen → Allgemein → VPN & Geräteverwaltung** → deine Apple-ID antippen → **Vertrauen**.
6. Fertig – die App **Tagesvers** ist auf dem Home-Bildschirm.

## Wichtig: alle 7 Tage erneuern

Mit einer kostenlosen Apple-ID läuft die Signatur nach **7 Tagen** ab. Dann startet die App nicht mehr.
Einfach das iPhone wieder anschließen und in Sideloadly erneut **Start** drücken (gleiche IPA-Datei).
Deine Daten in der App bleiben dabei erhalten.

Tipp: In Sideloadly kann man „Automatisch erneuern“ (Auto-Refresh über WLAN) einschalten,
dann macht der PC das selbst, solange er an ist.

---

## Widgets einrichten

- **Sperrbildschirm:** Sperrbildschirm lange drücken → **Anpassen** → **Sperrbildschirm** →
  Feld über oder unter der Uhr antippen → **Tagesvers** wählen.
- **Home-Bildschirm:** lange auf eine freie Stelle drücken → **+** → **Tagesvers**.
- **Stil, Sprache und „Neuer Vers“** (alle 15 Min., 30 Min., stündlich, täglich):
  Widget lange drücken → **Widget bearbeiten**.

## Was in der App steckt

- **Heute:** Vers des Tages, Kirchenjahr heute, Aufgabe des Tages
- **Bibel:** ganze Bibel offline (Luther 1912 + King James), Suche, Schriftgröße, Vorlesen
- **Beten:** Vaterunser, Luthers Morgen- und Abendsegen, Segen, Glaubensbekenntnis u. a.,
  Suche, eigene Gebete, Vorlesen
- **Wachsen:** tägliche kleine Aufgaben, Tage in Folge, Wochenfortschritt
- **Kalender:** Kirchenjahr mit Festen, Gedenktagen, O‑Antiphonen und Kirchengeschichte
- **Wallpaper:** 6 gezeichnete Motive mit Tagesvers, Speichern in Fotos
- **Einstellungen:** Deutsch/English, hell/dunkel/System, tägliche Erinnerung
- **Widgets:** Sperrbildschirm (3 Größen), Home-Bildschirm (3 Größen), Kirchenjahr-Widget

Bibeltexte: Luther 1912 und King James Version – beide gemeinfrei.
