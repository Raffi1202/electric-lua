-- Electric: Zeichen-Baukasten im Aussehen von Heli RF (Farben, Tachos, Kacheln, Kopfzeile, Rückfrage).
-- Zeichnet nur, rechnet nichts aus. Alle Masse gehen vom Entwurf 800 x 480 aus und werden mit L.s verkleinert.
local Z = {}
local floor, max, min = math.floor, math.max, math.min

Z.C = nil       -- Farben
local SCHRIFT   -- vorhandene Schriften mit gemessener Höhe, klein nach gross
local SF_F, SF_H = {}, {}   -- 0.12.2: dasselbe flach (Schrift, Höhe je Stufe), spart Befehle im paint

-- 0.12.0: Farben nach Ethos 26.2 (gemessen 30.11.2026, «Ethos 26.2 Themefarben»), gleich in allen Luas.
-- Zwei Tabellen mit denselben Schlüsseln, nach Rolle (Schlüssel aus 0.11, nur Werte getauscht):
--   bg = Seite, kachel = Kachel, rand/linie = Rand und Linie, weiss = Haupttext, titel/neben/gelb = Nebentext
--   (gelb hat keine Ethos-Rolle), grau = inaktiv/kein Wert, spur/wahl = Fläche (leerer Balken, Auswahl),
--   blau/hblau/akzent = Akzent (Fläche, Rand, Bogen; kein Info-Blau mehr), gruen/orange/rot = Flächen,
--   sGruen/sOrange/sRot = farbige SCHRIFT (hell dunklere Töne, 4,9/5,0/5,7:1 auf der Kachel; dunkel = Flächen),
--   titelAlarm = Titel einer Alarmkachel (dunkel Haupttext, weil Rot klein im Dunkeln zu schwach ist),
--   dunkel = Schrift auf Grün/Orange/Akzent (schwarz), auf = Schrift auf Rot (dunkel schwarz, hell weiss),
--   aufOrange = Schrift auf oranger Kopfzeile (schwarz), grundHinweis/hinweisSchrift = Studio-Hinweis im Kopf.
--   Die Schriftfarbe wird beim Aufruf direkt übergeben (keine Suche je Text im paint).
Z.hell = false
Z.gen = 1       -- 0.11.1: Zähler der Designwechsel; Studio-Farben gelten für t.g == Z.gen
local function tabelle(hell)
  local R = lcd.RGB
  local gruen, orange, rot = R(139, 194, 24), R(238, 93, 0), R(230, 32, 24)
  local t
  if hell then
    local akzent, neben, flaeche, rand = R(238, 93, 0), R(115, 117, 115), R(205, 202, 205), R(164, 161, 164)
    t = {
      bg = R(238, 238, 246), kachel = R(213, 214, 213), rand = rand, linie = rand,
      weiss = R(90, 85, 90), titel = neben, grau = R(148, 145, 148), dunkelgrau = neben,
      spur = flaeche, gelb = neben, hblau = akzent, blau = akzent,
      orange = orange, rot = rot, gruen = gruen, akzent = akzent,
      dunkel = R(0, 0, 0), wahl = flaeche, auf = R(255, 255, 255), grundHinweis = flaeche,
      neben = neben, aufOrange = R(0, 0, 0), hinweisSchrift = R(154, 52, 18),
      sGruen = R(22, 101, 52), sOrange = R(154, 52, 18), sRot = R(153, 27, 27), titelAlarm = R(153, 27, 27),
      abdunkeln = R(90, 85, 90, 0.35),
    }
  else
    local akzent, neben, flaeche, rand = R(255, 178, 57), R(180, 178, 180), R(41, 48, 57), R(65, 76, 82)
    t = {
      bg = R(16, 16, 16), kachel = R(24, 32, 41), rand = rand, linie = rand,
      weiss = R(255, 255, 255), titel = neben, grau = R(148, 145, 148), dunkelgrau = neben,
      spur = flaeche, gelb = neben, hblau = akzent, blau = akzent,
      orange = orange, rot = rot, gruen = gruen, akzent = akzent,
      dunkel = R(0, 0, 0), wahl = flaeche, auf = R(0, 0, 0), grundHinweis = flaeche,
      neben = neben, aufOrange = R(0, 0, 0), hinweisSchrift = akzent,
      sGruen = gruen, sOrange = orange, sRot = rot, titelAlarm = R(255, 255, 255),
      abdunkeln = R(0, 0, 0, 0.6),
    }
  end
  -- 0.14.0: Namen, die kopf.lua (gemeinsame Kopfleiste) erwartet
  t.panel, t.dim, t.text, t.aufRot = t.kachel, t.neben, t.weiss, t.auf
  return t
end
-- 0.11.2: Z.CD = dunkle Tabelle als eigene Tabelle, immer vorhanden: Plätze mit eigenem dunklem Hintergrund zeichnen
-- auch im hellen Design damit (Titel, Nebentext, Grundfarbe des Werts)
local function farben(hell)
  local t = tabelle(hell)
  if not Z.CD then Z.CD = tabelle(false) end
  if Z.C then for k, v in pairs(t) do Z.C[k] = v end else Z.C = t end   -- gleiche Tabelle behalten (Verweise bleiben)
end

-- Design setzen (true = hell). Gibt true zurück, wenn sich etwas geändert hat.
function Z.design(hell)
  hell = hell == true
  if Z.C and Z.hell == hell then return false end
  Z.hell = hell
  Z.gen = Z.gen + 1
  farben(hell)
  return true
end

-- 0.11.1: Farbe {r, g, b} aus der Studio-Datei für das aktuelle Design, Ergebnis in t.c (gültig für t.g == Z.gen).
-- Gemeinsame Regel aller Luas, nur im hellen Design: L = (0,299 R + 0,587 G + 0,114 B) / 255; fast weiss oder grau
-- (L >= 0,85 und max - min <= 24) wird Text R(24, 29, 36), sonst ab L >= 0,6 derselbe Farbton auf L = 0,45 abgedunkelt.
-- Dunklere Farben bleiben. roh = true: unverändert (0.11.2: Hintergrund eines Platzes und alle Schriftfarben eines
-- Platzes mit eigenem Hintergrund). Nur im wakeup aufrufen, nie im paint.
function Z.studioFarbe(t, roh)
  local r, g, b = t[1], t[2], t[3]
  if Z.hell and not roh then
    local l = (0.299 * r + 0.587 * g + 0.114 * b) / 255
    if l >= 0.85 and max(r, g, b) - min(r, g, b) <= 24 then r, g, b = 24, 29, 36
    elseif l >= 0.6 then
      local k = 0.45 / l
      r, g, b = floor(r * k + 0.5), floor(g * k + 0.5), floor(b * k + 0.5)
    end
  end
  t.c, t.g = lcd.RGB(r, g, b), Z.gen
  return t.c
end

local function schriften()
  SCHRIFT = {}
  local kand = { FONT_XXS, FONT_XS, FONT_S, FONT_STD, FONT_L, FONT_XL, FONT_XXL }
  for i = 1, 7 do
    local f = kand[i]
    if f ~= nil then
      lcd.font(f)
      local _, h = lcd.getTextSize("0")
      local n = #SCHRIFT
      if n == 0 or h > SCHRIFT[n][2] then SCHRIFT[n + 1] = { f, h } SF_F[n + 1], SF_H[n + 1] = f, h end
    end
  end
end

-- Aufteilung für eine Fenstergrösse (wird im Kern je Grösse einmal gerechnet und gemerkt).
function Z.layout(W, H)
  if not Z.C then farben(Z.hell) end
  if not SCHRIFT then schriften() end
  -- Kompaktansicht: flaches Fenster (Ethos-Layout mit Kopf- und Fussleiste, X18RS 784 × 316 gemessen 20.11.2026)
  -- oder ein Fenster unter 400 × 250. Alles wird dann mit 0,72 der Fenstergrösse gezeichnet (wie im Konzept).
  local kompakt = H < W * 0.5 or W < 400 or H < 250
  local s = kompakt and min(W / 784, H / 316) * 0.72 or min(W / 800, H / 480)
  local klasse = W >= 700 and "L" or (W >= 560 and "M" or "S")
  local L = { W = W, H = H, s = s, klasse = klasse, klein = klasse == "S", kompakt = kompakt }
  L.tipp = 32                      -- Pixel: antippbare Flächen sind nie niedriger
  L.kh = floor((kompakt and 47 or 56) * s)   -- Kopfzeile (kompakt: schmale Leiste, 33 px bei 784 × 316)
  L.gp = max(3, floor(8 * s))      -- Abstand zwischen Kacheln
  L.y0 = L.kh + L.gp
  if not kompakt then              -- 0.13.0 (Bauart 1): Statusleiste und Meldezeile wie Glider
    L.sb = floor(44 * s)           -- Statusleiste
    L.top = L.sb + floor(6 * s)    -- Oberkante der Meldezeile
    L.mh = floor(26 * s)           -- Höhe der Meldezeile
    L.y0 = L.top + L.mh + L.gp     -- Oberkante der Kacheln
  end
  L.fi = {}
  return L
end

local function stufe(L, gr)
  local i = L.fi[gr]
  if i then return i end
  local ziel = gr * 1.25 * L.s + 0.5
  i = 1
  for k = 2, #SCHRIFT do
    if SCHRIFT[k][2] <= ziel then i = k end
  end
  L.fi[gr] = i
  return i
end

-- Text mit senkrechter Mitte ym. ausr: LEFT / RIGHT / CENTERED. maxB: passt der Text nicht, wird die Schrift
-- kleiner. fett: zweimal mit 1 Pixel Versatz. Rückgabe: Breite, Höhe.
-- 0.12.2: weniger Befehle (Stufe aus L.fi direkt, flache Schrifttabellen, ausr/x nur einmal)
function Z.text(L, x, ym, t, gr, farbe, ausr, maxB, fett)
  if t == nil then return 0, 0 end
  if type(t) ~= "string" then t = tostring(t) end
  local i = L.fi[gr] or stufe(L, gr)
  local l = lcd
  l.font(SF_F[i])
  local b = l.getTextSize(t)
  if maxB then
    while b > maxB and i > 1 do
      i = i - 1
      l.font(SF_F[i])
      b = l.getTextSize(t)
    end
  end
  l.color(farbe)
  local h = SF_H[i]
  local y, a = floor(ym - h / 2), ausr or LEFT
  x = floor(x)
  l.drawText(x, y, t, a)
  if fett then l.drawText(x + 1, y, t, a) end
  return b, h
end

function Z.breite(L, t, gr)
  lcd.font(SF_F[L.fi[gr] or stufe(L, gr)])
  return (lcd.getTextSize(t))
end

function Z.rechteck(x, y, b, h, farbe)
  if b < 1 or h < 1 then return end
  local l = lcd
  l.color(farbe)
  l.drawFilledRectangle(floor(x), floor(y), floor(b + 0.5), floor(h + 0.5))
end

-- Rechteck mit runden Ecken (Ethos kennt keines: zwei Rechtecke und vier Kreise).
function Z.rund(x, y, b, h, r, farbe)
  x, y, b, h, r = floor(x), floor(y), floor(b), floor(h), floor(r)
  if b < 1 or h < 1 then return end
  local l = lcd                                    -- 0.14.0: lokale Namen (Befehlsgrenze paint mit Kopfleiste)
  l.color(farbe)
  if r * 2 + 1 > h then r = floor((h - 1) / 2) end
  if r * 2 + 1 > b then r = floor((b - 1) / 2) end
  local rect = l.drawFilledRectangle
  if r < 2 then
    rect(x, y, b, h)
    return
  end
  rect(x + r, y, b - 2 * r, h)
  rect(x, y + r, b, h - 2 * r)
  local k, xr, yr, x2, y2 = l.drawFilledCircle, x + r, y + r, x + b - r - 1, y + h - r - 1
  k(xr, yr, r)
  k(x2, yr, r)
  k(xr, y2, r)
  k(x2, y2, r)
end

-- Kachel wie Heli RF; randFarbe gesetzt = dicker Rahmen (Alarm)
function Z.kachel(L, x, y, b, h, randFarbe)
  local s, C = L.s, Z.C
  local r = 6 * s
  Z.rund(x, y, b, h, r, randFarbe or C.rand)
  -- 0.12.2: Innenfläche ohne Kreise, nur zwei Rechtecke mit 2 Pixel abgeschrägten Ecken (liegt innerhalb des
  -- runden Rands; spart vier Kreise je Kachel)
  local d = randFarbe and max(2, floor(3 * s)) or max(1, floor(1.5 * s))
  local l = lcd                                    -- wie Z.innen, hier ausgeschrieben (spart den Aufruf)
  x, y, b, h = floor(x) + d, floor(y) + d, floor(b) - 2 * d, floor(h) - 2 * d
  if b < 5 or h < 5 then return end
  l.color(C.kachel)
  l.drawFilledRectangle(x + 2, y, b - 4, h)
  l.drawFilledRectangle(x, y + 2, b, h - 4)
end

-- 0.12.2: Innenfläche einer Kachel mit Rand d: zwei Rechtecke, Ecken 2 Pixel abgeschrägt
function Z.innen(x, y, b, h, d, farbe)
  local l = lcd
  x, y, b, h = floor(x) + d, floor(y) + d, floor(b) - 2 * d, floor(h) - 2 * d
  if b < 5 or h < 5 then return end
  l.color(farbe)
  l.drawFilledRectangle(x + 2, y, b - 4, h)
  l.drawFilledRectangle(x, y + 2, b, h - 4)
end

-- Kreisbogen; Winkel in Grad, 0 = oben, im Uhrzeigersinn. Geht auch über 360 hinaus.
function Z.bogen(cx, cy, r1, r2, a0, a1, farbe)
  if a1 <= a0 then return end
  lcd.color(farbe)
  cx, cy, r1, r2 = floor(cx), floor(cy), floor(r1), floor(r2)
  if a0 >= 360 then a0, a1 = a0 - 360, a1 - 360 end
  if a1 > 360 then
    lcd.drawAnnulusSector(cx, cy, r1, r2, a0, 360)
    lcd.drawAnnulusSector(cx, cy, r1, r2, 0, a1 - 360)
  else
    lcd.drawAnnulusSector(cx, cy, r1, r2, a0, a1)
  end
end

-- Zahl mit dez Stellen: deutsch mit Komma, englisch mit Punkt. nil bleibt nil.
function Z.zahl(x, dez)
  if x == nil then return nil end
  local t = string.format("%." .. (dez or 0) .. "f", x)
  if t == "-0" then t = "0" end
  if dez and dez > 0 then
    local a, b = t:match("^(-?%d+)%.(%d+)$")
    if a and not Z.punkt then t = a .. "," .. b end
  end
  return t
end

-- 0.12.0: Tausendertrennung ab 10 000, deutsch mit Apostroph («12'400»), englisch ohne. nil bleibt nil.
function Z.tsd(t)
  if t == nil or Z.punkt then return t end
  local z = t:match("^-?(%d+)")
  if z and #z >= 5 then
    local n
    repeat t, n = t:gsub("^(-?%d+)(%d%d%d)", "%1'%2") until n == 0
  end
  return t
end

-- Sekunden als m:ss oder h:mm:ss.
function Z.zeit(sek)
  if sek == nil then return nil end
  local n = floor(sek)
  if n < 0 then n = 0 end
  if n >= 3600 then return string.format("%.0f:%02.0f:%02.0f", n // 3600, (n % 3600) // 60, n % 60) end
  return string.format("%.0f:%02.0f", n // 60, n % 60)
end

function Z.grund(L)
  lcd.color(Z.C.bg)
  lcd.drawFilledRectangle(0, 0, L.W, L.H)
end

-- Kurzer waagrechter Strich für «kein Wert». gr = Entwurfsgrösse.
function Z.strich(L, x, ym, gr, farbe, ausr)
  local b = floor(gr * 0.7 * L.s + 0.5)
  local d = max(2, floor(gr * 0.09 * L.s + 0.5))
  if ausr == CENTERED then x = x - b / 2 elseif ausr == RIGHT then x = x - b end
  Z.rechteck(x, ym - d / 2, b, d, farbe or Z.C.grau)
  return b
end

-- Text oder, wenn t nil ist, ein Strich. Jeder Messwert wird mit Z.wert gezeichnet.
function Z.wert(L, x, ym, t, gr, farbe, ausr, maxB, fett)
  if t == nil then return Z.strich(L, x, ym, gr, Z.C.grau, ausr) end
  return Z.text(L, x, ym, t, gr, farbe, ausr, maxB, fett)
end

local function stufenFarbe(st, sonst)
  if st == 2 then return Z.C.rot end
  if st == 1 then return Z.C.orange end
  return sonst
end
Z.stufenFarbe = stufenFarbe
-- 0.12.0: dasselbe als Schriftfarbe (Werte in Rot/Orange)
local function stufenSchrift(st, sonst)
  if st == 2 then return Z.C.sRot end
  if st == 1 then return Z.C.sOrange end
  return sonst
end
Z.stufenSchrift = stufenSchrift

-- Tacho-Kachel wie Heli RF: Bogen über 270°, unten 90° offen.
-- k = { titel, wert, einheit, anteil, farbe, unten, untenFarbe, st, akzent }
function Z.ring(L, x, y, b, h, k)
  local C, s = Z.C, L.s
  local alarm = k.st == 2
  Z.kachel(L, x, y, b, h, alarm and C.rot or nil)
  Z.rechteck(x + 8 * s, y, b - 16 * s, max(2, floor(2 * s)), alarm and C.rot or (k.akzent or C.akzent))
  -- B9: in sehr kleinen Teilfeldern ist die Schrift höher als 17 * s; Titel und Zusatz bekommen dann ihre eigene Höhe
  -- (sonst liegt der Titel auf Rahmen und Bogen). Bei normaler Grösse bleibt alles wie bisher.
  local fh = SF_H[L.fi[14] or stufe(L, 14)]
  local ty = max(17 * s, fh / 2 + 3)
  local r = min(b * 0.42, h * 0.33)
  Z.text(L, x + b / 2, y + ty, k.titel, 14, alarm and C.titelAlarm or C.titel, CENTERED, b - 12 * s)
  local cx, cy, ra, ri = x + b / 2, y + ty + max(14 * s, fh / 2 + 3) + r + 4 * s, r, r - 12 * s
  Z.bogen(cx, cy, ri, ra, 225, 495, C.spur)
  if k.anteil and k.anteil > 0 then Z.bogen(cx, cy, ri, ra, 225, 225 + min(1, k.anteil) * 270, k.farbe or C.gruen) end
  local gr = (k.wert and #k.wert > 3) and 34 or 42
  local _, hw = Z.wert(L, cx, cy - 6 * s, k.wert, gr, stufenSchrift(k.st, C.weiss), CENTERED, 2 * ri - 10 * s, true)
  Z.text(L, cx, cy - 6 * s + max(hw or 0, 20 * s) / 2 + 8 * s, k.einheit, 9, C.titel, CENTERED, 2 * ri - 10 * s, true)
  if k.unten then
    Z.text(L, x + b / 2, y + h - ty, k.unten, 14, k.untenFarbe or C.weiss, CENTERED, b - 12 * s, true)
  else
    Z.strich(L, x + b / 2, y + h - ty, 14, C.grau, CENTERED)
  end
end

-- Kleine Kachel wie Heli RF: Titel oben links, Wert gross rechts, Zusatz klein rechts unten.
-- k = { titel, wert, zusatz, farbe, st, links (kleiner Text unten links), linksFarbe, gr (Schrift des Werts),
--       balken (Anteil 0 … 1: Balken unten), balkenFarbe }
function Z.feld(L, x, y, b, h, k)
  local C, s = Z.C, L.s
  local alarm = k.st == 2
  Z.kachel(L, x, y, b, h, alarm and C.rot or nil)
  Z.rechteck(x, y + 6 * s, max(2, floor(4 * s)), h - 12 * s, stufenFarbe(k.st, C.akzent))
  local ty = max(16 * s, SF_H[L.fi[14] or stufe(L, 14)] / 2 + 3)       -- B9: Titel nie auf dem oberen Rand
  Z.text(L, x + 14 * s, y + ty, k.titel, 14, alarm and C.titelAlarm or C.titel, LEFT, b - 22 * s)
  -- 0.14.1: Kompaktansicht: das Feld ist zu niedrig für Zahl und Balken übereinander. Balken links unten wie im
  -- Feld Zelle, Zahl in normaler Grösse rechts; Zahl und Zusatz enden links vor dem Balken (keine Überlappung).
  local kb = k.balken and L.kompakt and b * (L.klein and 0.34 or 0.40)
  local rb = kb and b - kb - 32 * s or b - 24 * s
  Z.wert(L, x + b - 10 * s, y + h * ((k.balken and not kb) and 0.42 or 0.50), k.wert, kb and 34 or k.gr or 34, stufenSchrift(k.st, k.farbe or C.weiss), RIGHT, rb, true)
  if kb then
    local bh = max(7, floor(10 * s))
    local by = y + h - 15 * s - bh / 2
    Z.rund(x + 14 * s, by, kb, bh, 2 * s, C.spur)
    local f = max(0, min(1, k.balken))
    if f > 0 then Z.rund(x + 14 * s, by, max(2, kb * f), bh, 2 * s, stufenFarbe(k.st, k.balkenFarbe or C.hblau)) end
  elseif k.balken then                                   -- grosses Feld: Balken über dem Zusatz
    local bh = max(6, floor(12 * s))
    local by = y + h - 34 * s - bh
    Z.rund(x + 14 * s, by, b - 28 * s, bh, 3 * s, C.spur)
    local f = max(0, min(1, k.balken))
    if f > 0 then Z.rund(x + 14 * s, by, max(2, (b - 28 * s) * f), bh, 3 * s, stufenFarbe(k.st, k.balkenFarbe or C.hblau)) end
  end
  if k.zusatz then Z.text(L, x + b - 10 * s, y + h - 15 * s, k.zusatz, 12, k.zusatzFarbe or C.titel, RIGHT, kb and rb or k.links and b * 0.5 or b - 24 * s) end
  if k.links then Z.text(L, x + 14 * s, y + h - 15 * s, k.links, 12, k.linksFarbe or C.gelb, LEFT, b * 0.45, true) end
end

-- Antippbare Fläche merken (beim Zeichnen); der Kern prüft damit die Berührungen.
function Z.ziel(w, id, x, y, b, h, arg)
  local n = (w.nZiele or 0) + 1
  w.nZiele = n
  local z = w.ziele[n] or {}
  z.id, z.x, z.y, z.b, z.h, z.arg = id, x, y, b, h, arg
  w.ziele[n] = z
end

-- Knopf mit Rand oder gefüllt; meldet seine Fläche als Ziel.
function Z.knopf(w, L, id, x, y, b, h, t, farbe, voll, gr, textFarbe, arg)
  local C, s = Z.C, L.s
  if voll then
    Z.rund(x, y, b, h, 6 * s, farbe)
  else
    Z.rund(x, y, b, h, 6 * s, farbe)
    local d = max(1, floor(1.5 * s))
    Z.rund(x + d, y + d, b - 2 * d, h - 2 * d, 6 * s - d, C.kachel)
  end
  Z.text(L, x + b / 2, y + h / 2, t, gr or 15, voll and C.dunkel or (textFarbe or farbe), CENTERED, b - 10 * s, true)
  if id then Z.ziel(w, id, x, y, b, h, arg) end
end

-- 0.14.0: Kopfleiste im Vollbild = kopf.lua (gemeinsam für alle Luas, wählbar). Hier nur, was kopf.lua von
-- zeichnen.lua erwartet (Z.pille, Z.kurz) und der Grund «Standardanzeige trotz Studio-Datei» in der Meldezeile.
local ZUSTAND_FARBE = { ok = "gruen", warnung = "orange", alarm = "rot" }
function Z.pille(L, x, y, b, h, t, farbe, voll, gr, tf)
  local C = Z.C
  Z.rund(x, y, b, h, h / 2, farbe)
  if not voll then Z.rund(x + 2, y + 2, b - 4, h - 4, h / 2 - 2, C.kachel) end
  Z.text(L, x + b / 2, y + h / 2, t, gr, voll and (farbe == C.rot and C.auf or C.dunkel) or tf or farbe, CENTERED, b - h * 0.3)
end
local pilleB1 = Z.pille

-- Text auf n Bytes kürzen (UTF-8 bleibt ganz), mit Punkt
function Z.kurz(t, n)
  if type(t) ~= "string" or #t <= n then return t end
  local i = n
  while i > 0 and t:byte(i + 1) and t:byte(i + 1) >= 128 and t:byte(i + 1) < 192 do i = i - 1 end
  local k = t:sub(1, i):gsub("[%s%-]+$", "")
  return k .. "."
end

-- 0.14.1: Warnung/Alarm und Studio-Hinweis/-Grund zugleich: links der Alarm (volle Schrift, mindestens die halbe Breite),
-- rechts daneben der Hinweis (Schrift darf kleiner werden). Passt der Hinweis nicht ganz daneben, steht der Alarm
-- allein. Der Alarm wird nie gekürzt oder verdrängt. Rückgabe true = gezeichnet.
function Z.geteilt(L, x, y, b, h, r, at, af, atf, ht)
  local C, s = Z.C, L.s
  local ab, pad = max(4, floor(6 * s)), 12 * s
  local bt = Z.breite(L, at, 16) + 2 * pad
  local ba = max(bt, b * 0.5)
  if Z.breite(L, ht, 1) + 2 * pad > b - ba - ab then ht = ht:gsub(" %(.*%)$", "") end
  local hb = Z.breite(L, ht, 1) + 2 * pad
  if ba + ab + hb > b then                               -- schmales Display: Alarm nur so breit wie sein Text
    ba = max(bt, b - ab - hb)
    if ba + ab + hb > b then return false end
  end
  local bh = b - ba - ab
  Z.rund(x, y, ba, h, r, af)
  Z.text(L, x + ba / 2, y + h / 2, at, 16, atf, CENTERED, ba - pad)
  Z.rund(x + ba + ab, y, bh, h, r, C.grundHinweis)
  Z.text(L, x + ba + ab + bh / 2, y + h / 2, ht, 16, C.hinweisSchrift, CENTERED, bh - pad)
  return true
end

-- Vollbild: Meldezeile geteilt, wenn eine Warnung/ein Alarm und ein Studio-Hinweis (oder der Grund der
-- Standardanzeige) zugleich anstehen; sonst zeichnet kopf.lua die Zeile wie bisher
function Z.meldungGeteilt(w, L)
  local hw = w.sHinweis or w.kopfGrund
  if (w.nAktiv or 0) == 0 or not hw or not w.meldText then return false end
  local C = Z.C
  return Z.geteilt(L, L.gp, L.top, L.W - 2 * L.gp, L.mh, 8 * L.s, w.meldText, w.stufe == 2 and C.rot or C.orange,
    w.stufe == 2 and C.aufRot or C.dunkel, hw)
end

-- Meldezeile, wenn kopf.lua nichts zeigt (keine Warnung, kein Hinweis): Studio-Hinweis bzw. Grund der Standardanzeige
function Z.meldungRest(w, L)
  if (w.nAktiv or 0) > 0 or w.hinweis then return end
  local mt = w.sHinweis or w.kopfGrund
  if not mt then return end
  local C, s, W = Z.C, L.s, L.W
  if Z.breite(L, mt, 16) > W - 2 * L.gp - 16 * s then mt = mt:gsub(" %(.*%)$", "") end
  Z.rund(L.gp, L.top, W - 2 * L.gp, L.mh, 8 * s, C.grundHinweis)
  Z.text(L, W / 2, L.top + L.mh / 2, mt, 16, C.hinweisSchrift, CENTERED, W - 2 * L.gp - 16 * s)
end

-- 0.13.0 (Bauart 1): Kompaktleiste wie Glider (kompakt.lua leiste): links Flugzeit, rechts Empfang, dazwischen
-- Pillen Zustand / Flugphase / Motor; eine Warnung, ein Alarm oder ein Hinweis ersetzt die Pillen.
local function leisteB1(w, L)
  local C, s, W, T, v = Z.C, L.s, L.W, w.T, w.v
  local sb = L.kh
  Z.rechteck(0, 0, W, sb, C.kachel)
  local x = 8 * s
  local a = w.akt
  local zt = Z.zeit(a and a[2] or 0)
  Z.text(L, x, sb / 2, zt, 22, C.weiss, LEFT)
  x = x + Z.breite(L, zt, 22) + 12 * s
  local rt = v.empT                                      -- 10.12.2026: «VFR 97 %», sonst «RSSI 80 dB», immer beschriftet
  local rb = 0
  if rt then
    rb = Z.breite(L, rt, 16)
    Z.text(L, W - 8 * s, sb / 2, rt, 16, C.weiss, RIGHT)
  end
  local rest = W - 8 * s - rb - 12 * s
  local ph = max(18, floor(sb - 10 * s))
  local py = floor((sb - ph) / 2)
  local gr = ph * 0.92 / (1.25 * s)
  local mt, mf, tf
  local hw = w.sHinweis or w.kopfGrund
  if w.stufe > 0 and w.meldText then
    mt, mf, tf = w.meldText, w.stufe == 2 and C.rot or C.orange, w.stufe == 2 and C.auf or C.dunkel
    -- 0.14.1: Studio-Hinweis bzw. Grund der Standardanzeige neben dem Alarm statt unsichtbar
    if hw and rest - x > 40 and Z.geteilt(L, x, py, rest - x, ph, ph / 2, mt, mf, tf, hw) then return end
  elseif w.hinweis then
    mt, mf, tf = w.hinweis, C.blau, C.dunkel
  elseif hw then
    mt, mf, tf = hw, C.grundHinweis, C.hinweisSchrift
    if Z.breite(L, mt, 16) > rest - x - 12 * s then mt = mt:gsub(" %(.*%)$", "") end
  end
  if mt and rest - x > 40 then
    Z.rund(x, py, rest - x, ph, ph / 2, mf)
    Z.text(L, x + (rest - x) / 2, sb / 2, mt, 16, tf, CENTERED, rest - x - 12 * s)
    return
  end
  local ab = max(4, floor(6 * s))
  local function pille(t, fb, voll, mind, tf2)
    local b = max(mind or 0, Z.breite(L, t, gr) + ph * 0.8)
    if x + b > rest then b = rest - x end
    if b < ph * 1.5 then return end
    pilleB1(L, x, py, b, ph, t, fb, voll, gr, tf2)
    x = x + b + ab
  end
  pille(T[w.zustand] or "", C[ZUSTAND_FARBE[w.zustand] or "grau"], true, 80 * s)
  if v.phaseName then pille(v.phaseName, C.hblau, false, nil, C.weiss) end
  if w.schalterModus then
    if v.motorAus == false then pille(T.scharf, C.blau, true) else pille(T.motorAus, C.gruen, false) end
  end
end

-- Kompaktleiste (bleibt wie 0.13.0); im Vollbild zeichnet kern.lua die Kopfleiste mit kopf.lua
function Z.kopf(w, L)
  if L.kompakt then return leisteB1(w, L) end
end

-- Studio-Hinweis (Lua-Studio-Format v1): ein Band unten, 24 Pixel hoch, dunkel, über den Plätzen; danach «!» oben
-- rechts bis zum nächsten Modellwechsel
function Z.studioHinweis(w, L)
  if not w.sAusruf then return end
  local C, W, H = Z.C, L.W, L.H
  if w.sHinweis or w.kopfGrund or not L.kompakt then return end   -- steht in der Kopf-/Meldezeile (Z.kopf)
  do
    local r = 9
    local ym = max(r + 2, floor(L.kh / 2))
    lcd.color(C.orange)
    lcd.drawFilledCircle(W - r - 3, ym, r)
    Z.text(L, W - r - 3, ym, "!", 14, C.dunkel, CENTERED, nil, true)
  end
end

-- Kurzer Hinweis in der Akzentfarbe unten über der Seite (3 s)
function Z.hinweis(w, L)
  if not w.hinweis or not L.kompakt then return end   -- 0.13.0: im Vollbild in der Meldezeile (Z.kopf)
  -- B5: in der Kompaktleiste steht der Hinweis schon (leisteB1); die Pille nur, wenn dort ein Alarm/eine Warnung steht
  if not (w.stufe > 0 and w.meldText) then return end
  local C, s, W, H = Z.C, L.s, L.W, L.H
  local h = max(36 * s, 26)
  local b = min(W - 16, Z.breite(L, w.hinweis, 16) + 40 * s)
  Z.rund((W - b) / 2, H - h - 10 * s, b, h, 8 * s, C.blau)
  Z.text(L, W / 2, H - h / 2 - 10 * s, w.hinweis, 16, C.dunkel, CENTERED, b - 16 * s, true)
end

-- Rückfragen: Titel, Zeile, Text Ja, Ziel Ja, Text Nein, Ziel Nein (Namen aus texte.lua)
local DIALOG = {
  flug = { "qFlug", "qFlugZ", "jaFlug", "ja_flug", "neinFlug", "nur_pause" },
  auf0 = { "qAuf0", "qAuf0Z", "jaAuf0", "ja_auf0", "abbrechen", "abbrechen" },
  loeschen = { "qLoeschen", "qLoeschenZ", "jaLoeschen", "ja_loeschen", "abbrechen", "abbrechen" },
  liste = { "qListe", "qListeZ", "jaLoeschen", "ja_liste", "abbrechen", "abbrechen" },
}

function Z.dialog(w, L)
  local d = DIALOG[w.dialog]
  if d == nil then
    w.dialog = nil
    return
  end
  local C, s, W, H, T = Z.C, L.s, L.W, L.H, w.T
  lcd.color(C.abdunkeln)
  lcd.drawFilledRectangle(0, 0, W, H)
  local b, h = min(W - 16, max(470 * s, 400)), max(200 * s, 140)
  local x, y = (W - b) / 2, (H - h) / 2
  Z.rund(x, y, b, h, 12 * s, C.hblau)
  Z.rund(x + 2, y + 2, b - 4, h - 4, 11 * s, C.bg)
  local titel = T[d[1]]
  if w.dialog == "loeschen" then titel = string.format(titel, tostring(w.wahl or "")) end
  Z.text(L, W / 2, y + 44 * s, titel, 26, C.weiss, CENTERED, b - 30 * s, true)
  local zeile = T[d[2]]
  if w.dialog == "flug" then
    local a = w.akt or {}
    local t = Z.zeit(a[2] or 0)
    if a[3] then t = t .. ", " .. string.format("%.0f", a[3]) .. " mAh" end
    if a[4] then t = t .. ", " .. Z.zahl(a[4], 1) .. " Wh" end
    zeile = string.format(zeile, t)
  end
  Z.text(L, W / 2, y + 84 * s, zeile, 15, C.titel, CENTERED, b - 30 * s)
  local kb, kh = (b - 66 * s) / 2, max(46 * s, L.tipp)
  local ky = y + h - kh - 20 * s
  Z.ziel(w, "aussen", 0, 0, W, H)                 -- solange die Frage offen ist, wirkt sonst nichts
  Z.knopf(w, L, d[6], x + 22 * s, ky, kb, kh, T[d[5]], C.akzent, false, 15, C.weiss)
  Z.knopf(w, L, d[4], x + 44 * s + kb, ky, kb, kh, T[d[3]], C.gruen, true, 15, nil, w.dialog == "loeschen" and w.wahl or nil)
end

return Z
