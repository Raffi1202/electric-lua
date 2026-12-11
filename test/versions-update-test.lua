-- Electric: Update-Test von Version zu Version (0.14.0, Muster Glider): Einstellungen, Sensoren und Flugliste mit der Vorversion schreiben und mit der aktuellen
-- Fassung lesen. Der Widget-Speicher arbeitet wie Ethos nach Reihenfolge der Aufrufe (nicht nach Namen), die Datei
-- daten/<Modell>.txt nach Namen. Jede Einstellung bekommt einen Wert ungleich dem Werk, damit ein Verlust auffällt.
-- Neue Einstellungen der aktuellen Fassung (z. B. Kopfleiste kp1..kf3) müssen mit dem Werk starten.
-- Aufruf im Repo-Ordner (voller Git-Clone mit Tags, Befehl git und tar nötig):
--   lua test/versions-update-test.lua                 -> Vorversion = letzter veröffentlichter Tag, Neu = src/electric
--   lua test/versions-update-test.lua <Tag>           -> Vorversion = dieser Tag, z. B. v0.14.0
--   lua test/versions-update-test.lua <alt/src/electric> <neu/src/electric>   -> zwei vorhandene Ordner
local altOrdner, neuOrdner = arg[1], arg[2]
if neuOrdner == nil then
  local tag = arg[1]
  if tag == nil then
    local p = io.popen("git describe --tags --abbrev=0 2>/dev/null")
    tag = p and p:read("l")
    if p then p:close() end
  end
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
system = { getSource = function() return nil end, getSources = function() return {} end, getVersion = function() return {} end }
os.mkdir = function() return true end
local function quelle(name) return { value = function() return 1 end, name = name } end

local function lade(ordner)
  local M = assert(loadfile(ordner .. "/felder.lua"))()
  M.datei = function() return TMP .. "/daten/Upd.txt" end
  return M
end

-- 1 Vorversion: alle Einstellungen abweichend vom Werk, alle Quellen belegt, 20 Flüge, laufender Flug
local A = lade(altOrdner)
local w = { name = "Upd", cfg = A.standard(), dauer = { fluege = 21, mnr = 7 }, liste = {}, lay = "SD:/scripts/studio/x.electric.lua" }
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
    if not (type(x) == "table" and x.name == n) then melde("Quelle verloren: " .. n) end
  elseif x ~= v then
    melde(string.format("Einstellung verloren: %s alt %s neu %s", n, tostring(v), tostring(x)))
  end
end
if r.lay ~= w.lay then melde("Wahl Studio-Layout verloren") end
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

-- 3 Rundlauf der aktuellen Fassung, dann Rückweg: die Vorversion liest, was die aktuelle schrieb (Sensoren bleiben)
band = {}
N.schreibe(r)
assert(N.schreibeText(N.zeilen(r)), "aktuell: Datei nicht geschrieben")
pos = 0
local r2 = { name = "Upd", cfg = N.standard() }
N.lies(r2)
for n, v in pairs(r.cfg) do
  if type(v) ~= "table" and r2.cfg[n] ~= v then melde("Rundlauf: " .. n) end
end
pos = 0
-- Rückweg nur, wenn die Vorversion das aktuelle Speicherformat kennt. Ein höheres Format (neues Feld am Ende, z. B.
-- FORMAT 4 seit 10.12.2026) liest eine ältere Fassung nicht; das ist gewollt, die Wege nach oben bleiben geprüft.
if A.FORMATE and A.FORMATE[N.FORMAT] then
  local r3 = { name = "Upd", cfg = A.standard() }
  A.lies(r3)
  for n, v in pairs(soll) do
    if type(v) == "table" and not (type(r3.cfg[n]) == "table" and r3.cfg[n].name == n) then melde("Rückweg: Quelle verloren " .. n) end
  end
else
  print("Rückweg entfällt: Vorversion kennt Speicherformat " .. tostring(N.FORMAT) .. " nicht (gewollt)")
end

os.execute('rm -rf "' .. TMP .. '"')
if ARCHIV then os.execute('rm -rf "' .. ARCHIV .. '"') end
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
