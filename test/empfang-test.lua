-- Electric: Empfang (Entscheide des Besitzers 10.12.2026): VFR in % hat Vorrang, ohne VFR RSSI in dB, überall gleich
-- beschriftet (Kachel, Kompaktleiste, Kopfleiste), Alarm und Ansage mit derselben Grenze wie die rote Farbe,
-- Hintergrundsuche ersetzt nie eine belegte Quelle (nur Einrichten und «Suchen» nehmen VFR statt RSSI; Merker, ab FORMAT 5 in der Datei),
-- gelöschter Telemetriesensor leert das Feld, Telemetrieverlust nie.
-- Aufruf aus dem Repo-Ordner:  lua test/empfang-test.lua   (Lua 5.4)
-- Läuft in einer Kopie von src/electric in einem temporären Ordner, schreibt nichts ins Repo.
local quelle = arg[0]:gsub("test/empfang%-test%.lua$", "") .. "src/electric"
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
local function Q(name, appId, einheit)
  return { value = function() return werte[name] end, name = function() return name end,
    minimum = function() return -1024 end, maximum = function() return 1024 end, decimals = function() return 0 end,
    category = function() return 4 end, appId = function() return appId end, subId = function() return 0 end,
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
  os.execute("rm -f '" .. tmp .. "/daten/'*")
  K = assert(loadfile("kern.lua"))()
  w = K.neu()
  K.lies(w)
  w.cfg.erkennung = 1
  w.cfg.ansage, w.cfg.ton = true, false
end
local function lauf(s) for _ = 1, math.floor(s * 5) do T = T + 0.2 K.wecke(w) end end
local function alarmAn() local m = w.meld.rxvfrA return m ~= nil and m.an == true end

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

-- a) VFR 0xF010 allein unter der Alarmgrenze 50: Farbe rot UND Alarm mit Ansage (Grenze für beides gleich)
start()
w.cfg.rssi, w.cfg.vfr = Q("rssi", 0xF101), Q("vfr", 0xF010, UNIT_PERCENT)
werte.rssi, werte.vfr = 80, 90
lauf(2)
ansagen, zahlen = {}, {}
werte.vfr = 40                                  -- Ethos liefert schon 100 minus Rohwert
lauf(12)
pruefe(w.v.vfr == 40, "a) Anzeige VFR 40 % (v.vfr = " .. tostring(w.v.vfr) .. ")")
pruefe(w.st.rxvfr == 2 and alarmAn(), "a) rot gezeichnet = Alarm aktiv (st = " .. tostring(w.st.rxvfr) .. ")")
pruefe(#ansagen >= 1 and #zahlen >= 1 and zahlen[1][1] == 40 and zahlen[1][2] == UNIT_PERCENT,
  "a) Ansage kommt: " .. #ansagen .. " Datei(en), Zahl " .. tostring(zahlen[1] and zahlen[1][1]) .. " Einheit " .. tostring(zahlen[1] and zahlen[1][2]))
pruefe(w.meldText ~= nil and w.alarmGrund ~= nil, "a) Alarmgrund steht in der Meldezeile (" .. tostring(w.meldText) .. ")")

-- b) nur RX VFR (0xF011) unter der Warngrenze 70 (Alarm 50): Warnung kommt, die RSSI-Warnung schweigt
start()
w.cfg.rssi, w.cfg.rxvfr = Q("rssi", 0xF101), Q("rxvfr", 0xF011, UNIT_PERCENT)
werte.rssi, werte.rxvfr = 30, 60                -- RSSI 30 dB wäre unter der RSSI-Alarmgrenze 40
lauf(12)
pruefe(w.v.vfr == 60 and w.v.empT == "VFR 60 %", "b) Anzeige «VFR 60 %» (" .. tostring(w.v.empT) .. ")")
pruefe(w.st.rssi == nil and w.st.rxvfr == 1, "b) mit VFR gelten die VFR-Grenzen, nicht die RSSI-Grenzen (st.rssi " .. tostring(w.st.rssi) .. ", st.rxvfr " .. tostring(w.st.rxvfr) .. ")")

-- c) Vorrang: 0xF010 vor 0xF011
start()
w.cfg.vfr, w.cfg.rxvfr = Q("vfr", 0xF010, UNIT_PERCENT), Q("rxvfr", 0xF011, UNIT_PERCENT)
werte.vfr, werte.rxvfr = 95, 70
lauf(3)
pruefe(w.v.vfr == 95, "c) VFR 0xF010 hat Vorrang vor RX VFR 0xF011 (" .. tostring(w.v.vfr) .. ")")

-- d) Anzeige überall gleich beschriftet: mit VFR «VFR 97 %», ohne VFR «RSSI 80 dB»
start()
w.cfg.rssi, w.cfg.vfr = Q("rssi", 0xF101), Q("vfr", 0xF010, UNIT_PERCENT)
werte.rssi, werte.vfr = 80, 97
lauf(3)
local voll, kompakt = zeichne(800, 480), zeichne(784, 316)
-- Linie (20.12.2026): Kachel EMPFANG mit «97 %» gross und der Art «VFR» in der Zusatzzeile, wie der Kopf «VFR» «97 %».
-- Die Bänder und das RSSI daneben stehen auf Seite 2 Elektrik, nicht mehr in der Kachel.
local function anzahl(l, t)
  local n, i = 0, 1
  while true do
    local a, e = l:find(" | " .. t .. " | ", i, true)
    if not a then return n end
    n, i = n + 1, e - 2
  end
end
-- ab Grösse 28 zeichnet Z.wert Zahl und Einheit getrennt (sichtbares Leerzeichen): Kachel «97» «%»
pruefe(hat(voll, "97 %") and hatTeil(voll, " | 97 | % | ") and anzahl(voll, "VFR") >= 2, "d) Vollbild mit VFR: Kachel «97» «%» mit Zusatz «VFR», Kopf «VFR» «97 %»")
pruefe(not hatTeil(voll, "  "), "d) Vollbild: nirgends zwei Leerzeichen vor der Einheit")
pruefe(hat(kompakt, "VFR 97 %"), "d) Kompakt mit VFR: Leiste «VFR 97 %»")
werte.vfr = nil
w.cfg.vfr = nil
lauf(3)
voll, kompakt = zeichne(800, 480), zeichne(784, 316)
pruefe(w.v.empT == "RSSI 80 dB", "d) ohne VFR: «RSSI 80 dB» (" .. tostring(w.v.empT) .. ")")
pruefe(hat(voll, "80 dB") and hatTeil(voll, " | 80 | dB | ") and anzahl(voll, "RSSI") >= 2, "d) Vollbild ohne VFR: Kachel «80 dB» mit Zusatz «RSSI», Kopf «RSSI» «80 dB» (nicht «80 %»)")
pruefe(hat(kompakt, "RSSI 80 dB"), "d) Kompakt ohne VFR: Leiste «RSSI 80 dB»")
pruefe(not hatTeil(voll, "80 %") and not hatTeil(kompakt, "80 %"), "d) RSSI erscheint nirgends als Prozent")
w.v.dbm = nil
-- dBm-Sensor (ELRS, negativ): Einheit dBm
werte.rssi = -85
lauf(3)
pruefe(w.v.empT == "RSSI -85 dBm", "d) dBm-Sensor: «RSSI -85 dBm» (" .. tostring(w.v.empT) .. ")")
-- Kopffeld «RSSI» (Code 2) zeigt immer dB
w.cfg.kf1 = 2
werte.rssi = 80
lauf(3)
voll = zeichne(800, 480)
pruefe(hat(voll, "80 dB") and hat(voll, "RSSI"), "d) Kopffeld RSSI: «RSSI» «80 dB»")

-- e) automatische Suche: nur RSSI da -> Merker, Suche bleibt offen; später VFR -> VFR wird eingetragen
local SENS = {}
local function Sensor(name, appId, wert, einheit)
  local t = { value = function() return wert end, name = function() return name end, appId = function() return appId end,
    subId = function() return 0 end, physId = function() return 0 end, unit = function() return einheit or 0 end,
    category = function() return CATEGORY_TELEMETRY_SENSOR end, minimum = function() return 0 end, maximum = function() return 100 end,
    decimals = function() return 0 end }
  return t
end
system.getSources = function() return SENS end
start()
w.cfg.erkennung = 1
SENS = { Sensor("RSSI", 0xF101, 80) }
w.cfg.rssi = nil
werte.rssi, werte.vfr = nil, nil
w.v.tele = true
-- Telemetrie gilt als aktiv, solange die Quelle Werte liefert: eine Quelle mit Wert im Widget
w.cfg.uGes = Q("u", 0x0210)
werte.u = 12
lauf(30)
pruefe(w.cfg.rssi ~= nil and w.cfg.vfr == nil, "e) Suche trägt RSSI ein, VFR fehlt noch")
pruefe(w.rssiAuto == 1 and w.autoOffen == false, "e) Merker «RSSI von der Suche» gesetzt, keine Hintergrundsuche nach VFR (Merker " .. tostring(w.rssiAuto) .. ", offen " .. tostring(w.autoOffen) .. ")")
SENS = { Sensor("RSSI", 0xF101, 80), Sensor("VFR", 0xF010, 97, UNIT_PERCENT) }
lauf(80)
pruefe(w.cfg.vfr == nil and w.cfg.rssi ~= nil, "e) später erscheint VFR: die Hintergrundsuche lässt das Feld RSSI (Korrektur 3: im Betrieb wechselt die Quelle nie)")
pruefe(w.autoOffen == false and w.rssiAuto == 1, "e) keine Hintergrundsuche mehr, Merker bleibt für «Suchen» (Merker " .. tostring(w.rssiAuto) .. ")")
-- e2) «Suchen» (Menü): jetzt wird VFR eingetragen, der Merker fällt weg
w.suche, w.suchJob = "menue", nil
lauf(40)
pruefe(w.cfg.vfr ~= nil and (w.rssiAuto or 0) == 0, "e2) «Suchen» nimmt VFR statt des von der Suche gesetzten RSSI (Merker " .. tostring(w.rssiAuto) .. ")")
pruefe(w.v.empT == "VFR 97 %", "e2) Anzeige «VFR 97 %» (" .. tostring(w.v.empT) .. ")")

-- e3) beim Einrichten: RSSI und VFR gleichzeitig da -> beide eingetragen (VFR gilt)
start()
w.cfg.erkennung = 1
SENS = { Sensor("RSSI", 0xF101, 80), Sensor("VFR", 0xF010, 97, UNIT_PERCENT) }
w.cfg.uGes = Q("u", 0x0210)
werte.u = 12
lauf(30)
pruefe(w.cfg.rssi ~= nil and w.cfg.vfr ~= nil, "e3) Einrichten: RSSI und VFR gleich bei der ersten Suche eingetragen")
-- e3b) Nachprüfung 11.12.: VFR wird danach in Ethos gelöscht -> Feld leer, RSSI bleibt; «Suchen» trägt VFR wieder ein
do
  local vfrQ = w.cfg.vfr
  vfrQ.name = function() return "---" end
  vfrQ.appId = function() return nil end
  vfrQ.value = function() return 0 end
  SENS = { Sensor("RSSI", 0xF101, 80) }
  lauf(40)
  pruefe(w.cfg.vfr == nil and w.cfg.rssi ~= nil, "e3b) gelöschter VFR: Feld leer, RSSI bleibt")
  pruefe((w.rssiAuto or 0) & 1 ~= 0, "e3b) Merker gesetzt, damit «Suchen» VFR wieder eintragen darf (Merker " .. tostring(w.rssiAuto) .. ")")
  SENS = { Sensor("RSSI", 0xF101, 80), Sensor("VFR", 0xF010, 96, UNIT_PERCENT) }
  lauf(60)
  pruefe(w.cfg.vfr == nil, "e3b) Hintergrundsuche trägt VFR im Betrieb nicht ein")
  w.suche, w.suchJob = "menue", nil
  lauf(40)
  pruefe(w.cfg.vfr ~= nil and (w.rssiAuto or 0) == 0, "e3b) «Suchen» trägt VFR wieder ein, Merker weg (Merker " .. tostring(w.rssiAuto) .. ")")
  pruefe(w.v.empT == "VFR 96 %", "e3b) Anzeige «VFR 96 %» (" .. tostring(w.v.empT) .. ")")
end

-- e4) Hintergrundsuche füllt leere Felder weiter (Spannung kommt später), nimmt aber kein VFR neben belegtes RSSI
start()
w.cfg.erkennung = 1
SENS = { Sensor("RSSI", 0xF101, 80) }
w.cfg.rssi = SENS[1]
w.rssiAuto = 1
w.cfg.uGes = Q("u", 0x0210)
werte.u = 12
SENS = { Sensor("RSSI", 0xF101, 80), Sensor("VFR", 0xF010, 97, UNIT_PERCENT), Sensor("RxBt", 0x0219, 5, UNIT_VOLT) }
w.autoOffen = true
lauf(60)
pruefe(w.cfg.vfr == nil and w.cfg.rxvfr == nil, "e4) Hintergrundsuche (Feld RSSI mit Merker): VFR wird nicht eingetragen")
-- Gegenprobe der Vorgabe 2 weiter unten (Löschen)

-- f) von Hand gewählt: Merker weg, Suche endet, die Wahl bleibt
start()
w.cfg.erkennung = 1
SENS = { Sensor("RSSI", 0xF101, 80) }
w.cfg.uGes = Q("u", 0x0210)
werte.u = 12
lauf(30)
pruefe(w.rssiAuto == 1, "f) Ausgangslage: Merker gesetzt")
local SET = {}
local OBJ = setmetatable({}, { __index = function() return CF end })
form = setmetatable({ addLine = function(t) return t end,
  addSourceField = function(zeile, _, _, set) SET[zeile] = set return OBJ end },
  { __index = function() return function() return OBJ end end })
K.menue(w)
local handQ = Q("hand", 0xF101)
assert(SET["VFR 2.4"], "Menüzeile «VFR 2.4» nicht gefunden")
SET["VFR 2.4"](nil)                             -- von Hand auf «keine» gestellt
pruefe((w.rssiAuto or 0) == 0, "f) Wahl von Hand löscht den Merker (" .. tostring(w.rssiAuto) .. ")")
lauf(60)
pruefe(w.autoOffen == false and w.cfg.vfr == nil, "f) Suche endet, die Wahl «keine» bleibt (kein VFR eingetragen)")
-- f2) Wahl von Hand RSSI bleibt auch bei «Suchen», selbst wenn VFR da ist
start()
w.cfg.erkennung = 1
w.cfg.uGes = Q("u", 0x0210)
werte.u = 12
SENS = { Sensor("RSSI", 0xF101, 80), Sensor("VFR", 0xF010, 97, UNIT_PERCENT) }
w.cfg.rssi = SENS[1]                            -- von Hand gewählt: kein Merker
w.rssiAuto, w.autoOffen = 0, false
w.suche, w.suchJob = "menue", nil
lauf(40)
pruefe(w.cfg.rssi ~= nil and w.cfg.vfr == nil, "f2) von Hand gewähltes RSSI bleibt bei «Suchen», VFR wird nicht daneben gesetzt")

-- g) Speichern und Laden: Merker überlebt (ab FORMAT 5 in der Datei; Ethos speichert das Modell, K.schreibe)
start()
w.rssiAuto = 1
w.dateiOffen = true                             -- so setzen es Suche und Kern, wenn sich der Merker ändert
SP, LESE = {}, 0
local F = assert(loadfile("felder.lua"))()
K.schreibe(w)
LESE = 0
local w2 = K.neu()
K.lies(w2)
pruefe(w2.rssiAuto == 1 and F.FORMAT == 5, "g) Merker wird gespeichert und gelesen (FORMAT " .. tostring(F.FORMAT) .. ", Merker " .. tostring(w2.rssiAuto) .. ")")
pruefe(w2.autoOffen == false, "g) nach dem Laden keine Hintergrundsuche nach VFR")


-- h) Vorgabe 2: gelöschter Telemetriesensor (Quelle meldet «---») -> Feld leer, Merker weg, Schalter bleiben
SENS = {}
start()
w.cfg.erkennung = 1
local gel = { name = "Spannung" }
-- wie Ethos 26.2.0 nach dem Löschen (gemessen): name «---», appId nil, Kategorie 0 (keine)
local function QG(n) local q = Q(n, 0x0210) q.name = function() return gel[n] or n end
  q.appId = function() if gel[n] == "---" then return nil end return 0x0210 end
  q.category = function() if gel[n] == "---" then return 0 end return 4 end
  return q end
w.cfg.uGes, w.cfg.rssi = QG("uGes"), QG("rssi")
w.cfg.swMotor = { name = function() return "---" end, category = function() return 7 end, value = function() return 0 end }
w.rssiAuto = 1
werte.uGes, werte.rssi = 12, 80
lauf(10)
pruefe(w.cfg.uGes ~= nil and w.cfg.rssi ~= nil, "h) vorhandene Sensoren bleiben")
gel.uGes, gel.rssi = "---", "---"
lauf(40)
pruefe(w.cfg.uGes == nil and w.cfg.rssi == nil, "h) gelöschter Sensor: Felder leer (uGes " .. tostring(w.cfg.uGes) .. ", rssi " .. tostring(w.cfg.rssi) .. ")")
pruefe((w.rssiAuto or 0) == 0, "h) Merker «RSSI von der Suche» gelöscht")
pruefe(w.cfg.swMotor ~= nil, "h) Schalter bleibt (auch mit Name «---»: nur Telemetriesensoren)")
local ok = pcall(K.zeichne, w)
pruefe(ok, "h) Zeichnen mit leeren Feldern ohne Fehler")

-- i) Telemetrieverlust im Flug (Sensor da, keine Daten, Name bleibt) leert nie ein Feld
SENS = {}
start()
w.cfg.erkennung = 1
w.cfg.uGes, w.cfg.rssi, w.cfg.vfr = Q("uGes", 0x0210), Q("rssi", 0xF101), Q("vfr", 0xF010, UNIT_PERCENT)
werte.uGes, werte.rssi, werte.vfr = 12, 80, 97
lauf(5)
werte.uGes, werte.rssi, werte.vfr = nil, nil, nil
lauf(120)
pruefe(w.cfg.uGes ~= nil and w.cfg.rssi ~= nil and w.cfg.vfr ~= nil, "i) Telemetrieverlust (Name bleibt) leert kein Feld, 120 s lang")

os.execute("rm -rf '" .. tmp .. "'")
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
