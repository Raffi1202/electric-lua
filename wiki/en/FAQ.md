🇬🇧 English · [🇩🇪 Deutsch](../de/FAQ.md)

# FAQ

**Do I need Lua-Studio?**  
No. Without a settings file Electric works exactly as described, without any message.

**Does the motor switch silence alarms?**  
No, not by default. Only if you switch «Alarm also with motor off» off for a value, see [Alarms](Alarms.md).

**I deleted or re-searched sensors in Ethos. What happens in the Lua?**  
Electric notices deleted telemetry sensors and empties the matching lines (display «--», menu «---»). Press «Search (empty only)» at «Find sensors automatically» in the menu and the search fills them again. If only the signal is missing in flight, all lines stay.

**Does Electric switch from RSSI to VFR during operation?**  
No. During setup and on «Search (empty only)», Electric takes VFR instead of an RSSI set by the search; during operation the source never changes.

---
[← Home](../Home.md) | [Previous](Lua-Studio.md) | [Next →](Troubleshooting.md)
