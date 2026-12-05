# Electric versions (formerly Elektro)

The version number is in `src/electric/main.lua` (`local VERSION`). It is the same in the manual, the Suite package and here.
The top section appears in the FrSky Suite as version note. From 0.5.0 on in English; older entries in German.

## 0.14.0 (30 Nov 2026, stable release)

- Selectable top bar (same module as all Lua scripts, `kopf.lua`): up to 3 pills on the left (state, flight mode,
  motor, switch 1, switch 2), up to 3 fields on the right (VFR, RSSI, LQ, receiver battery, radio battery, signal bars,
  flight time, clock, model name, flight number), page counter always on the far right. Pill texts keep their size;
  a text that does not fit is shortened at the end of the first word, otherwise cut with a dot. Widget menu › Display ›
  Header pill 1–3 / Header field 1–3. Default: State · Motor | VFR · Radio battery. Compact view unchanged.
- New settings are stored in the model data file; existing settings and sensors are kept on update (storage format
  unchanged).
- Tile contents of the values page and the values of Lua-Studio fields are prepared in the background; the widget
  menu takes the Studio list texts and sensor-search hints prepared in advance. Worst case (Mac, incl. the first
  picture after a text change): paint with top bar 8,736, Studio file p12 8,602, wakeup 7,779, widget menu 9,330,
  every call below 10,000.
- Tests: load test with top bar settings (`voll-test`, `format2-test` with `KOPF=zeichen|texte`), update test from
  0.13.0 (`test/versions-update-test.lua`).

## 0.13.0 (30 Nov 2026, pre-release)

- Same top bar as all Lua scripts (type 1, like Glider): status bar with pills (state OK / WARNING / ALARM / NO DATA,
  flight mode, ARMED / MOTOR OFF, own switches), on the right model name, flight time, signal, radio battery and page
  counter. Warnings and alarms appear in their own orange / red line under the top bar with the reason in plain text;
  hints too. Compact view: narrow bar like Glider (flight time, pills or message, signal). Gauges, bars and tiles stay.
- Saving and loading like Glider 0.9.2: the flight list is read in small steps over several cycles, the data file is
  written in steps and safely (`.neu`, then rename), a write error disappears after the next good save.
- Less work per call (instruction count, worst case, Mac measurement): every call below 10,000 (read 12,084 → 4,726,
  widget menu 12,614 → 8,955, paint with the fullest Lua-Studio file 11,259 → 9,385). Studio fields are prepared
  in the background; right after loading they show empty tiles for a moment.
- New load test `test/last-test.lua` (exit code 1 at 10,000 or more).
- The «Studio layout» list in the widget menu is collected in the background (one folder per cycle) instead of when
  the menu opens: menu with 40 Studio files 13,401 → 9,627 instructions. Right after a model change the list can be
  empty once; it is complete the next time the menu opens.

## 0.12.2 (30 Nov 2026, not released)

- Less drawing work per frame (instruction count, Mac measurement, worst case): normal view 10,198 → 9,096,
  sensor search 10,410 → 9,289, fullest Lua-Studio file (p12) 12,242 → 11,258. Tile inner area drawn with two
  rectangles instead of rounded corners (same look), text drawing and Studio decorations with fewer steps.
- Pictures, colours and settings unchanged.

## 0.12.1 (30 Nov 2026, pre-release)

- Same terms in German and English: gauge «RPM» (was «MOTOR»), button «TO 0» (was «RESET»), also in the menu and
  the question. Stored settings unchanged.
- Docs: English README and wiki status (0.12.1 tested in the simulator, radio test up to 0.4.0), test guide and wiki
  version list updated.
- Tests: nil-test runs without argument; format2-test says clearly that it needs the Lua-Studio test files.
- Suite package without the simulator-only file testzustand.lua. Release PDFs named without spaces.

## 0.12.0 (30 Nov 2026, pre-release)

- Common look of all Lua scripts, colours as Ethos 26.2 (dark: page 16,16,16, tiles 24,32,41; light: page
  238,238,246, tiles 213,214,213). No more blue: former info blue (gauge arcs, bars, hint bar) is the accent colour
  (dark 255,178,57, light 238,93,0). Coloured text in the light theme uses darker shades (green 22,101,52, orange
  154,52,18, red 153,27,27). Black text on green, orange and accent; text on red: dark black, light white.
- Alarm: the red header shows the reason in plain text (e.g. «BATTERY LOW», «ESC HOT») instead of the model name;
  compact view next to the flight time.
- Text: «LOW» is now «MIN», «MAX» stays; rpm unit «U/min» / «rpm»; a space between value and unit (two for large
  values); thousands from 10,000 with an apostrophe in German («12'400»), none in English. Running flight in the
  list is green.
- Widget menu: groups Sensors › Battery › Flight › Limits › Alarm also with motor off › Switches › Announcements ›
  Fields › Display; in Display: language, theme, then flight mode. Stored order unchanged (no update needed).
- Pictures in the manual and wiki are still the old ones (new pictures follow later).

## 0.11.3 (29 Nov 2026, pre-release)

- Light theme, better contrast (common rules for all Lua scripts): labels and small text (flight details, list header,
  «… done», hints) use a new role with R(84, 94, 108) instead of the pale grey; grey is only used for «no value».
  Text on coloured areas: white on red and blue, dark on orange, yellow and green (header on warning now dark text).
- Dark theme unchanged (same images). Drawing +2 instructions (header on alarm).

Deutsch: Im hellen Design besserer Kontrast: Beschriftungen und Nebentext (Flugdetails, Listenkopf, «… fertig»,
Hinweise) mit einer eigenen Rolle R(84, 94, 108) statt des blassen Grau; Grau nur noch für «kein Wert». Schrift auf
Farbflächen: auf Rot und Blau weiss, auf Orange, Gelb und Grün dunkel (Kopfzeile bei Warnung jetzt dunkle Schrift).
Dunkel unverändert.

## 0.11.2 (29 Nov 2026, pre-release)

- Light theme, Studio places with their own background (common rule for all Lua scripts): all text colours of such a
  place stay as set in the Studio file; if the background is dark, title, small text and default value colour of that
  place use the dark table. Colours are only adapted on places that sit on the theme's tile. Dark theme unchanged.
- Drawing with a Studio file +32 instructions (about 2 per place), without Studio file unchanged.

Deutsch: Im hellen Design behalten Plätze mit eigenem Hintergrund aus der Studio-Datei alle Schriftfarben; ist der
Hintergrund dunkel, zeichnen Titel, Nebentext und Grundfarbe des Werts mit der dunklen Tabelle. Umgerechnet wird nur
auf Plätzen auf der Kachel des Designs. Dunkel unverändert.

## 0.11.1 (29 Nov 2026, pre-release)

- Light theme: colours from the Studio file are adapted so that nothing is invisible (e.g. white from the Lua-Studio
  template «Original» on a white tile). Common rule for all Lua scripts: almost white or grey becomes the dark text
  colour, other light colours are darkened to the same hue; darker colours stay. Tile backgrounds from the Studio file
  are not changed. Dark theme unchanged.
- The colours are converted when the Studio file is loaded and when the theme changes (in wakeup, a few places per
  call), no longer in every drawing. wakeup +2 instructions, drawing unchanged.

Deutsch: Im hellen Design werden Farben aus der Studio-Datei angepasst, damit nichts unsichtbar ist (z. B. Weiss aus der
Lua-Studio-Vorlage «Original» auf weisser Kachel). Gemeinsame Regel aller Luas: fast Weiss oder Grau wird zur dunklen
Textfarbe, andere helle Farben werden im gleichen Farbton abgedunkelt, dunklere bleiben. Hintergründe der Plätze bleiben.
Dunkel unverändert. Umgerechnet wird beim Laden und beim Designwechsel, nicht mehr in jedem Bild.

## 0.11.0 (29 Nov 2026, pre-release)

- **Light or dark theme:** new setting **Theme** (menu › Display; Lua-Studio key `design`): «Like radio» (default),
  «Light», «Dark». «Like radio» follows the radio theme (System › General) within about 1 s, also while running.
- Two colour tables with the same keys, by role. Dark is unchanged. Light uses a light background, white tiles and dark
  text; green, orange, red, blue and grey keep their meaning. Text on coloured areas (header on warning/alarm, blue hint)
  stays white, text on filled buttons and pills stays black.
- Stored in the data file. Update from 0.10.2 keeps all settings, «Theme» is then «Like radio». Widget memory unchanged.
- Instruction count with full load +4 (drawing 10,177–10,389, search step 5,117), the same in light and dark.

Deutsch: Neue Einstellung **Design** (Menü › Anzeige; Lua-Studio-Schlüssel `design`): «Wie Funke» (ab Werk), «Hell»,
«Dunkel». «Wie Funke» folgt dem Design des Senders (System › Allgemein › Design) nach etwa 1 s, auch im Betrieb.
Dunkel bleibt wie bisher; Hell mit hellem Grund, weissen Kacheln und dunkler Schrift, die Farben behalten ihre
Bedeutung. Update von 0.10.2 behält alle Einstellungen, «Design» steht danach auf «Wie Funke».

## 0.10.2 (24 Nov 2026, pre-release)

- New setting **Reverse throttle** (menu › Flight, below «Throttle channel»; Lua-Studio key `gas_inv`), yes/no, off by
  default. For pilots who fly throttle reversed (full throttle = stick back): Electric then shows 100 % minus the
  throttle position. This applies everywhere the throttle is used: THROTTLE field and bar, flight detection «current or
  throttle» (idle no longer starts the flight time), and the Lua-Studio value «Throttle %».
- Stored in the data file. Update from 0.10.1 keeps all settings, «Reverse throttle» is then off. Widget memory
  unchanged (format 3).

Deutsch: Neue Einstellung **Gas umkehren** (Menü › Flug, unter «Gaskanal»; Lua-Studio-Schlüssel `gas_inv`), Ja/Nein,
ab Werk aus. Für Gas Reverse (Vollgas = Knüppel hinten): Electric zeigt dann 100 % minus Gasstellung. Das gilt überall:
Feld GAS mit Balken, Flugerkennung «Strom oder Gas» (Leerlauf startet keine Flugzeit mehr) und Lua-Studio-Wert «Gas %».
Steht in der Datendatei; ein Update von 0.10.1 behält alle Einstellungen, «Gas umkehren» ist danach aus.

## 0.10.1 (23 Nov 2026, pre-release)

- Receiver battery 2 below 0.5 V, cells 2 below 0.5 V in total and a missing second band (RSSI/VFR 900 = 0) count as
  «not present»: no permanent alarm any more.
- Battery 2 («own battery») has its own settings: battery type, battery % warning/alarm, cell warning/alarm. Stored in
  the data file; missing values (update from 0.9.0/0.10.0) take the value of battery 1. No storage format change.
- Two bands: not all receiver messages at once. The per-band warning replaces the RSSI warning, RSSI per band only
  without VFR, and while a receiver alarm is on, the per-band warnings are silent.
- «In series»: total voltage is the sum of the cells only if no voltage sensor is assigned (docs corrected).
- Instruction limit, honest note (Mac count, full load with alarms): drawing 10,173–10,385, search step 5,111, operation
  wakeup 4,963; with the Lua-Studio test files (format2-test) drawing up to 12,085 and wakeup 4,352 (0.9.0 in the same
  tests: 10,098–10,310 / 5,105 / 7,691; format2 12,083 / 4,515). Slightly above the own limits of 10,000 / 5,000; the
  transmitter test with full load is still pending.
- Internal names removed from comments.

Deutsch: Empfänger-Akku 2 unter 0,5 V, Zellen 2 unter 0,5 V und ein fehlendes zweites Band gelten als «nicht vorhanden»
(kein Daueralarm). Akku 2 hat eigene Einstellungen (Akkuart, Akku % und Zelle je Warnung/Alarm, ab Werk wie Akku 1).
Bei zwei Bändern kommen nicht mehr alle Empfangsmeldungen gleichzeitig. «In Serie»: Gesamtspannung = Summe der Zellen
nur ohne Spannungssensor. Befehlsgrenzen nach Mac-Zählung knapp über der eigenen Grenze (Werte oben), Sendertest offen.

## 0.10.0 (23 Nov 2026, pre-release)

- Flight mode in the header (issue #1): name of the active flight mode under the model name (compact: next to the
  flight time). Ethos gives a Lua no number of flight modes, so the line appears once the model has been in a mode
  other than the first; this is remembered per model. Menu «Show flight mode».
- Two receiver bands (issue #2): RSSI and VFR per band found via the sensor's band (2.4 GHz / 900 MHz / LoRa). New values
  RSSI 2.4, RSSI 900, VFR 2.4, VFR 900, RX VFR. Warning per band, alarm only on RX VFR (without RX VFR on the better
  band). New limits «VFR warning below», «RX VFR alarm below». Receiver box: better band large, both bands below.
- Cells 2 (issue #2): second cell sensor (other physical ID), «in series» or «own battery» (own cell count, limits,
  announcement). Receiver battery 2 (RxBatt 2, 0xF108 sub 1).
- New announcements: «2.4 gigahertz signal», «900 megahertz signal», «Battery 2», «Cell voltage battery 2»,
  «Receiver battery 2».
- Widget storage FORMAT 3 (6 new sources at the end); update from 0.9.0 without loss (tested).
- Instruction limit: writing the data file, search steps and the info file get their own read rounds. Wakeup with full
  load 4,992 (0.9.0: 7,691). Honest note: by Mac count, drawing with full load and alarms is 10,188–10,400 and a search
  step 5,044 instructions, slightly above the own limit (0.9.0: 10,098–10,310 / 5,105); with the Lua-Studio test files
  (format2-test) drawing reaches 12,085 (0.9.0: 12,083). The transmitter test with this load (test/voll-test.lua) is
  still pending.
- Issue templates with fields for radio, Ethos version and receiver.

## 0.9.0 (22 Nov 2026, pre-release)

- One layout for all models: `Standard.electric.lua` (same three locations). Order: choice in the menu, then the
  model's own file, then `Standard.electric.lua`, otherwise the built-in display. Changes made on the radio stay per
  model (`<model>.electric.funke.lua`). Info file: `studioWahl` = `"standard"`.
- Menu «Studio layout»: entry «Default (all models)»; «automatic» shows whether the model file or the default applies.
- No new storage field, update without loss.

## 0.8.1 (22 Nov 2026, pre-release)

- Leftovers of the symbols removed: unused hint «Studio: n symbols missing», comments.
- Decoration texts: the original text is kept (`t0`), so measuring again (e.g. for another window size) shortens from
  the original, not from an already shortened text. Same reference in all Luas.
- Docs: version notes in the manual and README corrected («new in 0.7.0»).

## 0.8.0 (22 Nov 2026, pre-release)

- Symbols removed completely (decision of the user: less memory, less drawing, fewer errors, same for all Luas).
  Studio files with `symbole`, box symbols or decoration symbols are read as before; the symbols are skipped silently
  (no error count, no hint). Lines, frames and texts of the decoration stay.
- Menu line «Show symbols» removed; an old `symbole=` entry in the data file is ignored.
- Box header: normal title, unit small next to the value (left out if the title contains it as a word).
- Lower load: p12_voll paint 13 839 → 12 083, Lua memory (Mac) 238 → 186 KB.

## 0.7.7 (22 Nov 2026, pre-release)

- Box header symbol size: the size closest to the title text height (0.8 × line height) is used, the larger one on a
  tie, at most the line height. With the normal title this is 16 px (before 12 px, which looked too small on the radio).

## 0.7.6 (22 Nov 2026, pre-release)

- Box header symbols: the size is chosen only from symbols that are loaded, and remembered only after all symbols are
  loaded. Before, a header could keep a small size (12/16 px) whose file was missing, and the symbol stayed away
  (seen with Jet; reference `studio_symbole.lua` fixed for all Luas).

## 0.7.5 (22 Nov 2026, pre-release)

- Symbols in the box header are as high as the title text: new symbol sizes 12 and 16 px, loaded by file name
  (`name_12.png`, `name_16.png`, sent by Lua-Studio 0.10.6). Older files without them keep 24 px (top left).
  The title has its normal size again.
- New menu line «Show symbols» / «Symbole anzeigen» (default on), stored in the model's data file.

## 0.7.4 (22 Nov 2026, pre-release)

- A layout whose boxes reach into the widget's own header is moved below it (all boxes, proportionally), so the
  header never covers a value.
- The unit is left out only if the title contains it as a word of its own (e.g. «Akku %», «Strom (A)»), not inside
  another word («Höhe max», «Akku Strom»).

## 0.7.3 (22 Nov 2026, pre-release)

- Box header (Lua-Studio format 2, transmitter test): no large bold unit next to the symbol any more. A unit marked
  «bold» is shown small next to the value, and not at all if the title already contains it (e.g. «Akku %»).
  The title text is as high as the symbol, so the symbol is never larger than the text beside it.
- Full screen 800 × 480: the reserved «Flights» button no longer covers a box; boxes reaching into it are shortened.
- Instruction limit: full stress files (16 boxes with symbols) ran on the X18RS without «Max instructions».

## 0.7.2 (22 Nov 2026, pre-release)

- Info file: the hint «view … adapted» is cleared when the widget switches back to a window size with an exact layout
  (before, it could stay from the scaled preview in the screen setup).

## 0.7.1 (22 Nov 2026, pre-release)

- Studio hints («view … adapted», «file broken», «no matching view») are shown in the widget's own header instead of
  a band at the bottom, so no value is covered.
- Instruction limit kept in every wakeup (< 5000), also right after loading a model: the sensor index, loading
  `studio.lua`/`felder.lua`, applying the Studio file and scaling a layout (boxes and decoration) are spread over
  several calls. Highest wakeup in the Mac tests 4687 (before 7832).

## 0.7.0 (22 Nov 2026, pre-release)

- Studio layout is always found: the Studio file is searched in `SCRIPTS:/studio/`, `SD:/scripts/studio/` and
  `RADIO:/scripts/studio/` (in this order). `.funke.lua` and the info file stay in `SCRIPTS:/studio/`.
- New menu entry «Studio layout»: choose any `*.electric.lua` (shown with its location) if the file name does not match
  the model name; «automatic (model name)» is the previous way. The choice wins and is stored at the end of the widget
  storage (FORMAT 2). Storage from 0.6.1 is read without loss, the choice is then «automatic».
- Other window size: without an exact layout, the layout with the most similar aspect ratio is scaled to the window
  (below the header), once per size in wakeup. Boxes that get too small become a number or are left out (counted).
  A hint «Studio: view 800x480 adapted» shows for 5 s.
- If the built-in display stays although a file was found or chosen, a line at the bottom gives the reason
  («Studio: file broken (…)», «Studio: no matching view», «Studio: chosen file missing (…)»).
- Info file: new fields at the end `studioQuelle`, `studioWahl`, `ansichtGenutzt`, `angepasst`, `hinweis`.
- Tests: `test/layout-test.lua` (cases F1–F5 on the Mac).

## 0.6.1 (21 Nov 2026, pre-release)

- Upgrade from Elektro: if there is no `daten/<model>.txt` in `scripts/electric`, Electric reads the old one from
  `scripts/elektro/daten/` (settings, counters, flight list), writes «settings taken over from scripts/elektro/…» to the
  log and saves it in the new folder. The old folder is never changed or deleted.
- The widget storage format is unchanged since 0.5.0 (FORMAT 1, 18 sources in the same order): a model whose widget key
  is converted from `elektro` to `elec` keeps its sensors and switches. Test: `test/format050-test.lua`.

## 0.6.0 (21 Nov 2026, pre-release)

- **Renamed from Elektro – breaking: old models must re-add the widget; Studio files must be renamed or re-transferred.**
  Visible name **Electric**, folder on the radio `scripts/electric`, widget key `elec` (Ethos allows at most 7
  characters), Studio files `<Kennung>.electric.lua` / `.electric.funke.lua` / `.electric.info.json`, `"lua": "electric"`
  in `beschreibung.json` and the info file, packages `Electric-0.6.0.zip` and `Electric-0.6.0-share.zip`, repository
  `electric-lua`. The settings of the old widget are not taken over (they belong to the widget key).
- Transition: if there is no `<Kennung>.electric.lua` but an old `<Kennung>.elektro.lua`, Electric reads it and writes
  «old studio file found, please re-transfer» to the log. Changes on the radio go to the new `.electric.funke.lua`.
- Suite description (INFO) in English. No other functional change compared with 0.5.0.
- Test: `test/motoraus-test.lua` case k (old studio file).

## 0.5.0 (21 Nov 2026, pre-release)

- **Memory freed on model change:** after changing to a model without Elektro, about 129 KB of Lua memory stayed in use so far, about 207 KB with a large Studio file and symbols (X18RS simulator). Now only the widgets themselves hold the core; when Ethos drops them on a model change, garbage collection frees everything. About 5 KB stay, also after several changes.
- **«Alarm also with motor off» per value** (Lua-Studio format 2, section 3.5, key `beiMotorAus`): new menu group with 10 on/off settings, all on by default. Off = this value stays completely silent (message, tone, announcement, vibration) while the motor switch is set to off; a running alarm stops at once, the colour of the value stays. Without a motor switch the setting never applies. Lua-Studio can set it per limit, also for sensors and channels; changes on the radio go into the `.funke.lua`. `beschreibung.json` and the info file report `"beiMotorAus": true`.
- **Fix (critical, since 0.3.0):** a limit entry of the Studio file without levels (only `ansage`, `vibration` or `beiMotorAus`) or with `warnung = false` and `alarm = false` without `aus = true` switched the monitored alarm off completely. Now the factory limit applies; an alarm is only fully silent with `aus = true`.
- **Studio file after a model change:** loading and symbols now take one step in every wakeup, not only every 0.2 s (a full file takes 15–27 steps, counted on the Mac). If the file has a layout for the window size, «Studio-Datei wird geladen ...» / «Loading Studio file ...» is shown while loading instead of the built-in layout. After loading Elektro writes «Elektro: Studio-Datei geladen in x s (n Schritte)» to the log, so the time can be measured on the radio. A runtime error while loading leads to the built-in display with a message instead of a hang.
- The widget storage FORMAT stays 1: the new on/off values are stored by name in the model file or `.funke.lua`.
- Tests: `test/motoraus-test.lua`, `test/speicher-test.lua`.

## 0.4.0 (21.11.2026)

- **Lua-Studio-Format 2:** Symbole als Bildmasken (`SCRIPTS:/studio/symbole/<name>_<px>.png`), fette Einheit oben
  links (`einheitZeigen`), Schmuck je Ansicht (`deko`: Symbol, Text, Linie, Rahmen). Über den Referenzbaustein
  `studio_symbole.lua` der Lua Suite (wörtlich übernommen): Kopfprüfung jeder PNG vor dem Laden, höchstens 4 Masken je
  wakeup und je Bild zum ersten Mal, Hinweis «Studio: n Symbole fehlen». Format-1-Dateien laufen wie bisher.
- Pflichtregeln Format 2: werte, grenzen und einstellungen höchstens 48 Einträge (Rest verworfen mit Hinweis),
  Prüfung in Stücken zu 8, Kanäle aus der Studio-Datei nur mit Wert. Info-Datei meldet `formate: [1, 2]`.
- Die Diagnosezeile «Motorschalter …» im Log (0.3.1) ist wieder weg; der Motorschalter ist am Sender bestätigt.
- Tests: `test/format2-test.lua` (alle Pflicht-Testdateien p00–p17 der Lua Suite: Zählungen, loadMask nur für gültige
  Dateien, keine Datei ausserhalb von symbole/, 640 px, Modellwechsel).
- Am Sender (X18RS, Ethos 26.2.0): volle Testdatei `p12_voll.lua` (16 Symbole 64 px, fette Einheit, Schmuck) im
  Vollbild und 10 Modellwechsel ohne Fehler. Am Mac gezählt braucht das ganze Bild bis rund 13 000 Befehle (eingebaute
  Seite rund 8 700), ein wakeup bis rund 9 100 (Sensorsuche; ohne Studio-Datei rund 7 600); am Sender kein «Max
  instructions». Die Pflichttests 12, 16 und 17 (unter 5 000) sind in diesem Punkt offen. Eine in Lua-Studio gestaltete
  Ansicht (7 Symbole, fette Einheit) wird per Serial übertragen, geladen und gezeigt.
- Korrektur aus der Prüfung: Ein fehlender Sensor oder Kanal in einem Studio-Platz zeigt wieder «---» (war im Umbau
  verloren gegangen); die Original-Tabellen der Datei bleiben nur bei Format 2 im Speicher.

## 0.3.2 (20.11.2026)

Korrekturen aus der Prüfung von Jet 0.2.0 (dessen Studio-Teil von Elektro stammt) und Sendertest 0.3.1:
- **Befehlsgrenze:** Grosse gültige Studio-Dateien brauchten bis 12 340 Befehle in einem Aufruf (z. B. 100
  Wert-Anpassungen); am Sender droht «Max instructions». Einstellungen, Werte, Grenzen, Zusammenführen und das
  Vorbereiten der weiteren Grenzen laufen jetzt in Stücken (höchstens rund 2 600 Befehle je Aufruf, `anwenden` rund 3 000).
  Im Betrieb prüft Elektro die Grenzen für Sensoren und Kanäle der Studio-Datei im Ring, je Aufruf 10 (vorher alle in
  jedem Aufruf: 60 Grenzen über 7 000 Befehle). Grenzen, die gerade warnen, alarmieren oder kurz davor sind, prüft es
  zusätzlich in jedem Aufruf (höchstens 6), mit derselben Entprellung wie die Grundwerte. Bis 10 Grenzen ändert sich
  nichts; bei 160 Grenzen kommt ein neuer Alarm nach höchstens etwa 4,2 s statt nach 1 s.
- **Fehlende Sensoren der Studio-Datei:** `system.getSource` liefert dafür ein Objekt der Kategorie «keine». Elektro
  prüft die Kategorie; der Platz zeigt «---» statt eines Scheinwerts, kein Fehlalarm.
- **Sensoren der Studio-Datei und Info-Datei:** Am Sender (X18RS, Ethos 26.2.0) liefert `system.getSources` mit einer
  Tabelle als Filter eine leere Liste, und `system.getSource` über die AppID ein Objekt ohne Wert (Messwidget
  20.11.2026). Elektro holt die Sensorliste jetzt mit der Kategorie als Zahl (wie die Sensorsuche) und sucht
  Studio-Sensoren darin über AppID, Teilwert und Physical ID. Vorher hätten Studio-Plätze mit Sensoren am Sender «---»
  gezeigt und die Info-Datei keine Sensoren enthalten (beides am Sender noch nicht geprüft).
- **Alarm nie ganz stumm (Entscheid des Autors):** Schaltet die Studio-Datei die Ansage eines Werts aus, oder hat ein
  Sensor bzw. Kanal keine eigene Ansage, kommt beim Alarm ein Ton. Ganz still nur mit `aus = true`.
- Mit Studio-Datei belegt nur, was hörbar war, den Abstand zur nächsten Ansage; stille Einträge blockieren die
  Ansagen nicht mehr. Ohne Studio-Datei bleibt es wie bisher.
- Sendertest 0.3.1: Motorschalter, Alarm bei SF scharf und aus, Flugerkennung und Flugliste bestanden. Nach «Alle
  Sensoren löschen» bleiben die Felder auf 0, bis das Modell neu geladen ist (Ursache wird gemessen); die Anleitung
  nennt den Umweg.
- Tests: `test/studio-test.lua` (i, j, k), `test/neustart-test.lua` (f, g).

## 0.3.1 (20.11.2026)

Korrekturen aus dem Sendertest von 0.3.0 (X18RS, Ethos 26.2.0):
- **Motorschalter:** Die Pille zeigte bei SF oben und unten «MOTOR AUS», Flugzeit und Flugerkennung über den
  Schalter liefen nicht. Schalterstellungen, logische Schalter und Funktionsschalter liest Elektro jetzt über ihren
  Zustand (`state`), andere Quellen wie bisher über den Wert. Bei jedem Umschalten steht eine Zeile im Log.
- **Sensoren nach «Alle Sensoren löschen»:** Alte Verweise lieferten 0 und lösten Alarme aus, «Sensoren suchen» füllte
  nur leere Zeilen. Die Suche bindet jetzt jede Zeile an den passenden neuen Sensor (AppID, Teilwert, Physical ID,
  Name); Zeilen ohne Gegenstück werden neu gesucht. Quellen ausserhalb der Telemetrie bleiben.
- **MAX-Werte:** Bekommt ein Feld eine neue Quelle, beginnen seine Höchst- und Tiefstwerte neu (vorher stand z. B.
  «MAX 98400» aus einer früheren Zuordnung).
- Alarme kommen weiterhin auch bei Motorschalter «aus» (Regel des Autors, Pflichttest im Testleitfaden 10).
- Tests: `test/suche-test.lua` (h), `test/neustart-test.lua` (d, e), Simulatorablauf 25 (SF umlegen).

## 0.3.0 (20.11.2026)

- **Einstellungsdatei aus Lua-Studio** (Lua-Studio-Format v1): Elektro liest beim Laden des Modells
  `scripts/studio/<Modell>.elektro.lua`, prüft jede Angabe und zeigt bei Problemen einen Hinweis (nie ein Absturz).
  Freie Kästchen mit sechs Darstellungsarten (Zahl, Ring, Balken waagrecht/senkrecht, Verlauf, Status), eigene
  Farben und Farbstufen, Zusatzzeile MIN/MAX/Ø, Einstellungen und Grenzwerte je Modell, Grenzen auch für Sensoren und
  Kanäle. Änderungen im Funken-Menü gehen in eine eigene Datei `…elektro.funke.lua`. Menü «Zurück auf Studio-Stand»
  bzw. «Zurück auf Standard». Info-Datei für Lua-Studio mit Sensorliste.
- Ohne Einstellungsdatei bleiben Anzeige, Einstellungen und Alarme wie in 0.2.0. Neu sind dann nur die Menüzeile
  «Studio-Datei: keine» mit «Zurück auf Standard» und die Info-Datei `scripts/studio/<Kennung>.elektro.info.json`
  für Lua-Studio (Modellname, Sender, Sensorliste).
- Tests: `test/studio-test.lua` (alle Angriffs- und Grenzfalldateien, volle Belegung, zehn Modellwechsel,
  Stromausfall beim Schreiben), Simulatorabläufe 40–43.

## 0.2.0 (20.11.2026)

- **Kompaktansicht:** Im Ethos-Layout mit Kopf- und Fussleiste erkennt Elektro das flache Fenster selbst und zeigt
  eine schmale Leiste (Flugzeit, Pillen, Empfang), vier Tachos und acht Felder. Der Hinweis «nur im Vollbild» fällt weg.
- **Gas %:** neuer Inhalt aus dem Gaskanal (kein Sensor nötig), mit dem Strom dazu. Ab Werk im grossen Feld unten
  links, das das Fliegerbild ersetzt; wählbar auch für jeden Tacho und jedes Feld.
- Fliegerbild und Einstellung «Fliegerbild» entfernt, ebenso Feld 7 und 8; neu «Grosses Feld (links)». Beim Update
  bleiben die übrigen Einstellungen, Flüge und Zähler erhalten. War das Fliegerbild aus, kommt der Inhalt von Feld 7
  ins grosse Feld; Feld 8 entfällt (`test/update-felder-test.lua`).
- Die Sensorsuche schreibt ihr Ergebnis ins Log.
- Am echten Sender getestet (X18RS, Ethos 26.2.0): Kompaktansicht, Gas % live, Flugerkennung über Gas, Log leer.
- Flugliste: Zeilen nie niedriger als 32 Pixel (auf kleinen Displays weniger Zeilen, mit Rollen).
- Sehr kleine Fenster (unter 300 × 150): nur Name und Flugzeit.

## 0.1.6 (20.11.2026)

Korrekturen aus der unabhängigen Prüfung:
- «AUF 0» und dann Neustart des Senders: Begann der Regler mit dem neuen Akku wieder bei 0, zeigte VERBRAUCHT
  über lange Zeit 0 mAh, und Akku % und der Kapazitätsalarm stimmten nicht. Elektro erkennt den Neubeginn jetzt
  auch nach einem Neustart.
- Ein pausierter Flug von vor dem Neustart lief mit dem nächsten Akku weiter (zwei Akkus als ein Flug). Mit
  «Akkuwechsel beendet Flug» wird er beim Einschalten abgeschlossen und kommt in die Liste.
- RSSI in dBm (ELRS, Crossfire) steht jetzt wie im Sensormenü da, z. B. «-80 dBm», statt umgerechnet als «40 dB».
- Anleitung: Bei allen Alarmen wird die Zahl angesagt; Hinweis zu dBm-Schwellen.
- Für Tester: README mit Schnellstart und englischer Zusammenfassung, `TESTLEITFADEN.md`, Vorlagen für
  Fehlermeldungen und Wünsche auf GitHub. Testabläufe ohne Pfade des Entwicklers.
- Am echten Sender getestet (X18RS, Ethos 26.2.0): 20 Flüge laden ohne Befehlsgrenze, Flug löschen, Datei
  schreiben, Log leer. Nicht am Sender getestet: Neustart mit pausiertem Flug.
- dBm-Alarm sagt die angezeigte Zahl an; Tiefstwert beginnt beim Wechsel dB/dBm neu.

## 0.1.5 (20.11.2026)

- Nach einem Neuladen der Skripte ruft Ethos die Widget-Rückrufe kurz ohne Widget auf; das gab Fehlermeldungen im
  Protokoll. Alle Rückrufe prüfen jetzt zuerst, ob das Widget da ist.
- Am echten Sender getestet (X18RS, Ethos 26.2.0): Anzeige, Sensorsuche mit 48 Sensoren, Neuladen ohne Fehler.

## 0.1.4 (20.11.2026)

- Sensorsuche brach am Sender mit vielen Sensoren ab («Max instructions count reached»). Sie läuft jetzt in
  Schritten über mehrere Aufrufe (je Aufruf höchstens 10 Sensoren lesen bzw. 25 Sensoren je Rückfallregel),
  die Kennung wird über einen Index nach AppID-Bereich nachgeschlagen. Höchstens rund 4'200 Befehle je Aufruf
  (gemessen am Mac mit 100 Sensoren); eine Suche mit 100 Sensoren dauert etwa 15 Sekunden.

## 0.1.3 (20.11.2026)

- Automatische Sensorzuordnung nach der gemeinsamen Kennung (AppID + Teilwert, `kennung.lua`): je Feld eine
  Rangfolge (z. B. Regler vor FAS/VFAS, Reglertemperatur vor Temp1), bei mehreren passenden Sensoren der mit Wert,
  sonst die niedrigste Instanz bzw. Physical ID, mit Hinweis im Menü. «Kraftstoff» 0x0600 in mAh zählt als
  Verbrauch, in % als Akku %. Name und Einheit nur noch als Rückfall für Sensoren ohne Kennung.
- Neue Menügruppe «Zuordnung prüfen»: je Sensor Name, Physical ID und AppID.

## 0.1.2 (19.11.2026)

- Werkvorgabe der Schalter am Sender behoben: Motor aus = SF↑ und Ansage = SG↓ werden beim ersten Start jetzt
  wirklich eingetragen (Ethos findet Schalterstellungen nur über ihre Nummer, nicht über den Namen).

## 0.1.1 (19.11.2026)

- Sprachansagen deutsch und englisch (13 Dateien in `audio/de` und `audio/en`): Alarme, «Motor aus», Akku-%-Schritte
  und Ansage auf Schalter sprechen jetzt statt nur Ton und Zahl.

## 0.1.0 (19.11.2026)

- Erste Fassung nach dem freigegebenen Konzept (19.11.2026): Seite 1 mit 4 Tachos und 6 Feldern (wählbar),
  Seite 2 Flugliste, Akku % vom Regler oder gerechnet, Zellen mit oder ohne Zellensensor, zwei Schwellen je Wert,
  Alarm- und Schrittansagen, Ansage auf Schalter, «Motor aus», Flug über Motorschalter oder Strom/Gas,
  deutsch und englisch, alle Displaygrössen. Speicherformat mit Formattabelle für spätere Updates.
