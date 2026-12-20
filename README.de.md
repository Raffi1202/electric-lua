# Electric – Anzeige für Elektroflieger (FrSky Ethos)

[English](README.md) · **Deutsch** · Doku: [Wiki (Deutsch)](wiki/de/Installation.md) · [Wiki (English)](wiki/en/Installation.md)

Dieses Projekt ist Open Source und kostenlos. Wenn es dir gefällt, kannst du es mit einer Spende unterstützen:

<a href="https://paypal.me/RaphaelHunziker"><img src=".github/paypal-spenden.png" alt="Spenden mit PayPal" width="200"></a>

> **Am PC einrichten mit [Lua-Studio](https://github.com/Raffi1202/lua-studio)**: Bildschirm einteilen, Werte und Alarme wählen, auf die Funke übertragen.

Ethos-Widget für Elektroflieger auf FrSky-Sendern mit Farbdisplay. Es zeigt auf einem Bildschirm Akku, Zellen,
Strom, Drehzahl, Reglertemperatur, Verbrauch, Leistung, Höhe, Speed und Empfang. Dazu kommen Warnungen und Alarme
mit Sprachansagen sowie eine Flugliste. Anzeige, Menü und Ansagen gibt es auf Deutsch und Englisch.

![Electric auf 800 × 480, dunkel (Ethos-Simulator)](docs/bilder-simulator/Electric%20-%20Sim%20800x480%2004%20Normal.png)

![Electric auf 800 × 480, hell](docs/bilder-simulator/Electric%20-%20Sim%20800x480%2050%20Hell.png)

![Electric auf 800 × 480, Alarm](docs/bilder-simulator/Electric%20-%20Sim%20800x480%2006%20Alarm.png)

- **Vier Tachos:** Akku %, Strom, Drehzahl und Reglertemperatur.
- **Sechs Felder:** Zelle, Verbraucht, Leistung, Höhe, Speed und Empfang, dazu ein grosses Feld **Gas %** (aus dem
  Gaskanal, mit dem Strom dazu). Was wo steht, wählst du im Menü.
- **Vollbild oder kompakt:** Im Layout mit Ethos-Kopf- und Fussleiste zeigt Electric von selbst eine Kompaktansicht
  mit vier Tachos und acht Feldern.
- **Zellen:** mit Zellensensor die tiefste Zelle und die Differenz, ohne Zellensensor Gesamtspannung ÷ Zellenzahl.
- **Akku %:** vom Regler oder aus Ruhespannung und verbrauchten mAh gerechnet.
- **Grenzwerte:** zwei je Wert (Warnung orange, Alarm rot mit Ton und Ansage).
- **Schalter:** Ansage auf SG↓, «Motor aus» auf SF↑.
- **Drei Seiten:** 1 Anzeige, 2 Elektrik (Akkus mit Balken je Zelle, BEC, Empfang je Band), 3 Flüge. Blättern mit Wischen, Drehrad oder Antippen des Seitenzählers.
- **Flugliste:** die letzten 20 Flüge, einzeln löschbar.
- **Sensoren** werden beim ersten Start automatisch zugewiesen. Was du von Hand wählst, bleibt.
- **Lua-Studio (neu in 0.3.0):** Eine Einstellungsdatei je Modell aus dem PC-Programm Lua-Studio gestaltet die
  Anzeige frei (Kästchen mit Zahl, Ring, Balken, Verlauf oder Status, eigene Farben) und setzt Einstellungen und
  Grenzwerte. Ohne diese Datei läuft alles wie bisher.
- **Schmuck (neu in 0.4.0, Lua-Studio-Format 2):** frei platzierte Texte, Linien und Rahmen. Symbole sind ab 0.8.0
  entfernt (ältere Dateien mit Symbolen laufen weiter, die Symbole werden still überlesen). Format-1-Dateien laufen unverändert.
- **Neu in 0.15.0:** einheitliche Linie aller Luas (gleiches Raster, Kacheln und Tachos), neue Seite 2 «Elektrik», Flüge auf Seite 3, Seitenzähler «1/3» antippbar; Menügruppe «Warnungen», «Felder und Skalen», «Sensoren automatisch suchen» › «Suchen (nur leere)».
- **Neu in 0.14.0:** Kopfleiste wählbar (bis 3 Pillen und 3 Felder, z. B. VFR, Empfangsbalken, Flugzeit, Uhrzeit, Senderakku) im Widget-Menü › Anzeige; Seitenzähler immer rechts.
- **Neu in 0.13.0:** gleiche Kopfzeile wie alle Luas (Zustands-Pillen, Empfang, Seitenzähler), Grund von Alarm und Warnung in einer eigenen Zeile darunter; Laden und Speichern in kleinen Schritten und sicher.
- **Neu in 0.12.0:** Erscheinungsbild wie Ethos 26.2 (Farben der Seite und Kacheln, Akzentfarbe statt Blau), Alarmgrund im Klartext im roten Kopf, «MIN» statt «TIEF», neue Menüfolge (Flug direkt nach Akku).
- **Neu in 0.11.0:** hell oder dunkel wie der Sender (System › Design), oder fest im Menü (Anzeige › Design).
- **Neu in 0.10.2:** «Gas umkehren» für Gas Reverse (Vollgas = Knüppel hinten): Anzeige und Flugerkennung richten sich danach.
- **Neu in 0.10.0:** Flugphase im Kopf, beide Empfangsbänder (RSSI/VFR 2.4 und 900, RX VFR), Zellen 2 und Empfänger-Akku 2.
- **Neu in 0.9.0:** ein Layout für alle Modelle: `Standard.electric.lua` gilt für jedes Modell ohne eigene Datei.
- **Neu in 0.7.0:** Die Studio-Datei wird auch auf der SD-Karte und im internen Speicher gefunden, lässt sich im Widget-Menü wählen («Studio-Layout») und wird auf andere Fenstergrössen umgerechnet; unten steht, warum sie nicht gilt.
- **Neu in 0.6.0 (Bruch):** umbenannt von «Elektro» in **Electric** (Widget, Ordner `scripts/electric`, Studio-Datei `….electric.lua`). Das Widget in jedem Modell neu wählen, siehe [Umstieg](wiki/de/Installation.md#umstieg-von-der-deutschen-version-elektro).
- **Neu in 0.5.0:** «Alarm auch bei Motor aus» je Wert (Menü und Lua-Studio, ab Werk ein), Speicher wird beim
  Modellwechsel freigegeben (es bleiben rund 5 KB statt über 100 KB), Studio-Datei lädt schneller und zeigt
  «Studio-Datei wird geladen ...» statt kurz der Standardanzeige.

**Status:** Stabile Version. Lizenz: GPL-3.0, siehe unten.

## Schnellstart in 5 Schritten

1. `Electric-0.15.0.zip` aus dem neusten **Release** herunterladen (rechts auf der Repo-Seite unter «Releases»).
2. Sender per USB anschliessen, am Sender **Ethos Suite** wählen, am Computer die **FrSky Suite** öffnen.
3. Suite › **Lua-Bibliothek** › **Von lokaler ZIP installieren** › die ZIP wählen. Danach den Sender neu starten.
4. Modell › Bildschirme › **+** › Layout **Vollbild** (oder mit Leisten) › ins Feld tippen › Widget **Electric**.
5. Modell einschalten: Electric sucht die Sensoren selbst. Danach im Widget-Menü unter **Akku** Akkuart, Zellenzahl und Kapazität einstellen.

Ohne Suite geht es auch per USB-Speicher bzw. SD-Karte (Anleitung Kapitel 2). Beim Aktualisieren bleiben
Einstellungen, Flüge und Zähler erhalten. Wird ein Modell in Ethos kopiert, kommen die Sensoren mit, Zahlen, Kanäle und Schalter nicht (die Modelldatei gehört zum Original).

**Installation aus dem Quellcode:** Den Ordner `src/electric` dieses Repositorys auf die SD-Karte nach `scripts/electric` kopieren, den Sender neu starten und das Widget **Electric** wählen (Schritt 4 oben).

**Empfangsregel:** Die Suche nimmt zuerst VFR (0xF010), dann RX VFR (0xF011), sonst RSSI. Die Anzeige ist VFR in %, ohne VFR RSSI in dB («VFR 97 %», «RSSI 80 dB» in der Kompaktleiste und in der Kopfleiste; das Feld Empfang zeigt «97 %» und darunter «VFR»). Beim Einrichten und bei «Suchen (nur leere)» nimmt Electric VFR statt eines von der Suche gesetzten RSSI; im Betrieb wechselt die Quelle nie. Die Hintergrundsuche füllt nur leere Felder und ersetzt nie eine belegte Quelle. Von Hand im Menü gewählte Quellen bleiben, wie du sie gewählt hast. Die Sensorzeilen nehmen nur Telemetriesensoren; wählst du etwas anderes (z. B. «Special › 0»), wird die Zeile leer. Ein in Ethos gelöschter Sensor gilt sofort als «kein Wert» (keine Ansage, kein Alarm).

## Anleitung

| Was | Datei |
|---|---|
| Anleitung zum Ausdrucken | [`docs/Electric - Anleitung.pdf`](docs/Electric%20-%20Anleitung.pdf) (HTML-Fassung in `docs/anleitung/`) |
| Manual (English) | [`docs/Electric - Manual.pdf`](docs/Electric%20-%20Manual.pdf) |
| Fehler melden, Wünsche | GitHub › Issues › New issue (Vorlagen «Fehler / Bug» und «Wunsch / Idee») |
| Versionen | [`CHANGELOG.md`](CHANGELOG.md) |
| Texte der Sprachansagen | [`docs/Sprachansagen.md`](docs/Sprachansagen.md) |

## Sender

| Display | Sender |
|---|---|
| 800 × 480, Berührung | X20, X20S, X20HD, X20 Pro, X20R, X20RS, X18R, X18RS |
| 640 × 360, ohne Berührung | Twin X14, X14S |
| 480 × 320, Berührung | X18, X18S, X18SE, Twin X Lite, Twin X Lite S |
| 480 × 272, ohne Berührung | X10, X10S, X10 Express, X12S (mit Ethos) |

**Bekannte Grenzen:**
- Kompaktansicht (neu in 0.2.0): Fenstergrössen 784 × 316 (X20, X18RS), 630 × 258 (X14), 472 × 210 (X18, Twin X Lite).
- Nach «Alle Sensoren löschen» und neuer Suche in Ethos zeigen die Felder 0, auch nach «Suchen (nur leere)» im Widget. Umweg:
  Modell neu laden (anderes Modell wählen und zurück), dann im Widget-Menü «Suchen (nur leere)».
- Der Lua-Speicher liegt bei rund 133 KB. Mit vielen anderen Lua-Widgets auf dem Sender kann er knapp werden.

## Wo liegt was

| Inhalt | Ort |
|---|---|
| Skript, 1:1 so wie es auf den Sender kommt | `src/electric/` |
| Anleitung (PDF, Quelle als HTML) | `docs/`, `docs/anleitung/` |
| Bilder aus dem Ethos-Simulator | `docs/bilder-simulator/` |
| Abläufe für den Simulator, Mac-Tests (Beschreibung: [test/LIESMICH.md](test/LIESMICH.md)) | `test/` |
| Release-ZIP (nicht im Repo, als Download im GitHub-Release) | `dist/` |

## Tests

Die Tests laufen auf dem Computer (Lua 5.4, teils Node.js und der Ethos-Simulator). Jeder Test mit Zweck, genauem Aufruf und Voraussetzungen steht in [test/LIESMICH.md](test/LIESMICH.md).

## Weitere Projekte

| Projekt | Wozu |
|---|---|
| [Heli](https://github.com/Raffi1202/heli-lua) | Ethos-Widget für Helis mit Telemetrie (jedes Flybarless-System) |
| [Jet](https://github.com/Raffi1202/jet-lua) | Ethos-Widget für Turbinen (mehrere ECU-Hersteller) |
| [Glider](https://github.com/Raffi1202/glider-lua) | Ethos-Widget für Segler (Vario, Thermik) |
| [Gas Engine ECU / Carb](https://github.com/Raffi1202/gas-engine-lua) | Ethos-Widgets für Verbrennungsmotoren |
| [Lua-Studio](https://github.com/Raffi1202/lua-studio) | PC-Programm zum Einrichten der Widgets (Mac/Windows) |

## Lizenz

GPL-3.0, siehe [LICENSE](LICENSE). Der Baustein `src/electric/studio_symbole.lua` (ab 0.8.0 nur noch Schmuck) stammt aus Lua-Studio (gleicher Autor, gleiche Lizenz).
