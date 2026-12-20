[🇬🇧 English](../en/Display.md) · 🇩🇪 Deutsch

# Anzeige

## 7. Die Anzeige

![Anzeige mit Nummern](../../docs/bilder-simulator/Electric%20-%20Sim%20800x480%2004%20Normal.png)

*Die Nummern der Tabelle sind im PDF der Anleitung ins Bild eingezeichnet.*

| Nr. | Was du siehst | Was es bedeutet |
|---|---|---|
| 1 | Kopfzeile und Meldezeile | Statusleiste oben wie bei allen Luas: links bis 3 Pillen (ab Werk Zustand und Motor), rechts bis 3 Felder (ab Werk VFR und Senderakku) und der Seitenzähler («1/3»; antippen blättert zur nächsten Seite). Was dort steht, wählst du im Menü unter Anzeige (Kopfleiste Pille 1–3, Feld 1–3). Darunter erscheint bei einer Warnung eine orange, bei einem Alarm eine rote Meldezeile mit dem Grund im Klartext (z. B. «AKKU TIEF»), sonst für Hinweise. |
| 2 | Pille Zustand | OK, WARNUNG, ALARM oder KEINE DATEN. Bei einem Alarm blinkt sie. |
| 3 | SCHARF / MOTOR AUS | Stellung des Motorschalters (nur wenn einer eingestellt ist). Deine eigenen Schalter erscheinen als Pille, solange sie eingeschaltet sind (z. B. «FAHRWERK»), wenn du im Menü unter Anzeige «Schalter 1» oder «Schalter 2» als Kopfleisten-Pille wählst (nicht auf Displays unter 560 Pixel Breite). |
| 4 | VFR, Akkusymbol, Seitenzähler | Ab Werk die Empfangsqualität VFR in % und der Akku des Senders, ganz rechts die Seite («1/3»). Als Feld wählbar sind auch RSSI, LQ, Empfängerakku, Empfangsbalken, Flugzeit (Minuten:Sekunden, läuft nur, solange der Motor an ist), Uhrzeit, Modellname und Flugnummer. |
| 5 | Vier Tachos | Ab Werk AKKU (Akkustand in %, darunter Zellenzahl und Gesamtspannung), STROM in Ampere, DREHZAHL in U/min und REGLERTEMP. in °C. «MAX» darunter ist der höchste gemessene Wert mit diesem Akku, keine Grenze. |
| 6 | GAS | Gas in % aus dem Gaskanal, darunter der Strom dazu («bei 46 A») und ein Balken. Steht dort orange «Gaskanal wählen», im Menü unter Flug den Gaskanal wählen. Im Menü (Felder und Skalen › Grosses Feld) wählst du auch einen anderen Inhalt. |
| 7 | «8 Flüge» | Zahl der Flüge dieses Modells, der laufende mitgezählt, sobald er zählt (Kapitel 8). Antippen öffnet die Flugliste (Seite 3). |
| 8 | ZELLE Ø oder ZELLE MIN | Spannung je Zelle unter Last (Kasten in Kapitel 5). «MIN» ist der tiefste Wert mit diesem Akku. |
| 9 | VERBRAUCHT, Knopf AUF 0 | Verbrauchte mAh seit dem Anstecken bzw. seit «AUF 0». Den Knopf brauchst du nur, wenn dein Regler beim Akkuwechsel nicht selbst bei 0 beginnt. |
| 10 | LEISTUNG | Gesamtspannung × Strom in Watt, darunter die verbrauchte Energie in Wh mit diesem Akku. |
| 11 | HÖHE | Höhe in Metern, darunter Steigen ↑ oder Sinken ↓ in m/s und links grau die höchste Höhe mit diesem Akku. |
| 12 | SPEED | Geschwindigkeit in km/h, darunter der höchste Wert. |
| 13 | EMPFANG | Gross der Wert mit Einheit, klein darunter die Art: mit VFR z. B. «97 %» und «VFR», ohne VFR RSSI in dB («80 dB» und «RSSI»), ohne beide LQ. Liefert dein Empfänger RSSI in dBm (negativ, z. B. ELRS, Crossfire), steht er wie im Sensormenü da, z. B. «-80 dBm». In der Kompaktleiste und im Kopfleisten-Feld steht dasselbe in einer Zeile («VFR 97 %», «RSSI 80 dB»). Die Bänder einzeln, LQ und die tiefsten Werte stehen auf Seite 2. |

Ein kurzer grauer Strich statt einer Zahl heisst: Dieser Wert kommt gerade nicht an oder hat keinen Sensor. Was in welchem Tacho und Feld steht, kannst du im Menü ändern (Kapitel 6, Gruppe Felder und Skalen).

**Akku %** kommt vom Regler, wenn er ihn liefert und «Akku % kommt von» auf «Regler, sonst gerechnet» steht. Sonst rechnet Electric: Steht das Modell 2 Sekunden ohne Strom, liest es aus der Ruhespannung den Startwert (Kennlinie der Akkuart) und zählt danach mit den verbrauchten mAh und der Kapazität herunter. Dann steht unter dem Tacho «RUHE». Was gerade gilt, steht im Menü in der Zeile «Akku % kommt von».

**Neuer Akku:** Ist die Telemetrie über 30 Sekunden weg (Akku abgesteckt), beginnen MAX- und MIN-Werte, Wh und Akku % von vorn.

### Drei Seiten

Electric hat drei Seiten: **1** die Anzeige, **2** Elektrik, **3** Flüge. Nach links wischen blättert zur nächsten Seite, nach rechts wischen zurück. Im Vollbild blättert auch ein Tipp auf den Seitenzähler oben rechts («1/3») zur nächsten Seite, nach Seite 3 wieder auf Seite 1. Das Drehrad blättert 1 → 2 → 3 und wählt auf Seite 3 die Flüge. «8 Flüge» (Kompaktansicht: FLÜGE) öffnet direkt Seite 3.

### Seite 2: Elektrik

![Seite 2 Elektrik](../../docs/bilder-simulator/Electric%20-%20Sim%20800x480%2028%20Elektrik.png)
*Seite 2 mit Zellensensor, Zellen ungleich: die tiefste Zelle ist orange*

Oben die Akkus, je Akku eine Kachel. **ANTRIEB** ist der Flugakku mit Zellenzahl (z. B. «ANTRIEB 6S») und rechts der Gesamtspannung. Mit Zellensensor steht darunter ein Balken je Zelle mit der Zellspannung, links unten «Δ» (Unterschied der Zellen), rechts «MIN» (tiefste Zelle mit diesem Akku); ohne Zellensensor ein Balken mit Akku %. Die Balken sind grün, unter der Warngrenze orange, unter der Alarmgrenze rot; bei «Zellen ungleich» ist die tiefste Zelle orange. **AKKU 2** erscheint, wenn «Zellen 2» als eigener Akku eingestellt ist. **BEC** zeigt die BEC-Spannung mit Balken, links unten «2: …» den Empfänger-Akku 2, rechts «MIN».

Unten **EMPFANG**: in der ersten Zeile RX VFR, ohne RX VFR die LQ (mit «MIN»), darunter 2,4 GHz und 900 MHz mit VFR als Balken und RSSI klein rechts; ohne VFR steht RSSI selbst als Balken (Empfänger mit einem Band: eine Zeile). Auf Seite 2 stehen nur Zeilen, für die ein Sensor zugeordnet ist. Bei einem Alarm bekommt die Kachel einen roten Rahmen. Seite 2 gibt es auch in der Kompaktansicht.

![Seite 2 in der Kompaktansicht](../../docs/bilder-simulator/Electric%20-%20Sim%20784x316%2037%20Kompakt%20Elektrik.png)
*Seite 2 in der Kompaktansicht (784 × 316)*

### Kompaktansicht

Wählst du das Layout mit Kopf- und Fussleiste (Kapitel 4), merkt Electric das selbst und zeigt eine kompakte Ansicht: oben eine schmale Leiste mit Flugzeit, SCHARF / MOTOR AUS und Empfang (Modellname und Senderakku stehen in der Ethos-Kopfzeile), darunter die vier Tachos und acht Felder: das grosse Feld (ab Werk GAS, Balken klein links unten), Feld 1 bis 6 und FLÜGE. Antippen von FLÜGE öffnet die Flugliste (Seite 3). Die Kompaktansicht hat keinen Seitenzähler: Du blätterst mit Wischen oder dem Drehrad. Alles andere geht wie im Vollbild.

![Kompaktansicht](../../docs/bilder-simulator/Electric%20-%20Sim%20784x316%2030%20Kompakt%20Normal%20mit%20Gas.png) Kompaktansicht auf X20 und X18RS (784 × 316). Auf X14 und X18 / Twin X Lite ist sie entsprechend kleiner. In einem Teilfeld (z. B. Layout 1x2, rund 390 × 310) stehen die Titel in eigener Höhe unter dem Rand; die Schrift wird dort sehr klein, das Vollbild ist besser lesbar.

### Empfangsregel (VFR oder RSSI)

Die automatische Suche nimmt zuerst VFR (0xF010), dann RX VFR (0xF011), sonst RSSI. Angezeigt wird VFR in %, ohne VFR RSSI in dB. Beim Einrichten und bei «Suchen (nur leere)» nimmt Electric VFR statt eines von der Suche gesetzten RSSI; im Betrieb wechselt die Quelle nie. Die automatische Hintergrundsuche füllt nur leere Felder und ersetzt nie eine belegte Quelle; erscheint VFR erst später, drücke «Suchen (nur leere)». Quellen, die du von Hand im Menü wählst, bleiben so, wie du sie gewählt hast, und die automatische Suche endet.

### Flugphase, zwei Empfangsbänder, zweiter Akku (ab 0.10.0)

- **Flugphase:** Hat das Modell mehrere Flugphasen, steht der Name der aktiven Phase klein unter dem Modellnamen (Kompaktansicht: rechts neben der Flugzeit). Ethos sagt einem Lua nicht, wie viele Phasen es gibt; die Zeile erscheint darum, sobald das Modell einmal in einer anderen als der ersten Phase war, und wird pro Modell gemerkt. Menü: «Flugphase anzeigen».
- **Design (ab 0.11.0):** Steht der Sender auf Hell (System › Allgemein › Design), zeichnet Electric hell mit dunkler Schrift, nach etwa 1 s auch im Betrieb. Ab 0.12.0 sind die Farben wie in Ethos 26.2: dunkel Seite 16,16,16 und Kacheln 24,32,41, hell Seite 238,238,246 und Kacheln 213,214,213. Unter Anzeige › Design lässt sich «Hell» oder «Dunkel» fest wählen. Die Farben behalten ihre Bedeutung. Farben aus einer Studio-Datei passt Electric im hellen Design an: fast Weiss oder Grau wird dunkle Schrift, helle Farben werden abgedunkelt (ab 0.11.1). Ein Platz mit eigenem Hintergrund behält seine Schriftfarben; ist der Hintergrund dunkel, bleiben auch Titel und Nebentext hell (ab 0.11.2).

- **Zwei Empfangsbänder:** Bei Empfängern mit zwei Bändern (TD 2,4 GHz + 900 MHz, LoRa) erkennt die Suche RSSI und VFR je Band selbst (Ethos meldet das Band jedes Sensors). Die Empfangskachel auf Seite 1 zeigt den VFR des besseren Bands (ohne VFR: RSSI in dB); die Bänder einzeln mit VFR und RSSI stehen auf Seite 2 Elektrik. Warnung je Band («Achtung! Empfang 2,4 Gigahertz» bzw. «900 Megahertz», Grenze «VFR Warnung unter»), Alarm auf das angezeigte VFR (Grenze «VFR Alarm unter»): das bessere Band von 0xF010, sonst RX VFR 0xF011. Was rot gezeichnet wird, wird auch angesagt, mit derselben Grenze. Damit nicht alles gleichzeitig kommt: RSSI je Band nur ohne VFR, und während eines Empfangsalarms schweigen die Warnungen je Band.

- **Zellen 2 und Empfänger-Akku 2:** Ein zweiter Zellensensor (andere Physical ID) wird als «Zellen 2» gefunden. «in Serie»: beide gehören zum selben Akku (tiefste Zelle aus beiden; Gesamtspannung = Summe der Zellen, wenn kein Spannungssensor zugewiesen ist). «eigener Akku»: eigene Zellenzahl, Akkuart und Grenzen (Akku 2 und Zelle Akku 2, je Warnung und Alarm; ab Werk wie Akku 1), Warnung «Zellenspannung Akku 2», «Akku 2» in Prozent mit Ansage. Unter 0,5 V gilt ein Sensor als «kein Akku». «Empfänger-Akku 2» (RxBatt 2) hat die Grenzen des BEC und die Ansage «Achtung! Empfängerakku 2».


## 8. Bedienen

### Flüge erkennen

Ab Werk erkennt Electric einen Flug am **Motorschalter**: «Motor aus bei» steht auf **SF↑**. Schaltest du den Motor scharf, beginnt die Flugzeit; schaltest du ihn aus, sagt der Sender «Motor aus», die Zeit hält an und es kommt die Frage «Flug beendet?».

- **JA, BEENDET**: Der Flug kommt in die Liste.

- **NEIN, NUR PAUSE**: Der Flug bleibt offen. Schaltest du den Motor wieder scharf, läuft er weiter.

- Ein pausierter Flug endet von selbst, wenn du den Akku absteckst (Telemetrie über 30 s weg, «Akkuwechsel beendet Flug»).

Ein Flug zählt erst ab 30 Sekunden Motorlaufzeit («Flug zählt ab»); kürzere Läufe am Boden fallen weg. Ohne Motorschalter oder mit «Flug erkennen über» = «Strom oder Gas» beginnt der Flug, sobald der Strom über 3 A oder das Gas über 10 % liegt, und die Pause mit der Frage kommt nach 20 Sekunden darunter.

![Flug beendet?](../../docs/bilder-simulator/Electric%20-%20Sim%20800x480%2007%20Rueckfrage%20Flug%20beendet.png)

### Flüge (Seite 3)

Tippe auf «8 Flüge» oder blättere auf Seite 3. Rechts stehen die Flüge, der neuste oben, der laufende zuoberst mit einem Rahmen in der Akzentfarbe und «läuft» oder «Pause». Tippe einen Flug an: Links erscheinen seine Werte (Werte ohne Sensor fallen weg). Nach dem Ende eines Flugs ist dieser Flug gewählt. Mit dem Drehrad wählst du Flüge auch ohne Tippen.

![Flugliste](../../docs/bilder-simulator/Electric%20-%20Sim%20800x480%2022%20Flugliste.png)

1. Einen Flug löschen: Flug antippen, **FLUG n LÖSCHEN**, dann **JA, LÖSCHEN**. Die späteren Nummern rücken nach.
2. Alle Flüge löschen: **LISTE LÖSCHEN**, dann **JA, LÖSCHEN**. Der Zähler beginnt wieder bei 1.
3. Zurück zur Anzeige: **< ZURÜCK**. Nach rechts wischen führt auf Seite 2 Elektrik.

Die Liste behält die letzten 20 Flüge. Sie bleibt beim Ausschalten erhalten. Ein pausierter Flug wird beim nächsten Einschalten abgeschlossen und kommt in die Liste (wenn «Akkuwechsel beendet Flug» an ist).

### Verbrauch auf 0

Tippe im Feld VERBRAUCHT auf **AUF 0** und bestätige mit **JA, AUF 0**. Mit **ABBRECHEN** bleibt alles, wie es ist.

### Ansage auf Schalter

Schaltest du **SG↓** ein («Ansage bei»), sagt der Sender den Akkustand und die Flugzeit an. Was angesagt wird, wählst du in der Gruppe Ansagen. Ausserdem sagt Electric beim Entladen alle 10 % den Akkustand an («Akku % ansagen alle»).

### Sender ohne Berührung (X14, X10, X12)

Im Menü oben gibt es **Kapazität auf 0**, **Flug löschen** (vorher bei «Flug Nr. zum Löschen» die Nummer wählen) und
**Ganze Liste löschen**, jeweils mit Rückfrage. Mit dem Drehrad blätterst du von der Anzeige über Seite 2 Elektrik auf die Flugliste (Seite 3) und wählst dort Flüge; vor den ersten Flug zurückdrehen führt wieder auf Seite 2.

---
[← Start](../Home.md) | [Zurück](Einrichten.md) | [Weiter →](Alarme.md)
