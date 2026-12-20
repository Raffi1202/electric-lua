-- Electric: Update-Test auf dem Mac (ohne Simulator). Prüft, dass eine neue Fassung die Zuweisungen und Einstellungen
-- einer älteren behält:
--  1. Widget-Speicher (Quellen nach Reihenfolge) in jedem Format aus felder.lua M.FORMATE wird gelesen; ab FORMAT 5 stehen
--     nur Sensoren im Widget-Speicher, Gaskanal, Schalter, Wahl «Studio-Layout» und Merker als Zeilen in der Datei.
--  2. Eine Datei daten/<Modell>.txt einer älteren Fassung (weniger Zeilen, unbekannte Zeilen) wird gelesen,
--     fehlende Werte bekommen den Werkwert, Flüge und Zähler bleiben.
-- Aufruf: lua test/update-test.lua src/electric
-- Kommt eine Quelle dazu (FORMAT 2), hier einen Fall für Format 1 -> 2 ergänzen: alte 18 Quellen müssen bleiben.
local ordner = arg[1] or "src/electric"
local ECHT_OPEN = io.open                           -- vor dem Ethos-Ersatz, für die Gegenprobe

-- Eingebaute Gegenprobe: dieselben Fälle mit absichtlich entfernter Absicherung (Text in einer Kopie ersetzt) müssen
-- fehlschlagen, sonst prüft der Test nichts. Läuft nur im äusseren Aufruf (GEGENPROBE nicht gesetzt).
local function gegenprobe(quellordner, faelle, melde, oeffne)
  local lua = arg[-1] or "lua"
  for _, g in ipairs(faelle) do
    local d = os.tmpname()
    os.remove(d)
    os.execute("mkdir -p '" .. d .. "' && cp '" .. quellordner .. "'/*.lua '" .. d .. "/'")
    local f = oeffne(d .. "/" .. g[1], "r")
    local t = f and f:read("a") or ""
    if f then f:close() end
    local a, e = t:find(g[2], 1, true)
    local ok = false
    if a then
      f = oeffne(d .. "/" .. g[1], "w")
      f:write(t:sub(1, a - 1) .. g[3] .. t:sub(e + 1))
      f:close()
      local r1, _, code = os.execute("GEGENPROBE=1 '" .. lua .. "' '" .. arg[0] .. "' '" .. d .. "' >/dev/null 2>&1")
      ok = not (r1 == true or r1 == 0) and code ~= 0
    end
    os.execute("rm -rf '" .. d .. "'")
    melde(ok, "Gegenprobe " .. g[4] .. (a and " schlägt an" or ": Textstelle nicht gefunden"))
  end
end
local fehler = 0
local function pruef(bed, text)
  if not bed then fehler = fehler + 1 print("FEHLER: " .. text) end
end

-- Ethos-Ersatz. Quellen wie Ethos: name, category, member, options. system.getSource findet sie über
-- { category, member, options } oder über den Namen; ein Fehlgriff liefert wie Ethos 26.2.0 kein nil, sondern eine
-- Quelle «---» (Schalter, Sensoren) bzw. mit leerem Namen (Kanäle); über den Namen ohne Treffer nil.
CATEGORY_NONE, CATEGORY_TELEMETRY_SENSOR, CATEGORY_SWITCH_POSITION, CATEGORY_CHANNEL = 0, 22, 10, 16
local ALLE = {}
local function quelle(name, kat, nr)
  local q = { value = function() return 1 end, name = function() return name end,
    category = function() return kat or CATEGORY_TELEMETRY_SENSOR end, member = function() return nr or 0 end,
    options = function() return 0 end }
  ALLE[#ALLE + 1] = q
  return q
end
system = { getSource = function(a)
  if type(a) == "string" then
    for _, q in ipairs(ALLE) do if q:name() == a then return q end end
    return nil
  end
  for _, q in ipairs(ALLE) do
    if q:category() == a.category and q:member() == a.member and q:options() == (a.options or 0) then return q end
  end
  local leer = a.category == CATEGORY_CHANNEL and "" or "---"
  return { value = function() return 0 end, name = function() return leer end, category = function() return a.category end,
    member = function() return a.member end, options = function() return 0 end }
end }
local SPEICHER, LESE = {}, 0
storage = {
  read = function() LESE = LESE + 1 return SPEICHER[LESE] end,         -- nach Reihenfolge, der Schlüssel zählt nicht
  write = function(_, v) SPEICHER[#SPEICHER + 1] = v end,
}
local DATEI = nil
local SPERRE = false                               -- true: Datei nicht schreibbar (Karte voll, schreibgeschützt)
io.open = function(_, modus)
  if modus == "w" and SPERRE then return nil, "gesperrt" end
  if modus == "w" then
    return { write = function(_, s) DATEI = s end, close = function() end }
  end
  if not DATEI then return nil end
  local pos = 1
  return { read = function(_, n) local s = DATEI:sub(pos, pos + n - 1) pos = pos + n return s end, close = function() end }
end
local DIRTY = 0                                    -- Aufrufe von model.dirty (Ethos soll das Modell speichern)
model = { path = function() return "models/test.bin" end, name = function() return "TEST" end, dirty = function() DIRTY = DIRTY + 1 end }

local F = assert(loadfile(ordner .. "/felder.lua"))()
local q = F.ALT                                    -- Reihenfolge der Quellen bis FORMAT 4

-- Quelle zu einem Feld: Schalter als Schalterstellung (swMotor = SF oben, member 15), Gas als Kanal 3, sonst Sensor
local KANAL_Q = { swMotor = { "SF\u{2191}", CATEGORY_SWITCH_POSITION, 15 }, swAnsage = { "SG\u{2193}", CATEGORY_SWITCH_POSITION, 20 },
  sw1 = { "SA-", CATEGORY_SWITCH_POSITION, 1 }, sw2 = { "SD\u{2193}", CATEGORY_SWITCH_POSITION, 11 }, gas = { "K3 (Gas)", CATEGORY_CHANNEL, 2 } }
local function quelleFuer(name, i)
  local k = KANAL_Q[name]
  if k then return quelle(k[1], k[2], k[3]) end
  return quelle("Q" .. i, CATEGORY_TELEMETRY_SENSOR, i)
end

-- 1. jedes ältere Format lesen (1 bis 4), dann im aktuellen Format schreiben (Widget-Speicher + Datei) und wieder lesen
for fmt = 1, 4 do
  local anz = F.FORMATE[fmt]
  for k in pairs(ALLE) do ALLE[k] = nil end         -- je Format eigene Quellen (getSource liefert die erste passende)
  SPEICHER, LESE = { fmt }, 0
  local soll = {}
  for i = 1, anz do soll[i] = quelleFuer(q[i], i) SPEICHER[#SPEICHER + 1] = soll[i] end
  if fmt >= 2 then SPEICHER[#SPEICHER + 1] = "SD:/scripts/studio/X.electric.lua" end   -- 0.7.0: Wahl Studio-Layout
  if fmt >= 4 then SPEICHER[#SPEICHER + 1] = 2 end                                  -- FORMAT 4: Merker «RSSI von der Suche» (Bit 2)
  SPEICHER[#SPEICHER + 1] = fmt
  local w = { name = "Electric" }
  DATEI = nil
  local gefunden = F.lies(w)
  if fmt >= 4 then pruef(w.rssiAuto == 2, "Format " .. fmt .. ": Merker RSSI von der Suche gelesen (" .. tostring(w.rssiAuto) .. ")")
  else pruef(w.rssiAuto == 0, "Format " .. fmt .. ": ohne Merker = 0 (" .. tostring(w.rssiAuto) .. ")") end
  pruef(gefunden, "Format " .. fmt .. ": nichts gefunden")
  pruef(w.formatAlt == fmt, "Format " .. fmt .. ": nicht als älteres Format erkannt (Datei wird sonst nicht gleich geschrieben)")
  for i = 1, anz do
    pruef(w.cfg[q[i]] == soll[i], "Format " .. fmt .. ": Quelle " .. q[i] .. " verloren")
  end
  pruef(w.lay == (fmt >= 2 and "SD:/scripts/studio/X.electric.lua" or ""), "Format " .. fmt .. ": Wahl Studio-Layout falsch (" .. tostring(w.lay) .. ")")
  -- Update-Absicherung (Nachtrag 1 A): Ethos speichert, bevor die Datei steht, bzw. die Datei ist nicht schreibbar:
  -- Widget-Speicher bleibt im bisherigen Format mit allem; wieder gelesen ist alles gleich
  local vorher = #SPEICHER
  SPEICHER, LESE = {}, 0
  F.schreibe(w)
  pruef(SPEICHER[1] == fmt and #SPEICHER == vorher, "Format " .. fmt .. ": vor dem Dateischreiben nicht das bisherige Format (" .. tostring(SPEICHER[1]) .. ", " .. #SPEICHER .. " Werte)")
  SPERRE = true
  DIRTY = 0
  pruef(not F.schreibeDatei(w) and w.formatAlt == fmt and DIRTY == 0, "Format " .. fmt .. ": gesperrte Datei gilt als geschrieben (oder model.dirty)")
  SPERRE = false
  SPEICHER, LESE = {}, 0
  F.schreibe(w)
  LESE = 0
  local wf = { name = "Electric" }
  F.lies(wf)
  local alles = SPEICHER[1] == fmt and wf.lay == w.lay and wf.rssiAuto == w.rssiAuto
  for i = 1, anz do alles = alles and wf.cfg[q[i]] == soll[i] end
  pruef(alles, "Format " .. fmt .. ": Datei nicht schreibbar, Ethos speichert: Quellen, Kanäle, Schalter, Wahl verloren")
  -- Datei gelingt: ab jetzt FORMAT 5 (nur Sensoren), Kanäle und Schalter in der Datei
  pruef(F.schreibeDatei(w), "Format " .. fmt .. ": Datei nicht geschrieben")
  pruef(w.formatAlt == nil, "Format " .. fmt .. ": nach geschriebener Datei noch altes Format")
  F.schreibeDatei(w)                               -- zweites Schreiben: kein weiteres model.dirty
  pruef(DIRTY == 1, "Format " .. fmt .. ": nach dem ersten Dateischreiben im neuen Aufbau model.dirty genau einmal (" .. DIRTY .. "×)")
  SPEICHER, LESE = {}, 0
  F.schreibe(w)
  pruef(#SPEICHER == 2 + #F.SENS, "Format " .. fmt .. " -> " .. F.FORMAT .. ": Widget-Speicher hat " .. #SPEICHER .. " Werte statt " .. (2 + #F.SENS))
  pruef(DATEI:find("\nq_swMotor=10,15,0\n", 1, true) and DATEI:find("\nq_gas=16,2,0\n", 1, true),
    "Format " .. fmt .. ": Schalter SF oben (member 15) und Gaskanal als q_-Zeile in der Datei")
  LESE = 0
  local w2 = { name = "Electric" }
  F.lies(w2)
  pruef(w2.formatAlt == nil, "Format " .. F.FORMAT .. ": gilt nicht als älteres Format")
  local gleich = w2.lay == w.lay and w2.rssiAuto == w.rssiAuto
  for i = 1, #q do gleich = gleich and w2.cfg[q[i]] == w.cfg[q[i]] end
  pruef(gleich, "Format " .. fmt .. " -> " .. F.FORMAT .. ": Schreiben und Lesen verliert etwas")
end
pruef(F.FORMATE[F.FORMAT] == #F.SENS, "FORMATE[FORMAT] muss der Zahl der Sensoren entsprechen (" .. #F.SENS .. ")")
-- Sensoren + Kanal/Schalter = alle Quellen, nichts doppelt, nichts vergessen
local zahl, alleQ = 0, {}
for _, n in ipairs(F.SENS) do alleQ[n] = (alleQ[n] or 0) + 1 zahl = zahl + 1 end
for n in pairs(F.KANAL) do alleQ[n] = (alleQ[n] or 0) + 1 zahl = zahl + 1 end
local stimmt = zahl == #q
for _, n in ipairs(q) do stimmt = stimmt and alleQ[n] == 1 end
for _, g in ipairs(F.gruppen) do for _, f in ipairs(g[2]) do if f[2] == "q" then stimmt = stimmt and alleQ[f[1]] == 1 end end end
pruef(stimmt, "SENS und KANAL zusammen = alle Quellen genau einmal")

-- FORMAT 5: Telemetriesensor in einem Schalterfeld (n:<Name>), Fehlgriffe werden leer, Datei gewinnt vor altem Speicher
do
  local sensor = quelle("Strom", CATEGORY_TELEMETRY_SENSOR, 7)
  local w = { name = "Electric", cfg = F.standard() }
  w.cfg.sw1 = sensor
  w.cfg.swMotor = quelleFuer("swMotor")
  pruef(F.quelleText(sensor) == "n:Strom", "Sensor im Schalterfeld als n:<Name> (" .. F.quelleText(sensor) .. ")")
  pruef(F.quelleText(nil) == "" and F.quelleText(0) == "", "nicht gewählt = leer")
  DATEI = nil
  SPEICHER, LESE = {}, 0
  F.schreibe(w)
  F.schreibeDatei(w)
  pruef(DATEI:find("\nq_sw1=n:Strom\n", 1, true) and DATEI:find("\nq_sw2=\n", 1, true), "Datei: q_sw1=n:Strom und q_sw2= (leer)")
  local w2 = { name = "Electric" }
  F.lies(w2)
  pruef(w2.cfg.sw1 == sensor and w2.cfg.swMotor and w2.cfg.swMotor:member() == 15 and w2.cfg.sw2 == nil,
    "Sensor im Schalterfeld über den Namen wieder gefunden, SF oben über member 15")
  -- Fehlgriffe: Schalter «---», Kanal mit leerem Namen, Name unbekannt, Unsinn: Feld leer, kein Fehler
  DATEI = "q_swMotor=10,999,0\nq_gas=16,99,0\nq_sw1=n:GibtsNicht\nq_sw2=abc\nq_swAnsage=1e9,x\nkapaz=2200\n"
  SPEICHER, LESE = {}, 0
  local w3 = { name = "Electric" }
  local ok = pcall(F.lies, w3)
  pruef(ok and w3.cfg.swMotor == nil and w3.cfg.gas == nil and w3.cfg.sw1 == nil and w3.cfg.sw2 == nil
    and w3.cfg.swAnsage == nil and w3.cfg.kapaz == 2200, "Fehlgriffe und Unsinn in q_-Zeilen: Feld leer, kein Fehler")
  -- Vorrang (Nachtrag 1 B): Steht ein älteres Format im Widget-Speicher (Schalter B = SA unten, Wahl leer, Merker 0),
  -- gilt es, nicht die veralteten q_-/lay-/auto-Zeilen der Datei (Schalter A = SF oben)
  local schalterB = quelle("SA\u{2193}", CATEGORY_SWITCH_POSITION, 2)
  SPEICHER, LESE = { 4 }, 0
  for i = 1, 24 do SPEICHER[#SPEICHER + 1] = (q[i] == "swMotor") and schalterB or 0 end
  SPEICHER[#SPEICHER + 1] = ""
  SPEICHER[#SPEICHER + 1] = 0
  SPEICHER[#SPEICHER + 1] = 4
  DATEI = "q_swMotor=10,15,0\nlay=SD:/scripts/studio/Y.electric.lua\nauto=1\nkapaz=3300\n"
  local w4 = { name = "Electric" }
  F.lies(w4)
  pruef(w4.cfg.swMotor == schalterB and w4.lay == "" and w4.rssiAuto == 0 and w4.cfg.kapaz == 3300,
    "älterer Widget-Speicher gilt vor den q_-/lay-/auto-Zeilen der Datei (Zahlen aus der Datei bleiben)")
  -- FORMAT 5 ohne Datei: Sensoren da, Kanäle und Schalter leer, Wahl automatisch
  SPEICHER, LESE = {}, 0
  F.schreibe(w)
  LESE, DATEI = 0, nil
  local w5 = { name = "Electric" }
  pruef(F.lies(w5) == true and w5.cfg.swMotor == nil and w5.lay == "" and w5.rssiAuto == 0, "FORMAT 5 ohne Datei: kein Absturz, Schalter leer")
end

-- unbekanntes Format: nichts übernehmen, kein Absturz
SPEICHER, LESE = { 99, quelle("X"), 99 }, 0
local w0 = { name = "Electric" }
F.lies(w0)
pruef(w0.cfg.uGes == nil, "unbekanntes Format wurde übernommen")

-- 2. Datei einer älteren Fassung
SPEICHER, LESE = {}, 0
DATEI = "# alt\nakkuart=3\nkapaz=2200\nunbekannt=5\nzelleW=abc\nd_fluege=4.00\nd_mahNull=120.00\n" ..
  "f=1,300,800,9.5,40,700,50,3.70,80,90,60\nf=2,280,750,,,,,,,,\na=3,120,200,2.1,30,500,45,3.80,70,85,70\n"
local w = { name = "Electric" }
F.lies(w)
F.flugHappen(w, 99) -- Flüge zerlegen (Häppchen-Lesen 0.12.3)
pruef(w.cfg.akkuart == 3 and w.cfg.kapaz == 2200, "alte Einstellungen verloren")
pruef(w.cfg.zelleW == 350, "unlesbarer Wert bekommt nicht den Werkwert")
pruef(w.cfg.akkuA == 20, "fehlender Wert bekommt nicht den Werkwert")
pruef(w.dauer.fluege == 4 and w.dauer.mahNull == 120, "Zähler verloren")
pruef(#w.liste == 2 and w.liste[1][3] == 800 and w.liste[2][4] == nil, "Flugliste falsch gelesen")
pruef(w.offen and w.offen[1] == 3 and w.offen[8] == 3.8, "offener Flug verloren")
-- 0.10.1: Datei von 0.9.0/0.10.0 ohne Werte für Akku 2: Akku 2 übernimmt Akkuart und Grenzen von Akku 1
SPEICHER, LESE = {}, 0
DATEI = "akkuart=3\nakkuW=40\nakkuA=20\nzelleW=310\nzelleA=290\nz2modus=2\n"
local wa = { name = "Electric" }
F.lies(wa)
pruef(wa.cfg.akkuart2 == 3 and wa.cfg.akku2W == 40 and wa.cfg.akku2A == 20 and wa.cfg.zelle2W == 310 and wa.cfg.zelle2A == 290
  and wa.cfg.z2modus == 2, "Update ohne Akku-2-Werte: Werte von Akku 1 übernommen")
DATEI = "akkuart=3\nakkuW=40\nakku2W=25\nakkuart2=1\n"
local wb = { name = "Electric" }
F.lies(wb)
pruef(wb.cfg.akku2W == 25 and wb.cfg.akkuart2 == 1 and wb.cfg.akku2A == wb.cfg.akkuA, "eigene Akku-2-Werte bleiben, fehlende = Akku 1")

-- 0.10.2: Datei, geschrieben von der Vorversion (felder.lua als 2. Argument, z. B. aus git show v0.10.1): alle
-- Einstellungen bleiben, «Gas umkehren» (gasInv) ist danach aus. Dann gasInv an: Schreiben/Lesen behält es.
if arg[2] then
  local FA = assert(loadfile(arg[2]))()
  local wv = { name = "Electric" }
  DATEI = nil
  FA.lies(wv)
  local n = 0
  for _, name in ipairs(FA.folge) do              -- jede Einstellung der Vorversion vom Werkwert weg
    local f = FA.feld(name)
    if f and f[2] == "b" then wv.cfg[name] = not wv.cfg[name] n = n + 1
    elseif f and f[2] == "z" then wv.cfg[name] = (wv.cfg[name] == f[5]) and f[6] or f[5] n = n + 1
    elseif f and f[2] == "w" then wv.cfg[name] = f[5][#f[5]][2] n = n + 1
    elseif f and f[2] == "t" then wv.cfg[name] = "ALT " .. name:upper():sub(1, 6) n = n + 1 end
  end
  pruef(FA.schreibeDatei(wv), "Vorversion: Datei nicht geschrieben")
  local wn = { name = "Electric" }
  F.lies(wn)
  local falsch = 0
  for _, name in ipairs(FA.folge) do
    local f = FA.feld(name)
    if f and f[2] ~= "q" and wn.cfg[name] ~= wv.cfg[name] then
      falsch = falsch + 1 print("  anders: " .. name .. " alt=" .. tostring(wv.cfg[name]) .. " neu=" .. tostring(wn.cfg[name]))
    end
  end
  pruef(falsch == 0, "Update von der Vorversion: " .. falsch .. " Einstellungen anders")
  if not FA.feld("gasInv") then pruef(wn.cfg.gasInv == false, "Update von der Vorversion: Gas umkehren nicht aus") end
  if not FA.feld("design") then pruef(wn.cfg.design == 1, "Update von der Vorversion: Design nicht «Wie Funke»") end
  print("Update von der Vorversion: " .. n .. " Einstellungen geändert geschrieben, " .. falsch .. " anders gelesen, gasInv=" .. tostring(wn.cfg.gasInv) .. ", design=" .. tostring(wn.cfg.design))
  wn.cfg.gasInv = true
  pruef(F.schreibeDatei(wn), "Datei mit gasInv nicht geschrieben")
  pruef(DATEI:find("\ngasInv=1\n") ~= nil, "gasInv=1 fehlt in der Datei")
  local wg = { name = "Electric" }
  F.lies(wg)
  pruef(wg.cfg.gasInv == true, "Gas umkehren geht beim Lesen verloren")
end

-- 3. Schreiben und wieder lesen ergibt dasselbe
w.akt = w.offen
pruef(F.schreibeDatei(w), "Datei nicht geschrieben")
local w2 = { name = "Electric" }
F.lies(w2)
F.flugHappen(w2, 99) -- Flüge zerlegen (Häppchen-Lesen 0.12.3)
pruef(w2.cfg.kapaz == 2200 and #w2.liste == 2 and w2.offen and w2.offen[2] == 120, "Schreiben/Lesen nicht gleich")

if not os.getenv("GEGENPROBE") then
  gegenprobe(ordner, {
    { "felder.lua", "    if model and model.dirty then pcall(model.dirty) end\n", "", "ohne model.dirty" },
    { "felder.lua", "  local alt = w.formatAlt\n", "  local alt = nil\n", "ohne Update-Absicherung" },
    { "felder.lua", "if KANAL[n] and not w.formatAlt then", "if KANAL[n] then", "ohne Vorrang des alten Widget-Speichers" },
  }, function(ok, text) pruef(ok, text) if ok then print("ok      " .. text) end end, ECHT_OPEN)
end

print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
