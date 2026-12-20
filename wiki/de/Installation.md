[🇬🇧 English](../en/Installation.md) · 🇩🇪 Deutsch

# Installation

## 1. Was du brauchst

- Einen FrSky-Sender mit Ethos 26.2 und Farbdisplay (Liste am Schluss).

- Ein Elektromodell mit Telemetrie, die Sensoren schon gesucht (in Ethos 26.2: Modell › Telemetrie › Menü ⋮ › Neue Sensoren suchen; ohne diesen Schritt findet auch Electric keine Sensoren). Nötig ist mindestens die Akkuspannung; Strom, Verbrauch, Drehzahl, Temperatur, Höhe, Speed und Zellensensor sind freiwillig.

- Einen Computer mit der FrSky Suite und ein USB-Kabel.

- Die Datei `Electric-0.15.0.zip`. Sie liegt neben dieser Anleitung in `Electric-0.15.0-share.zip`. Entpacke nur die äussere ZIP, die innere nicht.

## 2. Installieren

1. Sender einschalten und mit dem USB-Kabel am Computer anschliessen.
2. Am Sender erscheint eine Auswahl. Wähle **Ethos Suite**.
3. Öffne am Computer die **FrSky Suite**. Der Sender wird oben angezeigt.
4. Klicke auf **Lua-Bibliothek**, dann auf **Von lokaler ZIP installieren**.
5. Wähle die Datei `Electric-0.15.0.zip`. Die Suite kopiert alles an den richtigen Ort.
6. Ziehe das Kabel ab und starte den Sender neu.

**Aus dem Quellcode:** Den Ordner `src/electric` des Repositorys nach `scripts/electric` auf die SD-Karte kopieren, Sender neu starten, Widget **Electric** wählen.

Ohne Suite: Sender als «USB-Speicher» anschliessen und den Ordner `electric` aus der ZIP in den Ordner `scripts` kopieren. Lädt dein Sender die Skripte von der SD-Karte (System › Allgemein › Speicherort), gehört er nach `scripts` auf der SD-Karte. Einen vorhandenen Ordner überschreiben, nicht löschen.

## 3. Welche Sender

| Display | Sender |
|---|---|
| 800 × 480, Berührung | X20, X20S, X20HD, X20 Pro, X20R, X20RS, X18R, X18RS |
| 640 × 360, ohne Berührung | Twin X14, X14S |
| 480 × 320, Berührung | X18, X18S, X18SE, Twin X Lite, Twin X Lite S |
| 480 × 272, ohne Berührung | X10, X10S, X10 Express, X12S mit Ethos |

![480x320](../../docs/bilder-simulator/Electric%20-%20Sim%20480x320%2006%20Alarm.png)
*480 × 320 (X18): gekürzte Titel*

![Englisch](../../docs/bilder-simulator/Electric%20-%20Sim%20800x480%2012%20Englisch.png)
*Englisch: Sprache im Menü oder wie der Sender*

Electric Version 0.15.0 · 20.12.2026

## Umstieg von der deutschen Version (Elektro)

Electric hiess bis Version 0.5.0 **Elektro**. Ab 0.6.0 hat alles englische Namen: Widget **Electric**, Ordner `scripts/electric`, Studio-Datei `<Modell>.electric.lua`. Das ist ein Bruch:
- `Electric-0.15.0.zip` installieren, dann das Widget **in jedem Modell neu wählen** (Modell › Bildschirme › Feld antippen › Widget **Electric**). Sensoren und Schalter von Elektro stehen im Widget-Speicher und bleiben nur, wenn das Modell auf den neuen Widget-Schlüssel umgestellt wird; Einstellungen, Zähler und Flugliste aus `scripts/elektro/daten/` übernimmt Electric beim ersten Start selbst (den alten Ordner löscht Electric nie).
- Studio-Dateien: aus Lua-Studio neu übertragen (sie heissen dann `….electric.lua`). Bis dahin liest Electric noch eine alte `….elektro.lua` und schreibt ins Log «old studio file found, please re-transfer».
- Den alten Ordner `scripts/elektro` kannst du nach dem Umstieg löschen.

---
[← Start](../Home.md) | Zurück | [Weiter →](Einrichten.md)
