# Electric – display for electric planes (FrSky Ethos)

**English** · [Deutsch](README.de.md) · Documentation: [Wiki (English)](wiki/en/Installation.md) · [Wiki (Deutsch)](wiki/de/Installation.md)

This project is open source and free. If you like it, you can support it with a donation:

<a href="https://paypal.me/RaphaelHunziker"><img src=".github/paypal-donate.png" alt="Donate with PayPal" width="200"></a>

> **Configure on your PC with [Lua-Studio](https://github.com/Raffi1202/lua-studio)** – arrange the screen, choose values and alarms, then transfer to the radio. Download: [latest release](https://github.com/Raffi1202/lua-studio/releases/latest) · [Wiki](https://github.com/Raffi1202/lua-studio/tree/main/wiki)

**Electric** is an Ethos widget (full screen or compact view with the Ethos bars) for electric planes on FrSky radios
with a colour display. It shows battery %, cells (with or without a cell sensor), current, RPM, ESC temperature, used
capacity, power, altitude, speed and signal, with warnings and alarms with voice announcements and a flight list.
Display, menu and voice are in German and English.

![Electric on 800 × 480, dark (Ethos simulator)](docs/bilder-simulator/Electric%20-%20Sim%20800x480%2014%20Englisch%20Normal.png)

![Electric on 800 × 480, light](docs/bilder-simulator/Electric%20-%20Sim%20800x480%2051%20Hell%20Englisch.png)

![Electric on 800 × 480, alarm](docs/bilder-simulator/Electric%20-%20Sim%20800x480%2012%20Englisch.png)

- **Four gauges:** battery %, current, RPM and ESC temperature.
- **Six fields:** cell, used, power, altitude, speed and signal, plus a large **throttle %** field. You choose what goes where in the menu.
- **Full screen or compact:** in the layout with the Ethos top and bottom bars Electric shows a compact view by itself.
- **Cells:** with a cell sensor the lowest cell and the difference, without one pack voltage ÷ cell count.
- **Battery %:** from the ESC or calculated from resting voltage and used mAh.
- **Limits:** two per value (warning orange, alarm red with tone and announcement).
- **Switches:** announcement on SG↓, «motor off» on SF↑.
- **Three pages:** 1 display, 2 power (batteries with one bar per cell, BEC, signal per band), 3 flights. Swipe, rotary encoder or tap the page counter.
- **Flight list:** the last 20 flights, each one can be deleted.
- **Sensors** are assigned automatically on first start. What you choose by hand stays.
- **Lua-Studio:** a settings file per model from the PC app Lua-Studio designs the display freely (boxes with number,
  gauge, bar, graph or status, own colours; symbols removed from 0.8.0) and sets settings and limits. Without this file everything works as before.
- **New in 0.15.0:** one line for all Lua scripts (same grid, tiles and gauges), new page 2 «Power», flights on page 3, page counter «1/3» can be tapped; menu group «Warnings», «Fields and scales», «Find sensors automatically» › «Search (empty only)».
- **New in 0.14.0:** selectable top bar (up to 3 pills and 3 fields, e.g. VFR, signal bars, flight time, clock, radio battery) in the widget menu › Display; page counter always on the right.
- **New in 0.13.0:** same top bar as all Lua scripts (status pills, signal, page counter), alarm and warning reason in its own line under it; loading and saving in small steps and safely.
- **New in 0.12.0:** look like Ethos 26.2 (page and tile colours, accent colour instead of blue), alarm reason in plain text in the red top bar, «MIN» instead of «LOW», new menu order (Flight right after Battery).
- **New in 0.11.0:** light or dark like the radio (System › General), or fixed in the menu (Display › Theme).
- **New in 0.10.2:** «Reverse throttle» for throttle reversed (full throttle = stick back): display and flight detection follow it.
- **New in 0.10.0:** flight mode in the header, both receiver bands (RSSI/VFR 2.4 and 900, RX VFR), cells 2 and receiver battery 2.
- **New in 0.9.0:** one layout for all models: `Standard.electric.lua` applies to every model without its own file.
- **New in 0.7.0:** the Studio file is also found on the SD card or internal memory, can be chosen in the widget menu («Studio layout») and is adapted to other window sizes; a line at the bottom says why if it is not used.
- **New in 0.6.0 (breaking):** renamed from «Elektro» to **Electric** (widget, folder `scripts/electric`, Studio file `….electric.lua`). Add the widget again in every model, see [Upgrading](wiki/en/Installation.md#upgrading-from-the-german-version-elektro).
- **New in 0.5.0:** «alarm also with motor off» per value (menu and Lua-Studio, on by default), memory is freed on model
  change (about 5 KB stay instead of over 100 KB), the Studio file loads faster and shows «Loading Studio file ...».

**Status:** Stable release. License: GPL-3.0, see below.

## Quick start

1. Download `Electric-0.15.0.zip` from the latest **release**.
2. Connect the radio by USB, choose **Ethos Suite** on the radio and open the **FrSky Suite** on the computer.
3. Suite › **Lua library** › **Install from local ZIP** › choose the ZIP. Then restart the radio.
4. Model › Screens › **+** › layout **Full screen** (or with bars) › tap the field › widget **Electric**.
5. Switch the model on: Electric finds the sensors itself. Then set battery type, cell count and capacity in the widget menu under **Battery**.

Without the Suite it also works via USB storage or SD card (manual chapter 2). Settings, flights and counters stay when you update. If a model is copied in Ethos, the sensors come along, numbers, channels and switches do not (the model file belongs to the original).

**Install from the source code:** copy the folder `src/electric` from this repository to the SD card as `scripts/electric`, restart the radio, then choose the widget **Electric** (step 4 above).

**Signal (receiver) rule:** the search takes VFR (0xF010) first, then RX VFR (0xF011), otherwise RSSI. The display shows VFR in %; without VFR it shows RSSI in dB («VFR 97 %», «RSSI 80 dB» in the compact bar and the top bar; the signal field shows «97 %» with «VFR» below it). During setup and on «Search (empty only)», Electric takes VFR instead of an RSSI set by the search; during operation the source never changes. The background search only fills empty fields and never replaces an assigned source. Sources you choose by hand in the menu stay as you set them. The sensor lines accept only telemetry sensors; if you pick anything else (e.g. «Special › 0»), the line becomes empty. A sensor deleted in Ethos counts as «no value» at once (no announcement, no alarm).

## Tests

The tests run on a computer (Lua 5.4, optionally Node.js and the Ethos simulator). Every test with its purpose, exact command and requirements is listed in [test/LIESMICH.md](test/LIESMICH.md) (German, short English summary at the end).

## Documentation

| What | File |
|---|---|
| Wiki | [English](wiki/en/Installation.md) · [Deutsch](wiki/de/Installation.md) |
| Manual (PDF) | [`docs/Electric - Manual.pdf`](docs/Electric%20-%20Manual.pdf) · German: [`docs/Electric - Anleitung.pdf`](docs/Electric%20-%20Anleitung.pdf) |
| Bugs and wishes | GitHub › Issues › New issue |
| Versions | [`CHANGELOG.md`](CHANGELOG.md) |

## Radios

| Display | Radios |
|---|---|
| 800 × 480, touch | X20, X20S, X20HD, X20 Pro, X20R, X20RS, X18R, X18RS |
| 640 × 360, no touch | Twin X14, X14S |
| 480 × 320, touch | X18, X18S, X18SE, Twin X Lite, Twin X Lite S |
| 480 × 272, no touch | X10, X10S, X10 Express, X12S (with Ethos) |

Known problem: after «delete all sensors» in Ethos the fields show 0 until the model is reloaded.
Details (German): [README.de.md](README.de.md).

## Related projects

| Project | What it does |
|---|---|
| [Heli](https://github.com/Raffi1202/heli-lua) | Ethos widget for helicopters with telemetry (any flybarless system) |
| [Jet](https://github.com/Raffi1202/jet-lua) | Ethos widget for turbines (several ECU brands) |
| [Glider](https://github.com/Raffi1202/glider-lua) | Ethos widget for gliders (vario, thermals) |
| [Gas Engine ECU / Carb](https://github.com/Raffi1202/gas-engine-lua) | Ethos widgets for gas engines |
| [Lua-Studio](https://github.com/Raffi1202/lua-studio) | PC app to set up the widgets (Mac/Windows) |

## License

GPL-3.0, see [LICENSE](LICENSE). The module `src/electric/studio_symbole.lua` (decoration only from 0.8.0) comes from Lua-Studio (same author, same license).
