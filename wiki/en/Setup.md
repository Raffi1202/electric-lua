🇬🇧 English · [🇩🇪 Deutsch](../de/Einrichten.md)

# Setup

## 4. Set up the screen

1. Tap the **Screens** icon at the bottom (two rectangles).
2. Tap **+** at the top right.
3. Swipe down to the layout labelled **Full screen** and tap it: one single field without the Ethos bars, Electric shows the full view. A layout with one large field **without** that label has the Ethos top and bottom bars; if you choose it, Electric shows the compact view (chapter 7).
4. Tap the empty field, then **Widget**.
5. Swipe to the bottom of the list and select **Electric**. The display appears at once.

You reach the widget menu any time through Model › Screens › select the screen › tap the widget.

## 5. Sensors and battery

1. Switch the model on so telemetry runs. The first time, Electric finds the sensors itself; a short note in the accent colour «… sensors assigned automatically» appears.
2. Open the menu and the group **Sensors**. Check every line and select missing or wrong ones by hand. An empty line is allowed; the field then shows a dash. The lines for measured values accept only telemetry sensors. If you pick anything else in the selection dialog (e.g. «Special › 0»), the line becomes empty; this is how you empty a line (the dialog has no «empty» entry).
3. **Find sensors automatically** › **Search (empty only)** later fills only empty lines; your own choices stay. If you deleted sensors in Ethos or searched them again, Electric empties the lines of those sensors by itself (display «--», menu «---»); press «Search (empty only)» and the search fills them again. A deleted sensor counts as «no value» at once: no announcement, no alarm and no vibration, even before the line is emptied. Losing the signal in flight never empties a line. When searching, the search binds each line to the matching sensor (same ID and name); lines whose sensor is no longer in the sensor list, including ones you chose yourself, are searched again.
4. The group **Check assignment** shows each chosen sensor with physical ID and AppID (e.g. «ESC Current P04 / 0B50»). If several identical sensors matched, a line «n sensors match, chosen: … - please check» follows.
5. Open the group **Battery** and set **Battery type**, **Cell count** and **Capacity** of your flight pack.

| Menu line | Which sensor belongs there |
|---|---|
| Pack voltage | Voltage of the whole flight pack, e.g. «VFAS», «ESC Voltage», «Volt». Not the receiver voltage. |
| Cells (cell sensor) | Only if you have a cell sensor (e.g. FLVSS, shown as «Cells» or «LiPo»). Otherwise leave empty. |
| Current | ESC current, e.g. «Current», «ESC Current». |
| Used (mAh) | Consumed capacity, e.g. «Consumption». |
| Battery % (ESC) | Only if your ESC sends the battery level in %, e.g. «Fuel», «Bat%». |
| RPM, ESC temperature, BEC voltage | The matching values of the ESC. |
| Altitude, Vario, Speed | From a vario or GPS (e.g. «Alt», «VSpd», «GSpd»). |
| RSSI, LQ | Signal strength «RSSI» (dB); with ELRS and similar the link quality «LQ». Also «VFR 2.4», «VFR 900 (2nd band)» and «RX VFR» (in %): with VFR Electric shows VFR, otherwise RSSI. |

**Cells with and without a cell sensor.** With a cell sensor the field «CELL MIN» shows the weakest cell, below it a small bar per cell (the weakest in the accent colour) and «Δ» = difference between strongest and weakest cell. Without a cell sensor «CELL Ø» shows the average cell = pack voltage ÷ cell count, with a bar for the pack voltage. For this the
**Cell count** must be set; Electric never guesses it from the voltage. If it is 0 (auto) and there is no cell sensor, the field shows «Cell count?» in orange and the battery gauge «Set cell count».

![cell sensor](../../docs/bilder-simulator/Electric%20-%20Sim%20800x480%2020%20Zellensensor.png)
*With cell sensor: bar per cell*

![cell count missing](../../docs/bilder-simulator/Electric%20-%20Sim%20800x480%2011%20nur%20ein%20Teil%20der%20Sensoren.png)
*No cell sensor, no cell count: «Set cell count»*

## 6. All settings

Open the menu: Model › Screens › select the screen › tap the widget. Every change applies at once and is saved. If a model is copied in Ethos, the sensors come along, numbers, channels and switches do not (the model file belongs to the original).

| Group | Setting | Default | Effect |
|---|---|---|---|
| top | Find sensors automatically | – | Button «Search (empty only)»: fills only empty sensor lines, your own choices stay (chapter 5). |
| | Battery % from | – | Shows where the battery level comes from now: ESC, calculated or no value. |
| Sensors | 19 lines | empty | See chapter 5. |
| Battery | Battery type | LiPo | LiPo, LiHV, LiFe, Li-Ion or NiMH. Sets the curve for battery % and the bars. |
| Cell count (0 = auto) | 0 | Cells in series. 0 = from the cell sensor; without one please set it. |
| Capacity | 4500 mAh | Capacity of the flight pack, for battery % and the «Used» limit. 0 = battery % from voltage only. |
| Battery % from | ESC, else calculated | «always calculated» ignores the ESC value. |
| Divide RPM by | 1 | For ESCs sending electrical RPM: enter the number of pole pairs. |
| Flight | Detect flight by | Motor switch | Or «Current or throttle». |
| Throttle channel | empty | Throttle channel: for the THROTTLE field and for detection by throttle. |
| Reverse throttle | off | For throttle reversed (full throttle = stick back): throttle % = 100 − stick position, for the THROTTLE field and detection by throttle. |
| Flight from current | 3 A | From this current the flight runs. |
| Flight from throttle | 10 % | From this throttle position the flight runs. |
| Pause after | 20 s | Time without current and throttle until «Flight ended?» appears. |
| Flight counts from | 30 s | Shorter runs do not go into the list. |
| Battery change ends flight | on | A paused flight ends when telemetry is gone for over 30 s. |
| Limits | warning and alarm per value | see chapter 9 | 0 = off. |
| Warnings | Announce alarms | on | Off: on alarm only tone and display. |
| | Announce warnings too | off | On: the orange warning is announced too. |
| | Repeat alarm every | 10 s | 3 to 300 s. |
| | Tone on alarm | on | Beep before the alarm announcement. |
| | Vibration on alarm | off | The radio vibrates on every alarm. |
| Alarm also with motor off | on/off per value (10 lines) | on | Off = this value stays silent while the motor is off (chapter 9). |
| Switches | Motor off at | SF↑ | Switch position in which the motor is off. |
| Announce at | SG↓ | Switch position for the announcement. |
| Switch 1 and 2 | empty | Own switches shown in the top bar while switched on. |
| Switch 1 and 2 name | SCHALTER 1 / 2 | Your own name, up to 12 characters, e.g. STABI or GEAR. |
| Announcements | Announce battery % every | 10 % | off, 5 %, 10 % or 20 %. |
| Announce «motor off» | on | Announcement when the motor is switched off. |
| Announce: battery % | on | What the announce switch says. |
| Announce: flight time | on |
| Announce: altitude | off |
| Announce: used | off |
| Fields and scales | Gauge 1 to 4, Field 1 to 6 | as in the picture | Content: Battery %, Current, RPM, ESC temp., Cell, Pack voltage, Used, Power, Altitude, Vario, Speed, Signal, BEC, Flight time, Throttle % or empty. |
| Large field (left) | Throttle % | The large field at the bottom left; in the compact view the first of the eight fields. After an update from 0.1.x it shows what was in field 7, if the plane picture was off. |
| Current / RPM / Temp. gauge up to | 120 A / 12000 / 100 °C | End value of the arc. |
| Display | Sprache / Language | as the radio | German or English for display, menu and announcements. The menu changes the next time it is opened. |
| Display | Theme | Like radio | «Like radio» follows the radio theme (System › General, light or dark), a change shows after about 1 s. «Light» or «Dark» applies regardless of the radio. |
| Display | Show flight mode | on | On: name of the active flight mode in the top bar (compact view: right of the flight time). |
| Display | Header pill 1–3, field 1–3 | State · Motor \| VFR · Radio battery | Choose the top bar in full screen: up to 3 pills on the left (state, flight mode, motor, switch 1/2), up to 3 fields on the right (VFR, RSSI, LQ, receiver battery, radio battery, signal bars, flight time, clock, model name, flight number); the page counter is always on the far right. |

---
[← Home](../Home.md) | [Previous](Installation.md) | [Next →](Display.md)
