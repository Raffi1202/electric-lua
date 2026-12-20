-- Electric: Update-Test von Version zu Version (0.14.0, Muster Glider): Einstellungen, Sensoren und Flugliste mit der Vorversion schreiben und mit der aktuellen
-- Fassung lesen. Der Widget-Speicher arbeitet wie Ethos nach Reihenfolge der Aufrufe (nicht nach Namen), die Datei
-- daten/<Modell>.txt nach Namen. Jede Einstellung bekommt einen Wert ungleich dem Werk, damit ein Verlust auffällt.
-- Neue Einstellungen der aktuellen Fassung (z. B. Kopfleiste kp1..kf3) müssen mit dem Werk starten.
-- Aufruf im Repo-Ordner (voller Git-Clone mit Tags, Befehl git und tar nötig):
--   lua test/versions-update-test.lua                 -> zwei Fälle: letzter Tag und Branch main, Neu = src/electric
--   lua test/versions-update-test.lua <Tag>           -> Vorversion = dieser Tag oder Branch, z. B. v0.14.0 oder main
--   lua test/versions-update-test.lua <alt/src/electric> <neu/src/electric>   -> zwei vorhandene Ordner
local altOrdner, neuOrdner = arg[1], arg[2]
-- Ohne Argument zwei feste Fälle: der letzte Tag (z. B. v0.14.1, FORMAT 3, 27 Werte) und der Branch main (zuletzt
-- veröffentlichter Stand, FORMAT 4, 28 Werte). Jeder Fall läuft als eigener Aufruf dieses Tests.
if altOrdner == nil then
  local p = io.popen("git describe --tags --abbrev=0 2>/dev/null")
  local tag = p and p:read("l")
  if p then p:close() end
  assert(tag and tag ~= "", "Kein Git-Tag gefunden: voller Clone mit Tags nötig (git fetch --tags) oder Ordner angeben")
  local faelle = { tag }
  if os.execute("git rev-parse --verify -q main >/dev/null 2>&1") then faelle[2] = "main"
  else print("HINWEIS: Branch main fehlt im Clone, Fall main entfällt") end
  local lua, n = arg[-1] or "lua", 0
  for _, ref in ipairs(faelle) do
    print("=== Fall " .. ref)
    if not os.execute("'" .. lua .. "' '" .. arg[0] .. "' '" .. ref .. "'") then n = n + 1 end
  end
  print(n == 0 and "ERGEBNIS: kein Fehler (alle Fälle)" or ("ERGEBNIS: " .. n .. " Fall/Fälle mit Fehler"))
  os.exit(n == 0 and 0 or 1)
end
if neuOrdner == nil then
  local tag = arg[1]
  assert(tag and tag ~= "", "Kein Git-Tag gefunden: voller Clone mit Tags nötig (git fetch --tags) oder Ordner angeben")
  local ziel = os.tmpname()
  os.remove(ziel)
  ARCHIV = ziel                                   -- wird am Schluss gelöscht
  assert(os.execute("mkdir -p '" .. ziel .. "' && git archive '" .. tag .. "' src/electric | tar -x -C '" .. ziel .. "'"),
    "git archive " .. tag .. " fehlgeschlagen (Tag vorhanden?)")
  print("Vorversion: " .. tag)
  altOrdner, neuOrdner = ziel .. "/src/electric", "src/electric"
end
local TMP = os.tmpname()
os.remove(TMP)
os.execute('mkdir -p "' .. TMP .. '/daten"')
local band, pos = {}, 0
storage = {
  write = function(_, v) band[#band + 1] = v end,
  read = function(_) pos = pos + 1; return band[pos] end,
}
model = { name = function() return "Upd" end, path = function() return "Upd.bin" end }
-- Quellen wie Ethos: name, category, member, options. Gaskanal und Schalter als Kanal bzw. Schalterstellung (swMotor =
-- SF oben, member 15), sonst Telemetriesensor. getSource findet sie über { category, member, options } oder den Namen;
-- ein Fehlgriff liefert wie Ethos 26.2.0 eine Quelle «---» bzw. (Kanal) mit leerem Namen, über den Namen nil.
CATEGORY_NONE, CATEGORY_TELEMETRY_SENSOR, CATEGORY_SWITCH_POSITION, CATEGORY_CHANNEL = 0, 22, 10, 16
local KAN = { gas = { CATEGORY_CHANNEL, 2 }, swMotor = { CATEGORY_SWITCH_POSITION, 15 }, swAnsage = { CATEGORY_SWITCH_POSITION, 20 },
  sw1 = { CATEGORY_SWITCH_POSITION, 1 }, sw2 = { CATEGORY_SWITCH_POSITION, 11 } }
local ALLE, nQ = {}, 0
local function quelle(name)
  nQ = nQ + 1
  local k = KAN[name] or { CATEGORY_TELEMETRY_SENSOR, 200 + nQ }
  local q = { value = function() return 1 end, name = function() return name end, category = function() return k[1] end,
    member = function() return k[2] end, options = function() return 0 end }
  ALLE[#ALLE + 1] = q
  return q
end
system = { getSources = function() return {} end, getVersion = function() return {} end,
  getSource = function(a)
    if type(a) == "string" then
      for _, q in ipairs(ALLE) do if q:name() == a then return q end end
      return nil
    end
    for _, q in ipairs(ALLE) do if q:category() == a.category and q:member() == a.member then return q end end
    local leer = a.category == CATEGORY_CHANNEL and "" or "---"
    return { value = function() return 0 end, name = function() return leer end, category = function() return a.category end }
  end }
os.mkdir = function() return true end
local function istQ(x, n) return type(x) == "table" and type(x.name) == "function" and x:name() == n end

local function lade(ordner)
  local M = assert(loadfile(ordner .. "/felder.lua"))()
  M.datei = function() return TMP .. "/daten/Upd.txt" end
  return M
end

-- 1 Vorversion: alle Einstellungen abweichend vom Werk, alle Quellen belegt, 20 Flüge, laufender Flug
local A = lade(altOrdner)
local w = { name = "Upd", cfg = A.standard(), dauer = { fluege = 21, mnr = 7 }, liste = {}, lay = "SD:/scripts/studio/x.electric.lua",
  rssiAuto = 2 }
local soll = {}
for _, g in ipairs(A.gruppen) do
  for _, f in ipairs(g[2]) do
    local n, art, v = f[1], f[2], nil
    if art == "q" then v = quelle(n)
    elseif art == "b" then v = not f[4]
    elseif art == "t" then v = "Name" .. #n
    elseif art == "z" then local b = f[4] or f[5] v = (b == f[6]) and f[5] or (b + 1)   -- Werk nil = folgt Akku 1
    elseif art == "w" then
      for _, a in ipairs(f[5]) do if a[2] ~= f[4] then v = a[2] break end end
      if v == nil then v = f[4] end
    end
    w.cfg[n], soll[n] = v, v
  end
end
for i = 1, 20 do w.liste[i] = { i, 600 + i, 1500, 3.71, 3.52, 412, 55, 88, 40 } end   -- Electric: höchstens 20
w.akt = { 21, 100, 200 }
A.schreibe(w)
assert(A.schreibeText(A.zeilen(w)), "Vorversion: Datei nicht geschrieben")
local nAltBand = #band

-- 2 aktuelle Fassung liest
local N = lade(neuOrdner)
local r = { name = "Upd", cfg = N.standard() }
pos = 0
local gefunden = N.lies(r)
local fehler = 0
local function melde(t) print("FEHLER  " .. t) fehler = fehler + 1 end
if not gefunden then melde("nichts gefunden") end
local nAlt = 0
for n, v in pairs(soll) do
  nAlt = nAlt + 1
  local x = r.cfg[n]
  if type(v) == "table" then
    if not istQ(x, n) then melde("Quelle verloren: " .. n) end
  elseif x ~= v then
    melde(string.format("Einstellung verloren: %s alt %s neu %s", n, tostring(v), tostring(x)))
  end
end
if r.lay ~= w.lay then melde("Wahl Studio-Layout verloren") end
if A.FORMAT and A.FORMAT >= 4 and r.rssiAuto ~= w.rssiAuto then melde("Merker «RSSI von der Suche» verloren") end
if r.dauer.fluege ~= 21 or r.dauer.mnr ~= 7 then melde("Zähler verloren") end
local std = N.standard()
local nNeu = 0
for _, g in ipairs(N.gruppen) do
  for _, f in ipairs(g[2]) do
    if soll[f[1]] == nil then
      nNeu = nNeu + 1
      if r.cfg[f[1]] ~= std[f[1]] then melde("neue Einstellung nicht auf Werk: " .. f[1] .. " = " .. tostring(r.cfg[f[1]])) end
      print(string.format("neu     %-6s = %s (Werk)", f[1], tostring(r.cfg[f[1]])))
    end
  end
end
repeat until N.flugHappen(r, 20)
if #r.liste ~= 20 or r.liste[20][2] ~= 620 then melde("Flugliste anders") end
if not (r.offen and r.offen[1] == 21 and r.offen[2] == 100) then melde("laufender Flug verloren") end
print(string.format("Update %s -> %s: %d Einstellungen alt, %d neu, Speicherformat gelesen %s, aktuell %s",
  altOrdner, neuOrdner, nAlt, nNeu, tostring(r.fmtGelesen), tostring(N.FORMAT)))

-- 3a Update-Absicherung: Ethos speichert, bevor die Datei im neuen Aufbau steht -> bisheriges Format mit allem
if r.formatAlt then
  band = {}
  N.schreibe(r)
  if band[1] ~= A.FORMAT or #band ~= nAltBand then melde("Absicherung: vor dem Dateischreiben nicht das bisherige Format (" .. tostring(band[1]) .. ", " .. #band .. " Werte)") end
else
  melde("älteres Format nicht erkannt (formatAlt)")
end
-- 3 Rundlauf der aktuellen Fassung: erst die Datei (dann gilt FORMAT 5), dann der Widget-Speicher; alles gleich
assert(N.schreibeDatei(r), "aktuell: Datei nicht geschrieben")
band = {}
N.schreibe(r)
if band[1] ~= N.FORMAT then melde("nach dem Dateischreiben nicht FORMAT " .. N.FORMAT) end
print(string.format("Widget-Speicher: Vorversion %d Werte, aktuell %d Werte", nAltBand, #band))
pos = 0
local r2 = { name = "Upd", cfg = N.standard() }
N.lies(r2)
for n, v in pairs(r.cfg) do
  if type(v) == "table" then
    if not istQ(r2.cfg[n], n) then melde("Rundlauf: Quelle " .. n) end
  elseif r2.cfg[n] ~= v then melde("Rundlauf: " .. n) end
end
if r2.lay ~= w.lay or r2.rssiAuto ~= r.rssiAuto then melde("Rundlauf: Wahl oder Merker") end
local bandNeu = {}
for i, x in ipairs(band) do bandNeu[i] = x end
local dateiNeu = assert(io.open(TMP .. "/daten/Upd.txt", "r")):read("a")

-- 4 Rückweg: die Vorversion liest, was die aktuelle schrieb. Kennt sie das Format nicht, verwirft sie den Widget-Speicher
-- (Sensoren, Gaskanal, Schalter, Wahl leer), Zahlen und Flüge aus der Datei bleiben. Darf nie abstürzen.
pos = 0
local r3 = { name = "Upd", cfg = A.standard() }
local okR, gefR = pcall(A.lies, r3)
if not okR then melde("Rückweg: Vorversion stürzt ab: " .. tostring(gefR)) end
local qBleibt, qWeg, zBleibt, zWeg = 0, 0, 0, 0
for n, v in pairs(soll) do
  if type(v) == "table" then
    if istQ(r3.cfg[n], n) then qBleibt = qBleibt + 1 else qWeg = qWeg + 1 end
  elseif r3.cfg[n] == v then zBleibt = zBleibt + 1 else zWeg = zWeg + 1 end
end
if zWeg > 0 then melde("Rückweg: " .. zWeg .. " Einstellungen aus der Datei verloren") end
print(string.format("Rückweg (Vorversion liest FORMAT %d): kein Absturz, Quellen %d behalten / %d leer, Einstellungen %d behalten / %d verloren, Wahl «%s»",
  N.FORMAT, qBleibt, qWeg, zBleibt, zWeg, tostring(r3.lay)))
-- 4a Vorversion speichert (Widget-Speicher und Datei), dann wieder Update: es bleibt, was die Vorversion hatte
band = {}
A.schreibe(r3)
assert(A.schreibeText(A.zeilen(r3)), "Rückweg: Vorversion schreibt die Datei nicht")
pos = 0
local r4 = { name = "Upd", cfg = N.standard() }
if not pcall(N.lies, r4) then melde("wieder Update nach Rückweg: Absturz") end
for n, v in pairs(soll) do
  if type(v) ~= "table" and r4.cfg[n] ~= v then melde("wieder Update nach Rückweg: Einstellung verloren " .. n) end
end
-- 4b Vorrang: Die Vorversion speichert nur das Modell (Widget-Speicher) mit einem anderen Schalter 1 (SA unten) und
-- ohne Wahl, die Datei der aktuellen Fassung (Schalter 1 = SA Mitte, Wahl x) bleibt stehen. Beim nächsten Update gilt
-- der ältere Widget-Speicher, nicht die veralteten q_-/lay-Zeilen der Datei.
local f4 = assert(io.open(TMP .. "/daten/Upd.txt", "w")) f4:write(dateiNeu) f4:close()
if not dateiNeu:find("\nq_sw1=10,1,0\n", 1, true) then melde("Datei der aktuellen Fassung ohne q_sw1=10,1,0") end
local saB = { value = function() return 1 end, name = function() return "SA unten" end,
  category = function() return CATEGORY_SWITCH_POSITION end, member = function() return 2 end, options = function() return 0 end }
ALLE[#ALLE + 1] = saB
r3.cfg.sw1, r3.lay = saB, ""
band = {}
A.schreibe(r3)
pos = 0
local r5 = { name = "Upd", cfg = N.standard() }
if not pcall(N.lies, r5) then melde("wieder Update (nur Modell gespeichert): Absturz") end
print(string.format("Wieder Update nach Rückweg (Vorversion speicherte Schalter 1 = SA unten): Schalter 1 «%s», Wahl «%s»",
  r5.cfg.sw1 and r5.cfg.sw1:name() or "leer", tostring(r5.lay)))
if r5.cfg.sw1 ~= saB or r5.lay ~= "" then melde("Vorrang: veraltete Zeilen der Datei gelten statt des älteren Widget-Speichers") end

os.execute('rm -rf "' .. TMP .. '"')
if ARCHIV then os.execute('rm -rf "' .. ARCHIV .. '"') end
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
