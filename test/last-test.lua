-- Lasttest (Pflicht seit 0.12.3, Bauweise Glider 0.9.2): volle Flugliste (F.MAX_FLUEGE Flüge, alle Werte) und alle
-- Einstellungen. Misst die Befehle jedes Aufrufs, der die Liste liest, schreibt oder zeichnet (read, Häppchen im
-- wakeup, Schreibschritte im wakeup, write, configure, paint der Seite Flugliste), und endet mit Exit-Code 1,
-- wenn ein Aufruf 10'000 Befehle erreicht (einheitliche Grenze für alle Aufrufe, Entscheid des Users 30.11.2026).
-- Gezählt werden nur Befehle aus den Lua-Dateien des Widgets (debug.sethook, wie Glider).
-- Aufruf im Skriptordner: cd src/electric && lua ../../test/last-test.lua
local GRENZE = 10000
local HAPPEN = 5          -- wie FLUG_HAPPEN in kern.lua
local TMP = os.tmpname()
os.remove(TMP)
os.execute('mkdir -p "' .. TMP .. '/daten"')
local function nichts() end
local HOEHE = { 12, 14, 16, 20, 26, 34, 46 }
FONT_XXS, FONT_XS, FONT_S, FONT_STD, FONT_L, FONT_XL, FONT_XXL = 1, 2, 3, 4, 5, 6, 7
FONT_BOLD = 0
local schrift = 4
lcd = setmetatable({
  RGB = function(r, g, b) return r * 65536 + g * 256 + b end,
  font = function(f) schrift = f end,
  getTextSize = function(t) return #tostring(t) * (HOEHE[schrift] or 20) * 0.55, HOEHE[schrift] or 20 end,
  darkMode = function() return true end,
}, { __index = function() return nichts end })
CENTERED, LEFT, RIGHT = 1, 0, 2
CATEGORY_NONE = 0
model = { name = function() return "Last" end, path = function() return TMP .. "/Last.bin" end }
-- getSource liefert für die Kanal-/Schalterzeilen der Datei (FORMAT 5) eine Quelle: schlimmster Fall beim Lesen
system = { getSource = function() return { value = function() return 1 end, name = function() return "SF" end,
  category = function() return 10 end, member = function() return 15 end, options = function() return 0 end } end,
  getSources = function() return {} end, getVersion = function() return {} end }
os.mkdir = function() return true end
-- Ethos-Menü (configure): jedes Feld nimmt alles an
local function feld() return setmetatable({}, { __index = function() return nichts end }) end
form = setmetatable({}, { __index = function() return feld end })

local F = assert(loadfile("felder.lua"))()
-- Datei in daten/ unter dem Modellpfad: M.datei() baut "daten/<name>.txt" relativ; darum im TMP arbeiten
local ALT = F.datei
F.datei = function() return TMP .. "/daten/Last.txt" end
local N = F.MAX_FLUEGE

local fehler = 0
local function zaehle(name, grenze, f, ...)
  local n = 0
  debug.sethook(function()
    local i = debug.getinfo(2, "S")
    if i and i.source and i.source:sub(1, 1) == "@" and not i.source:find("last%-test") then n = n + 1 end
  end, "", 1)
  local r = table.pack(pcall(f, ...))
  debug.sethook()
  if not r[1] then print("FEHLER  " .. name .. ": " .. tostring(r[2])) fehler = fehler + 1 end
  local ok = n < grenze
  if not ok then fehler = fehler + 1 end
  print(string.format("%-7s %-46s %6d Befehle (Ziel < %d)", ok and "ok" or "FEHLER", name, n, grenze))
  return table.unpack(r, 2, r.n)
end

-- Quelle wie Ethos (für den Widget-Speicher)
local function quelle(i) return { value = function() return i end, name = function() return "Q" .. i end, category = function() return 1 end,
  member = function() return i end, options = function() return 0 end } end
-- Ausgangsdatei: alle Einstellungen (Quellen gesetzt, Texte eigen), Zähler, volle Flugliste, offener Flug
local w = { name = "Last", cfg = F.standard(), dauer = {}, liste = {}, lay = "SD:/scripts/studio/Last.electric.lua" }
for i, name in ipairs(F.ALT) do w.cfg[name] = quelle(i) end   -- alle Quellen (Sensoren, Kanal, Schalter)
for _, name in ipairs(F.folge) do
  local f = F.feld(name)
  if f and f[2] == "t" then w.cfg[name] = "Eigener Text " .. name end
end
for _, k in ipairs({ "fluege", "mahNull", "phasen", "mnr", "zyklen", "zeit" }) do w.dauer[k] = 1234.5 end
for i = 1, N do
  w.liste[i] = { 100 + i, 612, 2345, 52.4, 87, 1932, 71, 3.71, 412, 123, 23 }
end
w.akt = { 100 + N + 1, 100, 200, 4.4, 50, 900, 40, 3.9, 120, 60, 80 }
assert(F.schreibeText(F.zeilen(w)), "Ausgangsdatei nicht geschrieben")
-- Widget-Speicher im Arbeitsspeicher (nach Reihenfolge wie Ethos)
local SP, LESE = {}, 0
storage = { write = function(_, v) SP[#SP + 1] = v end, read = function() LESE = LESE + 1 return SP[LESE] end }
F.schreibe(w)

-- 1 Lesen (Modellwahl / Menü zu): Einstellungen und Zähler, Flüge nur als Rohtext
local r = { name = "Last", cfg = F.standard() }
LESE = 0
zaehle("read (F.lies)", GRENZE, F.lies, r)
assert(#(r.listeRoh or {}) == N, "Rohliste nicht " .. N)
assert(r.cfg[F.ALT[1]] ~= nil and r.cfg.swMotor ~= nil and r.offen and r.offen[1] == 100 + N + 1, "Einstellungen oder offener Flug fehlen")
-- 2 configure (kann sofort nach read kommen, Liste noch als Rohtext)
r.T = assert(loadfile("texte.lua"))()(1)
r.studioListe = function() return {} end
local MENUE = assert(loadfile("menue.lua"))()
zaehle("configure (menue.lua)", GRENZE, MENUE, r, F, nichts, nichts, nichts)
-- schlimmster Fall wie K.menue: felder.lua und menue.lua laden, 12 Studio-Dateien, gewählte Datei fehlt, zu jedem
-- Zuordnungsfeld ein Suchhinweis
local LISTE = {}
for i = 1, 12 do LISTE[i] = { "SD:/scripts/studio/Modell" .. i .. ".electric.lua", "Modell" .. i, "v1" } end
r.studioListe = function() return LISTE end
r.studioZustand, r.studioFehler, r.lay = "geladen", 3, "SD:/scripts/studio/weg.electric.lua"
r.suchHinweis = {}
for _, f in ipairs(F.gruppen[1][2]) do   -- 0.14.0: Menütext (5.) wie von suche.lua
  r.suchHinweis[f[1]] = { 3, "Sensor", 0x10, 0x0210, "3 Sensoren passen, gewählt: Sensor P10/0210" }
end
zaehle("configure mit Laden (schlimmster Fall)", GRENZE, function()
  local F2 = assert(loadfile("felder.lua"))()
  F2.datei = F.datei
  assert(loadfile("menue.lua"))()(r, F2, nichts, nichts, nichts)
end)
-- 0.13.0: dasselbe mit voller Studio-Liste (30.11.2026): 40 Einträge, wie sie kern.lua (studioListeSchritt) im wakeup
-- sammelt; configure durchsucht die Ordner nicht mehr selbst
local VOLL = {}
for i = 1, 40 do   -- 0.14.0: Anzeigetext (4.) wie von studioListeSchritt im wakeup
  local n = "Modell mit langem Namen " .. i .. ".electric.lua"
  VOLL[i] = { "SD:/scripts/studio/" .. n, n, "SD", n .. " (SD)" }
end
r.studioListe = function() return VOLL end
zaehle("configure mit Laden + Studio-Liste (40)", GRENZE, function()
  local F2 = assert(loadfile("felder.lua"))()
  F2.datei = F.datei
  assert(loadfile("menue.lua"))()(r, F2, nichts, nichts, nichts)
end)
r.studioListe = function() return LISTE end
r.suchHinweis, r.lay = nil, nil
-- 3 Häppchen je wakeup
local schritte = 0
repeat
  schritte = schritte + 1
  local fertig = zaehle("Flüge zerlegen, Häppchen " .. schritte, GRENZE, F.flugHappen, r, HAPPEN)
until fertig or schritte > 20
assert(#r.liste == N and r.listeRoh == nil, "Flugliste nach dem Zerlegen nicht vollständig")
assert(r.liste[N][3] == 2345 and r.liste[N][1] == 100 + N, "Werte fehlen")
-- 4 Schreiben in Schritten wie der Kern (schreibeDatei), ein neuer Flug ohne gemerkten Text, offener Flug
r.akt = r.offen
table.remove(r.liste, 1)
r.liste[N] = { 999, 1, 2, 3.5, 4, 5, 6, 3.33, 7, 8, 9 }
local z = zaehle("schreiben Schritt 2 (Einstellungen 1/3)", GRENZE, F.zeilen, r, 1)
zaehle("schreiben Schritt 3 (Einstellungen 2/3)", GRENZE, F.zeilen, r, 2, z)
zaehle("schreiben Schritt 4 (Einstellungen 3/3)", GRENZE, F.zeilen, r, 5, z)
local text = zaehle("schreiben Schritt 5 (Zähler + " .. N .. " Flüge)", GRENZE, F.zeilen, r, 3, z)
local ok = zaehle("schreiben Schritt 6 (Datei sicher)", GRENZE, F.schreibeText, text)
assert(ok, "sicheres Speichern fehlgeschlagen")
-- 5 Ethos speichert das Modell (write): nur der Widget-Speicher (K.schreibe); zur Sicherheit auch alles in einem
SP = {}
zaehle("write (F.schreibe, Speicher)", GRENZE, F.schreibe, r)
zaehle("Datei in einem Aufruf (F.schreibeDatei)", GRENZE, F.schreibeDatei, r)
-- K.schreibe bei offenem Schreiben: Speicher und Datei im selben Aufruf
zaehle("write mit offener Datei (K.schreibe)", GRENZE, function() SP = {}; F.schreibe(r); F.schreibeDatei(r) end)
-- 6 Rundlauf: wieder lesen, alles gleich
local r2 = { name = "Last", cfg = F.standard() }
LESE = 0
F.lies(r2)
repeat until F.flugHappen(r2, N)
assert(#r2.liste == N and r2.liste[N][1] == 999 and r2.liste[1][3] == 2345, "Rundlauf: Liste anders")
assert(r2.offen and r2.offen[1] == 100 + N + 1, "Rundlauf: offener Flug fehlt")
for _, name in ipairs(F.folge) do
  local f = F.feld(name)
  if f and f[2] ~= "q" and r2.cfg[name] ~= r.cfg[name] then error("Rundlauf: Einstellung " .. name .. " anders") end
end
local a = io.open(TMP .. "/daten/Last.txt.neu", "r")
assert(a == nil, ".neu bleibt liegen")
-- 7 paint der Seite 3 Flüge mit voller Liste und offenem Flug (Vollbild 800 x 480, beide Designs)
local Z = assert(loadfile("zeichnen.lua"))()
Z.LEER_VOLL = { { 3.3, 4.2 }, { 3.3, 4.35 }, { 2.8, 3.6 }, { 2.8, 4.2 }, { 1.0, 1.4 } }
local S3 = assert(loadfile("seite3.lua"))()
r.wahl, r.oben, r.ziele = r.liste[N][1], 0, {}
for _, hell in ipairs({ false, true }) do
  Z.design(hell)
  local L = Z.layout(800, 480)
  zaehle("paint Seite 3 Flüge " .. (hell and "hell" or "dunkel"), GRENZE, S3.zeichne, r, L, Z)
end
-- 8 Seite 2 Elektrik im schlimmsten Fall: 14 Zellen Antrieb, Akku 2 als eigener Akku mit 14 Zellen, BEC 1 und 2,
-- alle Empfangssensoren (RX VFR, VFR und RSSI je Band), alle Werte gesetzt (Linie, 20.12.2026)
local S2 = assert(loadfile("seite2.lua"))()
local q = {}
r.cfg.zellen, r.cfg.zellen2, r.cfg.z2modus, r.cfg.bec, r.cfg.bec2 = q, q, 2, q, q
r.cfg.rxvfr, r.cfg.vfr, r.cfg.vfr2, r.cfg.rssi, r.cfg.rssi2 = q, q, q, q, q
r.zn, r.zn2 = {}, {}
for i = 1, 14 do r.zn[i], r.zn2[i] = 3.6 + i * 0.03, 3.5 + i * 0.03 end
r.v = r.v or {}
local v = r.v
v.zFall, v.zellen, v.uGes, v.zDiff, v.zelleTief, v.proz = 2, 14, 52.3, 0.39, 3.61, 62
v.u2, v.zellen2, v.proz2, v.zelle2 = 51.1, 14, 58, 3.53
v.bec, v.bec2, v.becTief = 8.2, 8.1, 7.9
v.rxvfr, v.vfr24, v.vfr900, v.rssi24, v.rssi900, v.rssi, v.zweiBand, v.rssiTief = 97, 96, 88, 78, 61, 78, true, 55
r.st = { akku = 0, zelle = 1, diff = 0, akku2 = 0, zelle2 = 2, bec = 0, bec2 = 0, rxvfr = 0, vfr24 = 0, vfr900 = 1,
  rssi24 = 0, rssi900 = 0 }
r.g = r.g or {}
r.g.zelleW, r.g.zelleA, r.g.zelle2W, r.g.zelle2A = 3.7, 3.5, 3.7, 3.5
for _, f in ipairs({ { 800, 480 }, { 784, 316 }, { 480, 272 } }) do
  for _, hell in ipairs({ false, true }) do
    Z.design(hell)
    local L = Z.layout(f[1], f[2])
    zaehle("Seite 2 Elektrik vorbereiten " .. f[1] .. "x" .. f[2], GRENZE, S2.vorbereiten, r, Z, L)
    r.ziele, r.nZiele = {}, 0
    zaehle("paint Seite 2 Elektrik " .. f[1] .. "x" .. f[2] .. (hell and " hell" or " dunkel"), GRENZE, S2.zeichne, r, L, Z)
  end
end

F.datei = ALT
os.execute('rm -rf "' .. TMP .. '"')
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
