# Tests von Electric

Alle `*-test.lua` laufen auf dem Computer ohne Sender und ohne Simulator, mit nachgebildeter Ethos-Umgebung. Sie kopieren
`src/electric` in einen temporären Ordner und schreiben nichts ins Repo. Jeder Test endet mit `ERGEBNIS: kein Fehler`
(Exit-Code 0) oder mit der Zahl der Fehler (Exit-Code 1).

## Voraussetzungen

- **Lua 5.4 oder 5.5** (`lua -v`). Mit Lua 5.4 sind die Befehlszahlen gemessen; Lua 5.5 zählt leicht anders. Alle Tests laufen auch mit 5.5.1 fehlerfrei.
- Aufruf immer aus dem **Hauptordner des Repos** (dem Ordner mit `src/` und `test/`), ausser bei `last-test.lua`.
- Nur `versions-update-test.lua` braucht zusätzlich einen **vollen Git-Clone mit Tags** (`git clone`, danach
  `git fetch --tags`) sowie die Programme `git` und `tar`.
- Nur die Simulator-Abläufe (`test/*.json`) brauchen Node.js und den Ethos-Simulator (siehe unten).

## Die Tests

| Test | Zweck | Aufruf (Arbeitsordner = Repo-Hauptordner) | Braucht |
|---|---|---|---|
| `empfang-test.lua` | Empfangsregel: mit VFR «VFR 97 %», ohne VFR «RSSI 80 dB» in Kompaktleiste und Kopfleiste, in der Kachel «97 %» bzw. «80 dB» mit der Art («VFR», «RSSI») in der Zusatzzeile; VFR vor RX VFR; Alarm und Ansage mit der Grenze der roten Farbe; Hintergrundsuche ersetzt nie eine belegte Quelle, «Suchen» nimmt VFR statt RSSI der Suche, Wahl von Hand gilt; gelöschter Sensor («---») leert das Feld, Signalverlust nie; Merker in der Datei (Format 5) | `lua test/empfang-test.lua` | Lua |
| `korrektur-test.lua` | Korrekturen aus dem Live-Test (10.12.2026): gelöschter Sensor («---», Wert 0) gilt sofort als kein Wert (keine Ansage, kein Ton, kein Alarm), Höchst-/Tiefstwerte eines geleerten Felds weg, keine Ansage im Nachlauf nach Alarm-Ende, englische Meldung, VFR nur 0–100 % und in %, gleiche Ansage nur einmal je Takt, Hinweis nur einmal in der Kompaktleiste, Sensorzeilen nur mit Telemetrie, SPEED mit Einheit auf 480 × 320, Menütexte übersetzt | `lua test/korrektur-test.lua` | Lua |
| `update-test.lua` | Update der Quellen im Widget-Speicher: jedes ältere Speicherformat (1 bis 4) wird gelesen; bis die Datei im neuen Aufbau geschrieben ist (auch wenn sie nicht schreibbar ist), bleibt der Widget-Speicher im bisherigen Format mit allem, danach Format 5 (Widget-Speicher nur Sensoren, 21 Werte; Gaskanal, Schalter mit SF oben = member 15, Wahl und Merker als Zeilen in der Datei), Fehlgriffe («---», leerer Kanalname, unbekannter Name) machen das Feld leer, ein älterer Widget-Speicher gilt vor den q_-Zeilen der Datei, Einstellungen aus älteren Dateien bleiben | `lua test/update-test.lua` (optional: Ordner der Fassung als Argument, Standard `src/electric`) | Lua |
| `versions-update-test.lua` | Update von der Vorversion, ohne Argument zwei feste Fälle: letzter Tag (v0.14.1, Format 3, 27 Werte) und Branch `main` (Format 4, 28 Werte): die Vorversion schreibt alle Einstellungen, Sensoren und 20 Flüge, die aktuelle Fassung liest sie; Absicherung vor dem Dateischreiben; Rundlauf mit Quellen; Rückweg (Vorversion liest Format 5: kein Absturz, Zahlen bleiben) und wieder Update (älterer Widget-Speicher gilt vor der Datei) | `lua test/versions-update-test.lua` (letzter Tag und `main`), `lua test/versions-update-test.lua v0.14.0` (bestimmter Tag oder Branch) oder mit zwei Ordnern `lua test/versions-update-test.lua <alt/src/electric> <neu/src/electric>` | Lua, voller Git-Clone mit Tags, git, tar |
| `update-felder-test.lua` | Update der Einstellungsdatei von 0.1.x auf 0.2.0 (grosses Feld, Fliegerbild) | `lua test/update-felder-test.lua` | Lua |
| `format050-test.lua` | Liest das gespeicherte Format der frühen Version 0.5.0 (Umbenennung Elektro nach Electric) | `lua test/format050-test.lua` | Lua |
| `last-test.lua` | Lasttest: volle Flugliste und alle Einstellungen; jeder Aufruf bleibt unter 10'000 Befehlen (Befehlsgrenze von Ethos); Exit-Code 1 bei Überschreitung | `cd src/electric && lua ../../test/last-test.lua` (Arbeitsordner ist hier `src/electric`) | Lua |
| `voll-test.lua` | Befehle je wakeup und paint bei voller Belegung (40 Sensoren, zwei Bänder, zwei Zellensensoren); hell und dunkel | `lua test/voll-test.lua`, hell: `DESIGN=hell lua test/voll-test.lua` | Lua |
| `layout-test.lua` | Studio-Ansicht auf andere Fenstergrössen umrechnen (784x316, 640x360, 472x210 usw.); F6: Update vom Speicher Format 4 und sofortiges Speichern ohne wakeup schreibt Gaskanal, Schalter, Wahl und Merker in die Datei; F7: Datei nicht schreibbar, Widget-Speicher bleibt im bisherigen Format; F8: älterer Widget-Speicher gilt vor der Datei; F9: Datei im wakeup geschrieben, danach model.dirty genau einmal und FORMAT 5 | `lua test/layout-test.lua` | Lua |
| `studio-test.lua` | Studio-Dateien (Lua-Studio Format v1) laden und prüfen, Angriffsdateien in `test/studio-messen/dateien`, volle Belegung (je Aufruf unter 5000 Befehlen), `.funke.lua`, Modellwechsel ohne Speicherwachstum | `lua test/studio-test.lua` | Lua |
| `format2-test.lua` | Pflichttests Lua-Studio-Format 2 (Symbole, Schmuck, kaputte Bilder, 100 Symbole, Namen) mit dem echten Kern | `lua test/format2-test.lua` (nimmt `test/format2-testdateien`; optional anderer Ordner als Argument) | Lua |
| `motoraus-test.lua` | «Alarm auch bei Motor aus» je Grenzwert (Menü, Studio-Datei, `.funke.lua`) | `lua test/motoraus-test.lua` | Lua |
| `neustart-test.lua` | Verhalten nach einem Neustart des Senders (Nullpunkt, Flüge, Studio-Grenzen) | `lua test/neustart-test.lua` | Lua |
| `speicher-test.lua` | Speicher beim Modellwechsel freigeben (zwei Instanzen teilen den Kern) | `lua test/speicher-test.lua` | Lua |
| `suche-test.lua` | Sensorzuordnung: Rangfolge, mehrere Instanzen, Rückfallstufe über Namen, Befehle je Aufruf | `lua test/suche-test.lua` (optional Ordner, Standard `src/electric`) | Lua |
| `nil-test.lua` | Alle Rückrufe mit `w = nil`: kein Fehler | `lua test/nil-test.lua` (optional Ordner, Standard `src/electric`) | Lua |

Alle Tests laufen in einem Zug mit:

```
for t in empfang korrektur update versions-update update-felder format050 voll layout studio format2 motoraus neustart speicher suche nil; do
  lua test/$t-test.lua > /dev/null && echo "ok   $t" || echo "FEHLER $t"
done
(cd src/electric && lua ../../test/last-test.lua > /dev/null && echo "ok   last" || echo "FEHLER last")
```

## Testdaten

- `test/format2-testdateien/`: Testdateien zu Lua-Studio Format 2 (`p*.lua`, `symbole/`), werden nur gelesen.
- `test/studio/`, `test/studio-messen/`: Studio-Dateien für `studio-test.lua` und `voll-test.lua`.
- `test/simulator/`: Baukasten für den Ethos-Simulator ohne Fenster (Treiber `sim.cjs`, Telemetrie-Makro, Grundstand);
  Beschreibung in `test/simulator/LIESMICH.md`.

## Simulator-Abläufe (`test/*.json`)

Die Abläufe `1-einbauen.json` bis `51-hell-englisch.json` erzeugen die Bilder in `docs/bilder-simulator/`. Sie brauchen
Node.js, den Ethos-Simulator (Einrichtung: `test/simulator/LIESMICH.md`) und eine Funke, auf der das Widget schon im
Bildschirm steht. Die Schritte `zustand`, `warte` und `schalter` sowie der Testhaken `TEST` in `kern.lua` kennt der
mitgelieferte `sim.cjs` nicht; die Abläufe sind darum **Beschreibung der Bildabläufe, nicht ohne Zusatz lauffähig**.
Wer sie braucht, ergänzt `sim.cjs` um diese Schritte. Vorsicht: Die Abläufe schreiben ihre Bilder in
`docs/bilder-simulator/` und überschreiben dort die Doku-Bilder.

Wer nur sehen will, wie das Widget im Simulator aussieht, nimmt den Baukasten in `test/simulator/` (Beispiel mit
Telemetrie in dessen `LIESMICH.md`).

## Short summary (English)

All `test/*-test.lua` files run on a computer with Lua 5.4 or 5.5 and a simulated Ethos environment, without a radio. Run them
from the repository root, e.g. `lua test/empfang-test.lua` (exception: `cd src/electric && lua ../../test/last-test.lua`).
`versions-update-test.lua` needs a full git clone with tags (`git fetch --tags`) because it compares the working tree
with the last released tag. `format2-test.lua` uses the test files in `test/format2-testdateien`. The simulator flows
`test/*.json` need Node.js, the Ethos simulator and extra driver steps (`zustand`, `warte`, `schalter`) that the kit in
`test/simulator` does not implement; they document how the pictures in `docs/bilder-simulator` were made.
