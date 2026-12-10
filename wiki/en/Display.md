🇬🇧 English · [🇩🇪 Deutsch](../de/Anzeige.md)

# Display

## 7. The display

![Display with numbers](../../docs/bilder-simulator/Electric%20-%20Sim%20800x480%2012%20Englisch.png)

*The numbers of the table are drawn into this picture in the PDF manual.*

This picture shows an alarm (red frames; the reason is in the red message line under the top bar).

| No. | What you see | What it means |
|---|---|---|
| 1 | Top bar and message line | Status bar at the top as in all Lua scripts: up to 3 pills on the left (by default state and motor), up to 3 fields on the right (by default VFR and radio battery) and the page counter («1/2»). You choose what is shown in the menu under Display (Header pill 1–3, field 1–3). Below it an orange message line appears on a warning and a red one on an alarm, with the reason in plain text (e.g. «BATTERY LOW»), otherwise for hints. |
| 2 | State pill | OK, WARNING, ALARM or NO DATA. It flashes on an alarm. |
| 3 | ARMED / MOTOR OFF | Position of the motor switch (only if one is set). Your own switches appear as a pill while switched on (e.g. «GEAR») if you choose «Switch 1» or «Switch 2» as a header pill in the menu under Display (not on displays less than 560 pixels wide). |
| 4 | VFR, battery icon, page counter | By default the signal quality VFR in % and the radio's own battery, at the far right the page («1/2»). Also selectable as a field: RSSI, LQ, receiver battery, signal bars, flight time (minutes:seconds, runs only while the motor is on), clock, model name and flight number. |
| 5 | Four gauges | By default BATTERY (level in %, below it cell count and pack voltage), CURRENT in amps, RPM in rpm and ESC TEMP in °C. «MAX» below is the highest value measured with this pack, not a limit. |
| 6 | THROTTLE | Throttle in % from the throttle channel, below it the current at that moment («at 46 A») and a bar. If it shows «Select throttle» in orange, choose the Throttle channel in the menu under Flight. In the menu (Fields › Large field) you can also choose another content. |
| 7 | «8 flights» | Number of flights of this model, the current one included once it counts (chapter 8). Tap to open the flight list. |
| 8 | CELL Ø or CELL MIN | Voltage per cell under load (box in chapter 5). «MIN» is the lowest value with this pack. |
| 9 | USED, button TO 0 | mAh used since plugging in or since «TO 0». You only need the button if your ESC does not start at 0 after a pack change. |
| 10 | POWER | Pack voltage × current in watts, below it the energy used with this pack in Wh. |
| 11 | ALTITUDE | Altitude in metres, below it climb ↑ or sink ↓ in m/s and in grey the highest altitude with this pack. |
| 12 | SPEED | Speed in km/h, below it the highest value. |
| 13 | SIGNAL | With VFR large «VFR 97 %», small below «RSSI 80 dB». Without VFR large «RSSI 80 dB» (below it LQ and the lowest RSSI, «MIN»). If your receiver sends RSSI in dBm (negative, e.g. ELRS, Crossfire), it is shown as in the sensor menu, e.g. «-80 dBm». The same wording is used in the compact bar and the top bar field. |

A short grey dash instead of a number means: this value is not arriving or has no sensor. You choose what each gauge and field shows in the menu (chapter 6, group Fields).

**Battery %** comes from the ESC if it sends it and «Battery % from» is «ESC, else calculated». Otherwise Electric calculates: when the model rests 2 seconds without current, it takes the start value from the resting voltage (curve of the battery type) and then counts down with the used mAh and the capacity. «REST» then appears below the gauge. The menu line «Battery % from» shows what applies.

**New pack:** if telemetry is gone for more than 30 seconds (pack unplugged), MAX and MIN values, Wh and battery % start again.

### Compact view

If you choose the layout with top and bottom bars (chapter 4), Electric notices it and shows a compact view: a narrow bar with flight time, ARMED / MOTOR OFF and signal (model name and radio battery are in the Ethos top bar), below it the four gauges and eight fields: the large field (THROTTLE by default, small bar at the bottom left), fields 1 to 6 and FLIGHTS. Tap FLIGHTS to open the flight list. Everything else works as in the full screen.

![compact view](../../docs/bilder-simulator/Electric%20-%20Sim%20784x316%2030%20Kompakt%20Normal%20mit%20Gas.png) Compact view on X20 and X18RS (784 × 316). On X14 and X18 / Twin X Lite it is smaller accordingly. In a part of the screen (e.g. layout 1x2, about 390 × 310) the titles keep their own height below the border; the text gets very small there, so the full screen is easier to read.

### Signal rule (VFR or RSSI)

The automatic search takes VFR (0xF010) first, then RX VFR (0xF011), otherwise RSSI. The display shows VFR in %; without VFR it shows RSSI in dB. During setup and on «Search», Electric takes VFR instead of an RSSI set by the search; during operation the source never changes. The automatic background search only fills empty fields and never replaces an assigned source; if VFR appears only later, press «Search». Sources you choose by hand in the menu stay as you chose them and the automatic search ends.

### Flight mode, two receiver bands, second battery (from 0.10.0)

- **Flight mode:** If the model has several flight modes, the active one is shown small under the model name (compact view: right of the flight time). Ethos does not tell a Lua how many modes exist, so the line appears once the model has been in a mode other than the first one, and this is remembered per model. Menu: «Show flight mode».
- **Theme (from 0.11.0):** If the radio is set to Light (System › General), Electric draws light with dark text, within about 1 s also while running. From 0.12.0 the colours match Ethos 26.2: dark page 16,16,16 and tiles 24,32,41, light page 238,238,246 and tiles 213,214,213. Display › Theme can be set to «Light» or «Dark» permanently. Colours keep their meaning. In the light theme, colours from a Studio file are adapted: almost white or grey becomes dark text, light colours are darkened (from 0.11.1). A place with its own background keeps its text colours; if that background is dark, title and small text stay light too (from 0.11.2).

- **Two receiver bands:** With dual-band receivers (TD 2.4 GHz + 900 MHz, LoRa) the search finds RSSI and VFR per band by itself (Ethos reports the band of each sensor). The receiver box shows the better band large and «VFR 2.4 x% 900 y%» below (without VFR: RSSI in dB). Warning per band («Warning! 2.4 gigahertz signal» / «900 megahertz signal», limit «VFR warning below»), alarm on the displayed VFR (limit «VFR alarm below»): the better band of 0xF010, otherwise RX VFR 0xF011. What is drawn red is also announced, with the same limit. So that not everything comes at once: RSSI per band only without VFR, and during a receiver alarm the per-band warnings are silent.

- **Cells 2 and receiver battery 2:** A second cell sensor (different physical ID) is found as «Cells 2». «in series»: both belong to the same pack (lowest cell of both; total voltage = sum of the cells if no voltage sensor is assigned). «own battery»: own cell count, battery type and limits (battery 2 and cell battery 2, warning and alarm each; by default as battery 1), warning «Cell voltage battery 2», «Battery 2» in percent with announcement. Below 0.5 V a sensor counts as «no battery». «Receiver battery 2» (RxBatt 2) uses the BEC limits and «Warning! Receiver battery 2».


## 8. Operation

### Detecting flights

By default Electric detects a flight by the **motor switch**: «Motor off at» is **SF↑**. Arm the motor and the flight time starts; switch it off and the radio says «Motor off», the time stops and the question «Flight ended?» appears.

- **YES, ENDED**: the flight goes into the list.

- **NO, JUST PAUSE**: the flight stays open. Arm the motor again and it continues.

- A paused flight ends by itself when you unplug the pack (telemetry gone for over 30 s, «Battery change ends flight»).

A flight counts only after 30 seconds of motor time («Flight counts from»); shorter runs on the ground are dropped. Without a motor switch, or with «Detect flight by» = «Current or throttle», the flight starts as soon as the current is above 3 A or the throttle above 10 %, and the pause with the question comes after 20 seconds below.

### Flight list (page 2)

Swipe left or tap «8 flights». The flights are on the right, newest first, the current one in green with «running» or «paused». Tap a flight and its values appear on the left. The rotary encoder also selects flights.

![flight list](../../docs/bilder-simulator/Electric%20-%20Sim%20800x480%2013%20Englisch%20Flugliste.png)

1. Delete one flight: tap it, **DELETE FLIGHT n**, then **YES, DELETE**. The later numbers move up.
2. Delete all flights: **CLEAR LIST**, then **YES, DELETE**. The counter starts at 1 again.
3. Back to the display: **< BACK** or swipe right.

The list keeps the last 20 flights. It survives switching off. A paused flight is closed at the next switch-on and goes into the list (if «Battery change ends flight» is on).

### Used capacity to 0

Tap **TO 0** in the USED field and confirm with **YES, TO 0**. **CANCEL** leaves everything as it is.

### Announcement on a switch

Switch **SG↓** on («Announce at») and the radio announces battery level and flight time. Choose what is announced in the group Announcements. In addition Electric announces the battery level every 10 % while discharging («Announce battery % every»).

### Radios without touch (X14, X10, X12)

At the top of the menu there are **Capacity to 0**, **Delete flight** (first choose the number at «Flight no. to delete») and **Delete whole list**, each with a question. The rotary encoder takes you to the flight list and selects flights; turning back before the first flight returns to the display.

---
[← Home](../Home.md) | [Previous](Setup.md) | [Next →](Alarms.md)
