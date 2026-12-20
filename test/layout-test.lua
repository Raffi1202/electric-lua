local quelle = arg[0]:gsub("test/layout%-test%.lua$", "") .. "src/electric"
local tmp = os.tmpname()
os.remove(tmp)
assert(os.execute("mkdir -p '" .. tmp .. "/electric/daten' '" .. tmp .. "/SCRIPTS/studio' && cp '" .. quelle .. "'/*.lua '" .. tmp .. "/electric/'"))

local fehler = 0
local zeilen = {}
local print_ = print
print = function(...) local t = table.concat({ ... }, " ") zeilen[#zeilen + 1] = t if not t:find("^Studio%-Symbol") then print_(...) end end
local messungen = {}
local function messung(text) messungen[#messungen + 1] = text end
local function pruefe(ok, text)
  print_((ok and "ok     " or "FEHLER ") .. text)
  if not ok then fehler = fehler + 1 end
end

local function pfad(p)
  if p:sub(1, 9) == "SCRIPTS:/" then return tmp .. "/SCRIPTS/" .. p:sub(10) end
  if p:sub(1, 4) == "SD:/" then return tmp .. "/SD/" .. p:sub(5) end
  if p:sub(1, 7) == "RADIO:/" then return tmp .. "/RADIO/" .. p:sub(8) end
  if p:sub(1, 1) == "/" then return p end
  return tmp .. "/electric/" .. p
end
local geoeffnet = {}
local io_open = io.open
io.open = function(p, m)
  if type(p) == "string" and p:find("symbole", 1, true) then geoeffnet[#geoeffnet + 1] = p end
  return io_open(pfad(p), m)
end
local laden = loadfile
loadfile = function(p, ...) return laden(pfad(p), ...) end
local os_rename, os_remove = os.rename, os.remove
os.rename = function(a, b)
  local f = io_open(pfad(b), "r")
  if f then f:close() return nil, "exists" end
  return os_rename(pfad(a), pfad(b))
end
os.remove = function(p) return os_remove(pfad(p)) end
os.mkdir = function() return true end

local T = 0
os.clock = function() return T end
local BREITE, W, H = 800, 800, 480
system = { getVersion = function() return { simulation = false, board = "X18RS", version = "26.2.0", lcdWidth = BREITE } end,
  playFile = function() end, playNumber = function() end, playTone = function() end, playHaptic = function() end,
  getSource = function() return nil end, getSources = function() return {} end }
model = { name = function() return "TEST" end, path = function() return "models/test.bin" end, dirty = function() end }
storage = { read = function() return nil end, write = function() end }
local masken = {}
local CF = coroutine.running              -- C-Funktion, nimmt beliebige Argumente an
local GROESSE = function() return 70, 14 end
lcd = { getWindowSize = function() return W, H end, isVisible = function() return true end, invalidate = CF,
  RGB = math.max, getTextSize = GROESSE, color = CF, font = CF, drawText = CF, drawLine = CF, drawRectangle = CF,
  drawFilledRectangle = CF, drawFilledCircle = CF, drawAnnulusSector = CF, drawMask = CF,
  loadMask = function(p) masken[#masken + 1] = p return { p = p } end }
for i, n in ipairs({ "FONT_XS", "FONT_S", "FONT_STD", "FONT_L", "FONT_XL", "FONT_XXL", "FONT_BOLD", "FONT_STD_BOLD",
  "LEFT", "CENTERED", "RIGHT", "UNIT_PERCENT", "UNIT_VOLT", "UNIT_MILLIAMPERE_HOUR", "UNIT_AMPERE", "UNIT_RPM",
  "UNIT_CELSIUS", "UNIT_METER", "UNIT_METER_PER_SECOND", "UNIT_KPH", "UNIT_DB", "WHITE" }) do _ENV[n] = i end
CATEGORY_TELEMETRY_SENSOR, CATEGORY_CHANNEL, CATEGORY_NONE = 101, 102, 0

local function kopiere(von, nach)
  local a = assert(io_open(von, "rb")) local t = a:read("a") a:close()
  local b = assert(io_open(nach, "wb")) b:write(t) b:close()
end
local function messe(f, ...)
  local n = 0
  debug.sethook(function() n = n + 1 end, "", 1)
  local ok, e = pcall(f, ...)
  debug.sethook()
  if not ok then print_("  Fehler: " .. tostring(e)) end
  return n, ok
end

-- Electric 0.7.0: Studio-Layout wird immer gefunden (22.11.2026, R1–R4). Mac-Test ohne Simulator.
-- Aufruf aus dem Repo-Ordner:  lua test/layout-test.lua
assert(os.execute("mkdir -p '" .. tmp .. "/SD/scripts/studio' '" .. tmp .. "/RADIO/scripts/studio'"))
system.listFiles = function(ort)
  local l, p = {}, io.popen("ls '" .. pfad(ort) .. "' 2>/dev/null")
  for n in p:lines() do l[#l + 1] = n end
  p:close()
  return l
end
-- Widget-Speicher nach Reihenfolge wie Ethos
local SP, LESE = {}, 0
storage = { read = function() LESE = LESE + 1 return SP[LESE] end, write = function(_, v) SP[#SP + 1] = v end }
-- Menü: Felder mitschreiben
local FELDER = {}
local OBJ = setmetatable({}, { __index = function() return CF end })
form = { addLine = function(t) return t end, addExpansionPanel = function() return OBJ end,
  addChoiceField = function(z, _, werte, get, set) FELDER[z] = { werte = werte, get = get, set = set } return OBJ end }
setmetatable(form, { __index = function() return function() return OBJ end end })
local LAYOUT = "Studio layout"                           -- Testsprache Englisch (wie die Simulator-Bilder)

-- Studio-Text: jeder Text als \ddd (erlaubte Bytes)
local function e(t) return '"' .. t:gsub(".", function(c) return "\\" .. c:byte() end) .. '"' end
local function platz(x, y, b, h, w, d) return "{ x = " .. x .. ", y = " .. y .. ", b = " .. b .. ", h = " .. h .. ", w = " .. e(w)
  .. (d and (", darstellung = " .. e(d)) or "") .. " }" end
local NUR800 = "return { format = 1, studio = " .. e("0.7.0") .. ", ansichten = { { breite = 800, hoehe = 480, plaetze = { "
  .. platz(8, 64, 380, 200, "lua:akku_proz", "ring") .. ", " .. platz(396, 64, 396, 200, "lua:strom") .. ", "
  .. platz(8, 272, 380, 150, "lua:spannung") .. ", " .. platz(396, 272, 396, 200, "lua:verbraucht") .. ", "
  .. platz(700, 440, 92, 38, "lua:drehzahl") .. " } } } }\n"
local function schreib(p, t) local f = assert(io_open(pfad(p), "w")) f:write(t) f:close() end
local function weg(p) os_remove(pfad(p)) end
local function info() local f = io_open(pfad("SCRIPTS:/studio/TEST.electric.info.json"), "r") if not f then return "" end
  local t = f:read("a") f:close() return t end

local reg
system.registerWidget = function(t) reg = t end
local m = assert(loadfile("main.lua"))()
m.init()
local SKAL = 0                                           -- Befehle im wakeup, der umrechnet
local function lauf(w, n, fenster)
  W, H = fenster and fenster[1] or 800, fenster and fenster[2] or 480
  local maxW, maxP = 0, 0
  for _ = 1, n or 120 do
    T = T + 0.2
    local vor = w.skalWunsch
    local nw = messe(reg.wakeup, w)
    if vor and not w.skalWunsch and nw > SKAL then SKAL = nw end
    local np = messe(reg.paint, w)
    if nw > maxW then maxW = nw end
    if np > maxP then maxP = np end
  end
  return maxW, maxP
end
local function neu(fenster) SP, LESE = SP, 0 local w = reg.create() reg.read(w) lauf(w, 3, fenster) return w end

-- F1 Name falsch: ohne Wahl Standard, nach der Wahl im Menü das Layout
schreib("SCRIPTS:/studio/Falsch.electric.lua", NUR800)
schreib("SCRIPTS:/studio/Falsch.electric.funke.lua", "return { format = 1 }\n")
local w = neu()
lauf(w)
pruefe(w.studio == nil and w.studioZustand == "fehlt" and w.sGrund == nil, "F1: Name passt nicht, keine Wahl: Standardanzeige ohne Hinweis")
FELDER = {}
reg.configure(w)
local fe = FELDER[LAYOUT]
local nr
for _, x in ipairs(fe and fe.werte or {}) do if x[1] == "Falsch.electric.lua (SCRIPTS)" then nr = x[2] end end
pruefe(fe and fe.werte[1][1] == "automatic" and fe.get() == 1 and nr and #fe.werte == 2,
  "F1: Menü zeigt «automatisch» und Falsch.electric.lua (SCRIPTS), ohne .funke.lua")
fe.set(nr)
lauf(w)
pruefe(w.studio and w.studio.ansichten["800x480"] and w.studioWahl == "menue", "F1: nach der Wahl im Menü gilt das Layout")
local I = info()
pruefe(I:find('"studioQuelle": "SCRIPTS:/studio/Falsch.electric.lua"', 1, true) and I:find('"studioWahl": "menue"', 1, true)
  and I:find('"ansichtGenutzt": "800x480"', 1, true) and I:find('"angepasst": false', 1, true)
  and I:find('"sensoren"') < I:find('"studioQuelle"'), "F1: Info-Datei mit den neuen Feldern am Ende")
SP = {}
reg.write(w)
local w1 = neu()
lauf(w1)
pruefe(w1.lay == "SCRIPTS:/studio/Falsch.electric.lua" and w1.studio ~= nil, "F1: Wahl bleibt über das Speichern erhalten")
FELDER = {} reg.configure(w1) FELDER[LAYOUT].set(1) lauf(w1)
pruefe(w1.lay == "" and w1.studio == nil, "F1: zurück auf automatisch")
schreib("SCRIPTS:/studio/TEST.electric.lua", NUR800)
FELDER = {} reg.configure(w1) FELDER[LAYOUT].set(2) lauf(w1)
pruefe(w1.studioQuelle == "SCRIPTS:/studio/Falsch.electric.lua", "F1: passende Datei und Wahl: die Wahl gewinnt (R2.3)")
weg("SCRIPTS:/studio/TEST.electric.lua") weg("SCRIPTS:/studio/Falsch.electric.lua") weg("SCRIPTS:/studio/Falsch.electric.funke.lua")
SP = {} weg("daten/models_test.txt")                    -- FORMAT 5: die Wahl steht in der Datei

-- F2 Ort: Datei nur in SD:/scripts/studio bzw. RADIO:/scripts/studio
schreib("SD:/scripts/studio/TEST.electric.lua", NUR800)
local w2 = neu() lauf(w2)
pruefe(w2.studio and w2.studioQuelle == "SD:/scripts/studio/TEST.electric.lua" and info():find('"studioQuelle": "SD:/scripts/studio/TEST.electric.lua"', 1, true),
  "F2: Datei nur auf SD:/scripts/studio gefunden, studioQuelle zeigt den Ort")
weg("SD:/scripts/studio/TEST.electric.lua")
schreib("RADIO:/scripts/studio/TEST.electric.lua", NUR800)
local w2b = neu() lauf(w2b)
pruefe(w2b.studio and w2b.studioQuelle == "RADIO:/scripts/studio/TEST.electric.lua", "F2: Datei nur auf RADIO:/scripts/studio gefunden")
schreib("SD:/scripts/studio/TEST.electric.lua", "kaputt")
local w2c = neu() lauf(w2c)
pruefe(w2c.studioZustand == "kaputt" and w2c.studioQuelle == "SD:/scripts/studio/TEST.electric.lua", "F2: Reihenfolge SCRIPTS, SD, RADIO (erster Fund gilt)")
weg("SD:/scripts/studio/TEST.electric.lua")
FELDER = {} reg.configure(w2b)
pruefe(FELDER[LAYOUT].werte[2][1] == "TEST.electric.lua (RADIO)", "F2: Menü zeigt den Ort in Klammern")
weg("RADIO:/scripts/studio/TEST.electric.lua")

-- F3 Grösse: nur 800 × 480, Fenster 784 × 316 (und 640 × 360): umgerechnet, 5-s-Hinweis, Befehle
schreib("SCRIPTS:/studio/TEST.electric.lua", NUR800)
for _, f in ipairs({ { 784, 316 }, { 640, 360 }, { 472, 210 } }) do
  local w3 = neu(f)
  local mw, mp = lauf(w3, 20, f)
  for _ = 1, 60 do                                     -- 0.10.0: bis umgerechnet ist (schwere Runden verschieben es)
    if w3.studio and w3.studio.ansichten[f[1] .. "x" .. f[2]] and w3.sHinweis then break end
    local a1, a2 = lauf(w3, 1, f)
    if a1 > mw then mw = a1 end
    if a2 > mp then mp = a2 end
  end
  local key = f[1] .. "x" .. f[2]
  local A = w3.studio and w3.studio.ansichten[key]
  local kh = w3.L.kh
  local drin = A ~= nil
  for _, q in ipairs(A and A.plaetze or {}) do
    if q.x < 0 or q.y < kh or q.x + q.b > f[1] or q.y + q.h > f[2] then drin = false end
  end
  pruefe(A and A.angepasst and A.von == "800x480" and drin, "F3 " .. key .. ": Ansicht umgerechnet, " .. (A and #A.plaetze or 0)
    .. " Plätze innerhalb unter der Kopfzeile (" .. kh .. " px), " .. (A and A.weg or 0) .. " weggelassen")
  pruefe(w3.sHinweis and w3.sHinweis:find("Studio: view 800x480 adapted", 1, true), "F3 " .. key .. ": Hinweis «" .. tostring(w3.sHinweis) .. "»")
  local mw2, mp2 = lauf(w3, 30, f)
  local I3 = info()
  pruefe(I3:find('"ansichtGenutzt": "800x480"', 1, true) and I3:find('"angepasst": true', 1, true), "F3 " .. key .. ": Info-Datei angepasst = true")
  pruefe(w3.sHinweis == nil and not w3.sAusruf, "F3 " .. key .. ": nach 5 s kein Hinweis und kein «!» mehr")
  messung(string.format("F3 %s: wakeup beim Umrechnen %d, paint mit umgerechneter Ansicht höchstens %d, danach wakeup höchstens %d Befehle (erster wakeup beim Laden %d)", key, SKAL, mp2, mw2, mw))
  pruefe(SKAL > 0 and SKAL < 5000 and mp2 < 10000 and mw2 < 5000, "F3 " .. key .. ": Befehlsgrenzen (wakeup < 5000, paint < 10000)")
  SKAL = 0
end

-- F4 Fehlerfall: Syntaxfehler -> Standard mit Hinweiszeile
schreib("SCRIPTS:/studio/TEST.electric.lua", "return { format = 1, ansichten = { { breite = 800 }\n")
local w4 = neu() lauf(w4)
pruefe(w4.studio == nil and w4.sGrund == "Studio: file broken (TEST.electric.lua)", "F4: Standard mit Hinweis «" .. tostring(w4.sGrund) .. "»")
pruefe(info():find('"hinweis": "Studio: file broken (TEST.electric.lua)"', 1, true), "F4: Hinweis in der Info-Datei")
schreib("SCRIPTS:/studio/TEST.electric.lua", "return { format = 1, studio = " .. e("0.7.0") .. " }\n")
local w4b = neu() lauf(w4b)
pruefe(w4b.studio and w4b.sGrund == "Studio: no matching view", "F4: Datei ohne Ansicht: «keine passende Ansicht»")
weg("SCRIPTS:/studio/TEST.electric.lua")

-- F5 Update: Speicher der Vorversion (FORMAT 1, 18 Quellen, ohne Wahl)
local function q(n) return { value = function() return 1 end, name = function() return n end, category = function() return 1 end } end
SP = { 1 }
for i = 1, 18 do SP[#SP + 1] = (i % 4 == 0) and 0 or q("Q" .. i) end
SP[#SP + 1] = 1
local w5 = neu() lauf(w5)
local F = assert(loadfile("felder.lua"))()
local alle = true
for i, n in ipairs(F.ALT) do
  if i > 18 then break end                              -- 0.10.0: Quellen ab 19 gab es in der Vorversion nicht
  local v = w5.cfg[n]
  if i % 4 == 0 then alle = alle and v == nil else alle = alle and v and v:name() == "Q" .. i end
end
pruefe(alle and w5.lay == "", "F5: Speicher der Vorversion gelesen, alle Quellen da, Wahl steht auf automatisch")
FELDER = {} reg.configure(w5)
pruefe(FELDER[LAYOUT].get() == 1, "F5: Menü zeigt «automatisch»")

-- F6 Speicher-Aufbau FORMAT 5 (20.12.2026): Speicher der Vorversion (FORMAT 4) lesen und sofort speichern, ohne wakeup
-- dazwischen (Ethos speichert das Modell gleich): Widget-Speicher nur fmt + Sensoren + ende (21 Werte), Gaskanal,
-- Schalter (SF oben = member 15), Wahl und Merker als Zeilen in der Datei; danach wieder gelesen, alles gleich.
local QS = {}
local function qk(n, k, m)
  local x = { value = function() return 1 end, name = function() return n end, category = function() return k end,
    member = function() return m end, options = function() return 0 end }
  QS[#QS + 1] = x
  return x
end
local getSource0 = system.getSource
system.getSource = function(a)
  if type(a) ~= "table" then return nil end
  for _, x in ipairs(QS) do if x:category() == a.category and x:member() == a.member then return x end end
  return { value = function() return 0 end, name = function() return "---" end, category = function() return a.category end }
end
weg("daten/models_test.txt")
SP = { 4 }
for i, n in ipairs(F.ALT) do
  local v = (n == "swMotor" and qk("SF\u{2191}", 10, 15)) or (n == "gas" and qk("K3 (Gas)", CATEGORY_CHANNEL, 2))
    or (n == "sw1" and qk("SA-", 10, 1)) or ((F.KANAL[n] or n == "vfr2") and 0) or qk("S" .. i, CATEGORY_TELEMETRY_SENSOR, 100 + i)
  SP[#SP + 1] = v
end
SP[#SP + 1] = "SD:/scripts/studio/Wahl6.electric.lua"
SP[#SP + 1] = 2
SP[#SP + 1] = 4
LESE = 0
local w6 = reg.create()
reg.read(w6)
SP = {}
reg.write(w6)
local fd = io_open(pfad("daten/models_test.txt"), "r")
local txt = fd and fd:read("a") or ""
if fd then fd:close() end
pruefe(#SP == 2 + #F.SENS and SP[1] == F.FORMAT and SP[#SP] == F.FORMAT and #F.SENS == 19,
  "F6: Widget-Speicher nach dem Update " .. #SP .. " Werte (fmt + " .. #F.SENS .. " Sensoren + ende)")
pruefe(txt:find("\nq_swMotor=10,15,0\n", 1, true) and txt:find("\nq_gas=" .. CATEGORY_CHANNEL .. ",2,0\n", 1, true)
  and txt:find("\nq_sw1=10,1,0\n", 1, true) and txt:find("\nq_sw2=\n", 1, true) and txt:find("\nq_swAnsage=\n", 1, true)
  and txt:find("\nlay=SD:/scripts/studio/Wahl6.electric.lua\n", 1, true) and txt:find("\nauto=2\n", 1, true),
  "F6: gleich beim ersten Speichern Gaskanal, Schalter, Wahl und Merker in der Datei")
LESE = 0
local w7 = reg.create()
reg.read(w7)
pruefe(w7.cfg.swMotor and w7.cfg.swMotor:member() == 15 and w7.cfg.gas and w7.cfg.gas:name() == "K3 (Gas)"
  and w7.cfg.sw1 and w7.cfg.sw1:name() == "SA-" and w7.cfg.sw2 == nil and w7.cfg.uGes and w7.cfg.uGes:name() == "S1"
  and w7.cfg.bec2 and w7.cfg.bec2:name() == "S24" and w7.lay == "SD:/scripts/studio/Wahl6.electric.lua" and w7.rssiAuto == 2,
  "F6: nach dem Neustart alle Sensoren, Gaskanal, Schalter, Wahl und Merker wie vor dem Update")
-- F7 Update-Absicherung mit dem echten write-Weg: Datei nicht schreibbar (Karte voll) -> der Widget-Speicher bleibt im
-- bisherigen Format mit allem (28 Werte), nach dem Neustart sind Gaskanal, Schalter, Wahl und Merker noch da
local function altSpeicher(swMotor)
  local t = { 4 }
  for i, n in ipairs(F.ALT) do
    t[#t + 1] = (n == "swMotor" and swMotor) or (n == "gas" and qk("K3 (Gas)", CATEGORY_CHANNEL, 2))
      or (n == "sw1" and qk("SA-", 10, 1)) or ((F.KANAL[n] or n == "vfr2") and 0) or qk("S" .. i, CATEGORY_TELEMETRY_SENSOR, 100 + i)
  end
  t[#t + 1] = "SD:/scripts/studio/Wahl6.electric.lua"
  t[#t + 1] = 2
  t[#t + 1] = 4
  return t
end
weg("daten/models_test.txt")
local ioOpen0 = io.open
io.open = function(p, m)
  if type(p) == "string" and p:find("^daten/") and m == "w" then return nil, "gesperrt" end
  return ioOpen0(p, m)
end
SP, LESE = altSpeicher(qk("SF\u{2191}", 10, 15)), 0
local w8 = reg.create()
reg.read(w8)
lauf(w8, 20)                                            -- wakeup versucht die Datei zu schreiben (schlägt fehl)
SP = {}
reg.write(w8)
io.open = ioOpen0
pruefe(SP[1] == 4 and #SP == 28 and SP[#SP] == 4, "F7: Datei nicht schreibbar: Widget-Speicher bleibt im bisherigen Format (" .. tostring(SP[1]) .. ", " .. #SP .. " Werte)")
LESE = 0
local w9 = reg.create()
reg.read(w9)
pruefe(w9.cfg.swMotor and w9.cfg.swMotor:member() == 15 and w9.cfg.gas and w9.cfg.gas:name() == "K3 (Gas)"
  and w9.cfg.sw1 and w9.cfg.sw1:name() == "SA-" and w9.lay == "SD:/scripts/studio/Wahl6.electric.lua" and w9.rssiAuto == 2,
  "F7: nach dem Neustart Gaskanal, Schalter, Wahl und Merker noch da")

-- F8 Vorrang: Datei der neuen Fassung mit Schalter A (SF oben) und Wahl, danach (Rückweg) älterer Widget-Speicher mit
-- Schalter B (SA unten): beim Lesen gilt B, nicht die veraltete Zeile der Datei
local fd8 = io_open(pfad("daten/models_test.txt"), "w")
fd8:write("q_swMotor=10,15,0\nlay=SD:/scripts/studio/Alt.electric.lua\nauto=0\nkapaz=3300\n")
fd8:close()
SP, LESE = altSpeicher(qk("SA\u{2193}", 10, 2)), 0
local w10 = reg.create()
reg.read(w10)
pruefe(w10.cfg.swMotor and w10.cfg.swMotor:member() == 2 and w10.lay == "SD:/scripts/studio/Wahl6.electric.lua" and w10.rssiAuto == 2
  and w10.cfg.kapaz == 3300, "F8: älterer Widget-Speicher (Schalter B) gilt vor der Datei (Schalter A), Zahlen aus der Datei")
-- F9 wakeup-Schreibweg: Update vom Format 4, die Datei wird im wakeup geschrieben -> model.dirty genau einmal (Ethos
-- speichert dann bald FORMAT 5), danach schreibt write FORMAT 5 (21 Werte)
weg("daten/models_test.txt")
local nDirty, dirty0 = 0, model.dirty
model.dirty = function() nDirty = nDirty + 1 end
SP, LESE = altSpeicher(qk("SF\u{2191}", 10, 15)), 0
local w11 = reg.create()
reg.read(w11)
nDirty = 0
lauf(w11, 30)                                           -- 6 s: Datei in Schritten geschrieben
local ersteRunde = nDirty
lauf(w11, 30)
local fd9 = io_open(pfad("daten/models_test.txt"), "r")
local txt9 = fd9 and fd9:read("a") or ""
if fd9 then fd9:close() end
SP = {}
reg.write(w11)
model.dirty = dirty0
pruefe(txt9:find("\nq_swMotor=10,15,0\n", 1, true) and w11.formatAlt == nil and ersteRunde == 1 and nDirty == 1 and SP[1] == F.FORMAT and #SP == 21,
  "F9: Datei im wakeup geschrieben, model.dirty genau einmal (" .. nDirty .. "×), danach FORMAT " .. tostring(SP[1]) .. " mit " .. #SP .. " Werten")
system.getSource = getSource0
weg("daten/models_test.txt")
SP = {}

-- 0.9.0 Standard-Layout für alle Modelle
local function istDa(p) local f = io_open(pfad(p), "r") if f then f:close() return true end return false end
SP = {}
schreib("SD:/scripts/studio/Standard.electric.lua", NUR800)
local name0 = model.name
for _, n in ipairs({ "TEST", "ZWEI" }) do
  model.name = function() return n end
  local ws = neu() lauf(ws)
  pruefe(ws.studio and ws.studioWahl == "standard" and ws.studioQuelle == "SD:/scripts/studio/Standard.electric.lua",
    "S1 Modell " .. n .. ": nur Standard-Datei, Layout geladen, studioWahl standard")
end
model.name = function() return "TEST" end
schreib("SCRIPTS:/studio/TEST.electric.lua", NUR800)
local ws2 = neu() lauf(ws2)
pruefe(ws2.studioWahl == "auto" and ws2.studioQuelle == "SCRIPTS:/studio/TEST.electric.lua", "S2: Standard + Modelldatei: Modelldatei gewinnt")
weg("SCRIPTS:/studio/TEST.electric.lua")
schreib("RADIO:/scripts/studio/Wahl.electric.lua", NUR800)
local ws3 = neu() lauf(ws3)
FELDER = {} reg.configure(ws3)
local fe3, nr3, std3 = FELDER[LAYOUT], nil, false
for _, x in ipairs(fe3.werte) do
  if x[1] == "Wahl.electric.lua (RADIO)" then nr3 = x[2] end
  if x[1] == "Default (all models) (SD)" then std3 = true end
end
pruefe(fe3.werte[1][1] == "automatic (default)" and std3, "Menü: «automatisch (Standard)» und Eintrag «Standard (alle Modelle)»")
fe3.set(nr3) lauf(ws3)
pruefe(ws3.studioWahl == "menue" and ws3.studioQuelle == "RADIO:/scripts/studio/Wahl.electric.lua", "S3: Standard + Wahl im Menü: Wahl gewinnt")
weg("RADIO:/scripts/studio/Wahl.electric.lua")
SP = {} weg("daten/models_test.txt")
local ws4 = neu() lauf(ws4)
ws4.cfg.kapaz = 4321
ws4.funkeOffen = true
lauf(ws4, 30)
pruefe(istDa("SCRIPTS:/studio/TEST.electric.funke.lua") and not istDa("SCRIPTS:/studio/Standard.electric.funke.lua")
  and not istDa("SD:/scripts/studio/Standard.electric.funke.lua"), "S4: Änderung am Sender bei Standard-Layout nur in TEST.electric.funke.lua")
model.name = name0

os.execute("rm -rf '" .. tmp .. "'")
for _, x in ipairs(messungen) do print_("MESSUNG " .. x) end
print_(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
