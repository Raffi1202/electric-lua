🇬🇧 English · [🇩🇪 Deutsch](../de/Installation.md)

# Installation

## 1. What you need

- A FrSky radio with Ethos 26.2 and a colour display (list at the end).

- An electric model with telemetry, sensors already discovered (Ethos 26.2: Model › Telemetry › menu ⋮ › Discover new sensors; without this step Electric finds no sensors either). At least the pack voltage is needed; current, consumption, RPM, temperature, altitude, speed and a cell sensor are optional.

- A computer with FrSky Suite and a USB cable.

- The file `Electric-0.15.0.zip`. It is inside `Electric-0.15.0-share.zip`. Unzip only the outer ZIP, not the inner one.

## 2. Install

1. Switch the radio on and connect it to the computer with the USB cable.
2. The radio shows a choice. Select **Ethos Suite**.
3. Open **FrSky Suite** on the computer. The radio appears at the top.
4. Click **Lua library**, then **Install from local ZIP**.
5. Select `Electric-0.15.0.zip`. The Suite copies everything to the right place.
6. Unplug the cable and restart the radio.

**From the source code:** copy the folder `src/electric` of the repository to `scripts/electric` on the SD card, restart the radio, choose the widget **Electric**.

Without the Suite: connect the radio as «USB storage» and copy the folder `electric` from the ZIP into `scripts`. If your radio loads scripts from the SD card (System › General › Storage location), it belongs in `scripts` on the SD card. Overwrite an existing folder, do not delete it.

## 3. Which radios

| Display | Radios |
|---|---|
| 800 × 480, touch | X20, X20S, X20HD, X20 Pro, X20R, X20RS, X18R, X18RS |
| 640 × 360, no touch | Twin X14, X14S |
| 480 × 320, touch | X18, X18S, X18SE, Twin X Lite, Twin X Lite S |
| 480 × 272, no touch | X10, X10S, X10 Express, X12S with Ethos |

Electric version 0.15.0 · 20 Dec 2026

## Upgrading from the German version (Elektro)

Electric was called **Elektro** up to version 0.5.0. From 0.6.0 everything has English names: widget **Electric**, folder `scripts/electric`, Studio file `<model>.electric.lua`. This is a breaking change:
- Install `Electric-0.15.0.zip`, then **add the widget again** in every model (Model › Screens › tap the field › widget **Electric**). Sensors and switches of Elektro are in the widget memory and are only kept if the model is converted to the new widget key; settings, counters and the flight list from `scripts/elektro/daten/` are taken over automatically on the first start (the old folder is never deleted by Electric).
- Studio files: re-transfer them from Lua-Studio (they are then named `….electric.lua`). Until then Electric still reads an old `….elektro.lua` and writes «old studio file found, please re-transfer» to the log.
- The old folder `scripts/elektro` can be deleted after the change.

---
[← Home](../Home.md) | Previous | [Next →](Setup.md)
