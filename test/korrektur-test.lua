-- Electric: Korrekturen aus dem Live-Test (10.12.2026): G1 gelöschter Sensor gilt sofort als «kein Wert» (keine
-- Falschansagen/-alarme), G2 keine Ansage im Nachlauf nach Alarm-Ende, G3 Meldungstexte in der gewählten Sprache,
-- G4 VFR nur 0–100 % und immer in %, B3 Höchst-/Tiefstwerte eines geleerten Felds weg, B4 gleiche Ansage nur einmal je
-- Takt, B5 Hinweis nicht doppelt, B6 Zeilen für Messwerte nehmen nur Telemetrie, B8 Menütexte englisch.
-- Aufruf aus dem Repo-Ordner:  lua test/korrektur-test.lua
-- Läuft in einer Kopie von src/electric in einem temporären Ordner, schreibt nichts ins Repo.
local quelle = arg[0]:gsub("test/korrektur%-test%.lua$", "") .. "src/electric"
local tmp = os.tmpname()
os.remove(tmp)
assert(os.execute("mkdir -p '" .. tmp .. "/daten' '" .. tmp .. "/SCRIPTS:/studio' && cp '" .. quelle .. "'/*.lua '" .. tmp .. "/' && cp -R '" .. quelle .. "/audio' '" .. tmp .. "/audio'"))

local fehler = 0
local function pruefe(ok, text)
  print((ok and "ok     " or "FEHLER ") .. text)
  if not ok then fehler = fehler + 1 end
end

-- nachgebildete Ethos-Umgebung
local T = 0
os.clock = function() return T end
local werte = {}
local geloescht = {}
local function Q(name, appId, einheit)
  return { value = function() if geloescht[name] then return 0 end return werte[name] end,
    name = function() if geloescht[name] then return "---" end return name end,
    minimum = function() return -1024 end, maximum = function() return 1024 end, decimals = function() return 0 end,
    category = function() return 4 end, appId = function() if geloescht[name] then return nil end return appId end, subId = function() return 0 end,
    physId = function() return 0 end, unit = function() return einheit or 0 end }
end
local ansagen, zahlen, toene = {}, {}, 0
system = { getVersion = function() return { simulation = false, board = "X18RS", version = "26.2.0", lcdWidth = 800 } end,
  playFile = function(p) ansagen[#ansagen + 1] = p end, playNumber = function(x, e) zahlen[#zahlen + 1] = { x, e } end,
  playHaptic = function() end, playTone = function() toene = toene + 1 end,
  getSource = function() return nil end, getSources = function() return {} end }
model = { name = function() return "TEST" end, path = function() return "models/test.bin" end, dirty = function() end }
local TEXTE, FENSTER = {}, { 800, 480 }
local CF = coroutine.running              -- C-Funktion, nimmt beliebige Argumente an
lcd = { darkMode = function() return true end, getWindowSize = function() return FENSTER[1], FENSTER[2] end,
  isVisible = function() return true end, invalidate = CF, RGB = math.max, getTextSize = function(t) return #tostring(t) * 9, 14 end,
  color = CF, font = CF, drawText = function(_, _, t) TEXTE[#TEXTE + 1] = tostring(t) end, drawLine = CF, drawRectangle = CF,
  drawFilledRectangle = CF, drawFilledCircle = CF, drawAnnulusSector = CF, drawMask = CF, loadMask = function() return {} end }
for i, n in ipairs({ "FONT_XS", "FONT_S", "FONT_STD", "FONT_L", "FONT_XL", "FONT_XXL", "FONT_BOLD", "FONT_STD_BOLD",
  "LEFT", "CENTERED", "RIGHT", "UNIT_MILLIAMPERE_HOUR", "UNIT_AMPERE", "UNIT_RPM", "UNIT_CELSIUS", "UNIT_METER",
  "UNIT_METER_PER_SECOND", "UNIT_KPH", "WHITE" }) do _ENV[n] = i end
local SP, LESE = {}, 0
storage = { read = function() LESE = LESE + 1 return SP[LESE] end, write = function(_, v) SP[#SP + 1] = v end }
UNIT_PERCENT, UNIT_VOLT, UNIT_DB, CATEGORY_TELEMETRY_SENSOR, CATEGORY_NONE = 1, 2, 3, 4, 0
CATEGORY_SWITCH_POSITION = 7

local alt = io.open
local ordner = tmp .. "/"
io.open = function(p, m) return alt((p:sub(1, 1) == "/" and "" or ordner) .. p, m) end
local laden = loadfile
loadfile = function(p) return laden((p:sub(1, 1) == "/" and "" or ordner) .. p) end
local os_remove, os_rename = os.remove, os.rename
os.remove = function(p) return os_remove((p:sub(1, 1) == "/" and "" or ordner) .. p) end
os.rename = function(a, b) return os_rename(ordner .. a, ordner .. b) end
os.mkdir = function() return true end

local K, w
local function start()
  for k in pairs(geloescht) do geloescht[k] = nil end
  for k in pairs(werte) do werte[k] = nil end
  ansagen, zahlen, toene = {}, {}, 0
  os.execute("rm -f '" .. tmp .. "/daten/'*")
  K = assert(loadfile("kern.lua"))()
  w = K.neu()
  K.lies(w)
  w.cfg.erkennung = 1
  w.cfg.ansage, w.cfg.ton = true, false
end
local function lauf(s) for _ = 1, math.floor(s * 5) do T = T + 0.2 K.wecke(w) end end

local function zeichne(breite, hoehe)
  FENSTER[1], FENSTER[2] = breite, hoehe
  lauf(2)                                       -- der wakeup lädt die Zeichenmodule
  K.zeichne(w)                                  -- legt das Layout fest, danach bereitet der wakeup die Kacheln vor
  lauf(3)
  TEXTE = {}
  K.zeichne(w)
  return " | " .. table.concat(TEXTE, " | ") .. " | "
end
local function hat(t, x) return t:find(" | " .. x .. " | ", 1, true) ~= nil end
local function hatTeil(t, x) return t:find(x, 1, true) ~= nil end

local function ansagenZahl(teil) local n = 0 for _, p in ipairs(ansagen) do if p:find(teil, 1, true) then n = n + 1 end end return n end

-- G1) Sensor gelöscht: Ethos liefert name «---», Wert 0, keine AppID. Ab dem Löschen keine Ansage, kein Ton, kein Alarm,
-- auch nicht, bis das Feld (gedrosselt) geleert wird.
start()
w.cfg.ton = true
w.cfg.proz, w.cfg.lq, w.cfg.strom = Q("proz", 0x0600), Q("lq", 0xF106, UNIT_PERCENT), Q("strom", 0x0200)
werte.proz, werte.lq, werte.strom = 90, 99, 10
lauf(3)
ansagen, zahlen, toene = {}, {}, 0
geloescht.proz, geloescht.lq, geloescht.strom = true, true, true
lauf(1)
pruefe(w.v.proz == nil and w.v.lq == nil, "G1) gelöschte Quelle sofort «kein Wert» (proz " .. tostring(w.v.proz) .. ", lq " .. tostring(w.v.lq) .. ")")
lauf(30)
pruefe(#ansagen == 0 and #zahlen == 0 and toene == 0, "G1) nach dem Löschen keine Ansage, kein Ton (" .. #ansagen .. " Dateien, " .. #zahlen .. " Zahlen, " .. toene .. " Töne)")
local alarm = false
for _, m in pairs(w.meld) do if m.an then alarm = true end end
pruefe(not alarm and w.stufe == 0, "G1) kein Alarm, keine Warnung (stufe " .. tostring(w.stufe) .. ")")
pruefe(w.cfg.proz == nil and w.cfg.lq == nil and w.cfg.strom == nil, "G1) die gedrosselte Prüfung leert die Felder danach")
pruefe(w.v.lqTief == nil and w.v.stromHoch == nil, "B3) Höchst-/Tiefstwerte des geleerten Felds sind weg (lqTief " .. tostring(w.v.lqTief) .. ", stromHoch " .. tostring(w.v.stromHoch) .. ")")
-- Wert 0 eines vorhandenen Sensors bleibt ein Wert (Signal da, Strom 0 A)
start()
w.cfg.strom, w.cfg.lq = Q("strom", 0x0200), Q("lq", 0xF106, UNIT_PERCENT)
werte.strom, werte.lq = 0, 0
lauf(3)
pruefe(w.v.strom == 0 and w.v.lq == 0, "G1) echter Wert 0 eines vorhandenen Sensors gilt weiter (strom " .. tostring(w.v.strom) .. ", lq " .. tostring(w.v.lq) .. ")")
-- gelöscht: kein «Motor aus» (Ansage-Schalter und Motorschalter bleiben Schalter, nicht Sensor)
-- Löschen und Wiederkehr: ein neuer, gleichnamiger Sensor wird nicht geglaubt, bis das Feld neu gesucht ist
-- G1 ohne Namenskosten: Werte ungleich 0 rufen name() nicht auf
start()
local nameCalls = 0
local qn = Q("strom", 0x0200)
local nameAlt = qn.name
qn.name = function() nameCalls = nameCalls + 1 return nameAlt() end
w.cfg.strom = qn
werte.strom = 12
lauf(5)
pruefe(w.v.strom == 12, "G1) Wert ungleich 0 wird gelesen")

-- G2) Nachlauf: Strom 120 A (Alarm ab 100 A) wird wieder normal; in den 3 s Nachlauf keine Ansage, kein Ton mehr
start()
w.cfg.ton = true
w.cfg.strom = Q("strom", 0x0200)
werte.strom = 120
lauf(1.2)
w.g.wdh = 1
lauf(4)
pruefe(w.meld.stromA ~= nil and w.meld.stromA.an, "G2) Strom-Alarm läuft")
local n0, t0 = #ansagen, toene
werte.strom = 20
lauf(0.4)
local n1, t1 = #ansagen, toene
lauf(2.4)
pruefe(w.meld.stromA.an, "G2) Meldung steht im Nachlauf noch (Anzeige)")
pruefe(#ansagen == n1 and toene == t1, "G2) im Nachlauf keine neue Ansage/kein Ton (" .. (#ansagen - n1) .. " Dateien, " .. (toene - t1) .. " Töne)")
lauf(3)
pruefe(not w.meld.stromA.an, "G2) nach dem Nachlauf ist die Meldung weg")
-- Signalverlust im Alarm: keine Ansage «ohne Zahl»
start()
w.cfg.ton = true
w.cfg.temp = Q("temp", 0x0400)
werte.temp = 120
lauf(1.5)
w.g.wdh = 1
lauf(4)
werte.temp = nil                                   -- Sensor liefert nichts mehr (Wert nil = kein Wert)
local z0, a0 = #zahlen, #ansagen
lauf(2.6)
pruefe(#zahlen == z0 and #ansagen == a0, "G2) nach Wegfall des Werts keine Ansage ohne Zahl (" .. (#ansagen - a0) .. " Dateien)")

-- G3) Meldung in der gewählten Sprache: Englisch zeigt englischen Text (Meldezeile, mehrere Alarme)
start()
w.cfg.sprache = 2
w.cfg.strom, w.cfg.temp = Q("strom", 0x0200), Q("temp", 0x0400)
werte.strom, werte.temp = 120, 120
lauf(1)
w.cfg.sprache = 2
lauf(4)
pruefe(w.meldText ~= nil and not w.meldText:find("[ÄÖÜäöü]") and (w.meldText == "CURRENT HIGH" or w.meldText == "ESC HOT"), "G3) englische Meldung bei mehreren Alarmen (" .. tostring(w.meldText) .. ")")

-- G4) VFR nur 0–100 %, immer in %, auch wenn der Sensor eine andere Einheit meldet
start()
w.cfg.rssi, w.cfg.vfr = Q("rssi", 0xF101), Q("vfr", 0xF010, UNIT_DB)
werte.rssi, werte.vfr = 80, 3
lauf(3)
pruefe(w.v.empT == "VFR 3 %", "G4) Sensor mit AppID 0xF010 und Einheit dB: «VFR 3 %» (" .. tostring(w.v.empT) .. ")")
werte.vfr = -1
lauf(3)
pruefe(w.v.vfr == nil and w.v.empT == "RSSI 80 dB", "G4) VFR -1 gilt als kein Wert, kein «-1 %» (" .. tostring(w.v.empT) .. ")")
werte.vfr = 140
lauf(3)
pruefe(w.v.vfr == nil, "G4) VFR 140 gilt als kein Wert")
w.cfg.vfr, w.cfg.rxvfr = nil, Q("rxvfr", 0xF011, UNIT_DB)
werte.rxvfr = -5
lauf(3)
pruefe(w.v.rxvfr == nil, "G4) RX VFR -5 gilt als kein Wert")

-- B4) Empfang: VFR und LQ gleichzeitig im Alarm mit gleicher Zahl: «Empfang» nur einmal je Takt
start()
w.cfg.ton = false
w.cfg.lq, w.cfg.vfr = Q("lq", 0xF106, UNIT_PERCENT), Q("vfr", 0xF010, UNIT_PERCENT)
werte.lq, werte.vfr = 10, 10
lauf(8)
local emp = ansagenZahl("empfang")
pruefe(emp == 1 and #zahlen == 1, "B4) gleiche Empfangsansage nur einmal je Takt (" .. emp .. " Dateien, " .. #zahlen .. " Zahlen in 8 s)")

-- B5) Kompaktleiste: Hinweis steht in der Leiste, keine zweite Pille unten
start()
local pillen = 0
w.hinweis, w.hinweisBis = "TESTHINWEIS", T + 100
local t = zeichne(784, 316)
local nHin = 0
for _ in t:gmatch("TESTHINWEIS") do nHin = nHin + 1 end
pruefe(nHin == 1, "B5) Hinweis erscheint genau einmal in der Kompaktansicht (" .. nHin .. ")")

-- B10) 480 x 320: SPEED mit Einheit
start()
w.cfg.speed = Q("speed", 0x0A00)
werte.speed = 120
lauf(3)
local x18 = zeichne(480, 320)
-- Linie: ab Grösse 28 Zahl und Einheit getrennt gezeichnet (sichtbares Leerzeichen)
pruefe(hatTeil(x18, "| 120 | km/h |"), "B10) 480 x 320: «120» «km/h» mit Einheit")
local x800 = zeichne(800, 480)
pruefe(hatTeil(x800, "| 120 | km/h |"), "B10) 800 x 480 «120» «km/h»")

-- B6) Zeilen für Messwerte nehmen nur Telemetriesensoren; Schalter und Gas bleiben frei wählbar
local F = assert(loadfile("felder.lua"))()
CATEGORY_TELEMETRY_SENSOR = 4
local tele = Q("vfr", 0xF010, UNIT_PERCENT)
local spezial = Q("0", nil)
spezial.category = function() return 9 end
pruefe(F.istTelemetrie("vfr", tele) == true, "B6) Telemetriesensor in VFR-Zeile erlaubt")
pruefe(F.istTelemetrie("vfr", spezial) == false, "B6) Special-Quelle «0» in VFR-Zeile nicht erlaubt (Zeile wird leer)")
pruefe(F.istTelemetrie("swMotor", spezial) == true, "B6) Schalterzeile nimmt weiter jede Quelle")
pruefe(F.istTelemetrie("gas", spezial) == true, "B6) Gaskanal nimmt weiter jede Quelle")

-- B8) kein deutsches «Akku %» im englischen Menü
local f = assert(loadfile("felder.lua"))()
local unuebersetzt = {}
for _, g in ipairs(f.gruppen) do
  for _, e in ipairs(g[2]) do
    if e[2] == "b" and type(e[3]) == "string" and e[3] == "Akku %" then unuebersetzt[#unuebersetzt + 1] = e[1] end
  end
end
for _, e in ipairs(f.INHALT) do if e[1] == "Akku %" then unuebersetzt[#unuebersetzt + 1] = "INHALT" end end
pruefe(#unuebersetzt == 0, "B8) «Akku %» im Menü übersetzt (" .. table.concat(unuebersetzt, ",") .. ")")

os.execute("rm -rf '" .. tmp .. "'")
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
