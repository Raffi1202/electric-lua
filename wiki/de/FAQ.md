[🇬🇧 English](../en/FAQ.md) · 🇩🇪 Deutsch

# FAQ

**Brauche ich Lua-Studio?**  
Nein. Ohne Einstellungsdatei arbeitet Electric genau wie beschrieben, ohne Hinweis.

**Schaltet der Motorschalter Alarme stumm?**  
Nein, ab Werk nicht. Nur wenn du «Alarm auch bei Motor aus» für einen Wert ausschaltest, siehe [Alarme](Alarme.md).

**Ich habe in Ethos Sensoren gelöscht oder neu gesucht. Was passiert im Lua?**  
Electric erkennt gelöschte Telemetriesensoren und leert die zugehörigen Zeilen (Anzeige «--», Menü «---»). Drücke im Menü bei «Sensoren automatisch suchen» auf «Suchen (nur leere)», dann füllt die Suche sie wieder. Fehlt nur das Signal im Flug, bleiben alle Zeilen erhalten.

**Wechselt Electric im Betrieb von RSSI auf VFR?**  
Nein. Beim Einrichten und bei «Suchen (nur leere)» nimmt Electric VFR statt eines von der Suche gesetzten RSSI; im Betrieb wechselt die Quelle nie.

---
[← Start](../Home.md) | [Zurück](Lua-Studio.md) | [Weiter →](Fehlerbehebung.md)
