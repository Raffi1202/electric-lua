-- Electric: zeichnet die Plätze einer Ansicht aus der Studio-Datei (Lua-Studio-Format v1, Abschnitte 6.3 und 7).
-- Wird nur geladen, wenn zur Fenstergrösse eine Studio-Ansicht passt. Rechnet nichts aus: Werte kommen aus
-- studio.lua (M.wert), Zustände aus den Grenzen (kern.lua bzw. studio.lua), Min/Max/Mittel und Kurven aus M.wecke.
local A = {}
local floor, max, min = math.floor, math.max, math.min

local GEN = nil   -- Z.gen beim Zeichnen
-- 0.11.1: Studio-Farben rechnet kern.lua (studioFarben) im wakeup für das aktuelle Design vor; hier nur lesen.
-- Noch nicht umgerechnet (kurz nach Laden oder Designwechsel): die eingebaute Farbe der Rolle.
local function rgb(t, sonst)
  if t and t.g == GEN then return t.c end
  return sonst
end

-- Entwurfsgrösse für Z.text aus einer gewünschten Pixelhöhe (Z.text rechnet gr × 1,25 × L.s)
local function gr(L, px) return max(6, px / (1.25 * L.s)) end

local function zahlText(Z, x, dez, eh, s)
  if x == nil then return nil end
  if s == "flugzeit" then return Z.zeit(x) end
  local t = Z.zahl(x, dez)
  if eh and eh ~= "" then t = t .. " " .. eh end
  return t
end

-- Farbe des Werts: Alarm/Warnung (Grenze des Werts) vor Farbstufen vor Grundfarbe
local function farbeVon(q, st, x, C)
  if st == 2 then return rgb(q.farbeAlarm, C.rot) end
  if st == 1 then return rgb(q.farbeWarn, C.orange) end
  if q.stufen and x then
    local f = nil
    for _, s in ipairs(q.stufen) do if x >= s.ab then f = s.farbe end end
    if f then
      local c = rgb(f)
      if c then return c end
    end
  end
  return rgb(q.farbe, C.hblau)
end

-- Linie: Kachel Radius 8, Rand 1 px, bei Alarm 3 px; Hintergrund aus der Studio-Datei
local function kachel(Z, L, q, st, C)             -- 0.11.2: C = Tabelle des Platzes (zeichnePlatz wählt sie einmal)
  local s = L.s
  local rand = st == 2 and rgb(q.farbeAlarm, C.rot) or C.rand
  Z.rund(q.x, q.y, q.b, q.h, floor(8 * s), rand)
  local d = st == 2 and max(2, floor(3 * s + 0.5)) or 1
  Z.innen(q.x, q.y, q.b, q.h, d, rgb(q.hintergrund, C.kachel))   -- 0.12.2: ohne Kreise (Befehlsgrenze)
end

-- Linie, Entscheid 2 A: Balken links (Kachel) bzw. Streifen oben (Ring) in der Zustandsfarbe, wenn der Wert
-- überwacht wird, sonst in Akzent
local function balkenLinks(Z, L, q, st, C)
  local s = L.s
  local f = st and Z.stufenFarbe(st, C.gruen) or C.akzent
  if L.kompakt then Z.rechteck(q.x + 3 * s, q.y + 8 * s, max(2, floor(3 * s + 0.5)), q.h - 16 * s, f)
  else Z.rechteck(q.x + 4 * s, q.y + 10 * s, max(2, floor(4 * s + 0.5)), q.h - 20 * s, f) end
end

-- Ring nur in den zwei Grössen der Linie (Aussenradius 66 / Strich 12 oder 48 / 9). Rückgabe: Radius, Strich,
-- Raum oben und unten; nil = keine passt (der Platz zeigt den Wert dann als Zahl)
local function ringGroesse(L, b, h)
  local s = L.s
  for _, r in ipairs({ { 66, 12, 32, 28 }, { 48, 9, 24, 22 } }) do
    local ra = r[1] * s
    if h - (r[3] + r[4]) * s >= ra * 1.71 and b >= 2 * ra + 12 * s then return ra, r[2] * s, r[3] * s, r[4] * s end
  end
  return nil
end

local function zusatzText(w, q, Z, dez, eh)
  if q.zusatz == "keine" then return nil end
  local z = w.studio.zx[q.w]
  if z == nil then return nil end
  local x, vor = z[2], "MAX "
  if q.zusatz == "min" then x, vor = z[1], "MIN " elseif q.zusatz == "mittel" then x, vor = (z[4] > 0 and z[3] / z[4] or nil), "Ø " end
  if x == nil then return nil end
  return vor .. zahlText(Z, x, dez, eh, q.s)
end

-- 0.7.4: steht die Einheit schon im Titel? Nur als eigenes Wort: davor Anfang, Leerzeichen oder Klammer, danach Ende,
-- Leerzeichen, Klammer oder «%» («Akku %» ja, «Höhe max» bei «m» nein, «Akku Strom» bei «A» nein).
local function imTitel(titel, eh)
  if type(titel) ~= "string" or eh == "" then return false end
  local e = eh:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
  return (" " .. titel .. " "):find("[%s%(%[]" .. e .. "[%s%)%]%%]") ~= nil
end

-- 0.7.3: die reservierte Flüge-Taste im Vollbild 800 × 480 überdeckt keinen Platz: Platz kürzen. Linie: Zählertaste
-- x 6–198, y 434–474 (früher x 8–240, y 432–472).
-- 0.13.0: eigene Funktion, damit Vorbereiten (wakeup) und Zeichnen denselben Platz verwenden.
local function kurz(L, q)
  if L.W == 800 and L.H == 480 and q.x < 198 and q.y + q.h > 428 and q.x + q.b > 6 then
    local k = q.kurzQ
    if k == nil then
      k = {}
      for n, v in pairs(q) do k[n] = v end
      if q.y < 428 - 30 then k.h = 428 - q.y
      elseif q.x + q.b > 240 then k.b, k.x = q.x + q.b - 204, 204 end
      if k.roh then
        local r = {}
        for n, v in pairs(k.roh) do r[n] = v end
        r.x, r.y, r.b, r.h = k.x, k.y, k.b, k.h
        k.roh = r
      end
      q.kurzQ = k
    end
    q = k
  end
  return q
end

local function zeichnePlatz(w, L, Z, q, ST, i)
  local C = q.dg and Z.CD or Z.C                   -- 0.11.2: eigener dunkler Hintergrund im Hellen: dunkle Tabelle
  q = kurz(L, q)
  local x0, y0, b, h = q.x, q.y, q.b, q.h
  if q.art == "leer" then kachel(Z, L, q, nil, C) return end
  -- 0.13.0: feste Werte des Platzes kommen aus A.vorbereiten (wakeup). Fehlen sie noch (kurz nach Laden, neue
  -- Fenstergrösse, Sprache): nur die leere Kachel und im wakeup vorbereiten lassen (Befehlsgrenze paint).
  local k = q.kc
  if k == nil or k.L ~= L or k.SY ~= w.sym or k.sp ~= w.sp then
    kachel(Z, L, q, nil, C)
    w.kcNeu = true
    return
  end
  -- 0.14.0: Wert, Farben und Texte kommen aus A.werte (wakeup); fehlen sie noch, nur die leere Kachel
  if not k.dz then
    kachel(Z, L, q, nil, C)
    return
  end
  local x, dez, st, fg, tf, fehlt, wert, zt, anteil = k.x, k.dez, k.st, k.fg, k.tf, k.fehlt, k.wert, k.zt, k.an
  local d = q.darst
  if d == "ring" and not k.ra then d = "zahl" end        -- Linie: passt keine der zwei Ringgrössen, als Zahl
  kachel(Z, L, q, st, C)
  if d ~= "ring" and d ~= "balken_s" then balkenLinks(Z, L, q, st, C) end
  local titel, th, pad, tx, tb, tcx, lo, hi, gth = k.titel, k.th, k.pad, k.tx, k.tb, k.tcx, k.lo, k.hi, k.gth
  local eh = k.e2

  if d == "status" then
    Z.text(L, x0 + tx, y0 + pad + th / 2, titel, gth, C.titel, LEFT, tb)
    local t, f = nil, C.grau
    if q.s == "motor" and x ~= nil then
      t, f = (x == 1) and w.T.scharf or w.T.motorAus, (x == 1) and C.sGruen or C.grau
    end
    Z.wert(L, x0 + b / 2, y0 + (h + th) / 2 + pad / 2, t, gr(L, min(h * 0.4, 34)), f, CENTERED, b - 2 * pad, true)

  elseif d == "ring" then
    -- Linie: feste Ringgrösse (berechne), Titel mittig oben, Zahl 42/34 (kleiner Ring 24/20), Einheit 9 darunter,
    -- Zusatz mittig unten, Streifen oben nach Entscheid 2
    local s = L.s
    local ra, sw, ob, un = k.ra, k.sw, k.rob, k.run
    local gross = ra > 60 * s
    Z.rechteck(x0 + 10 * s, y0 + 3 * s, b - 20 * s, max(2, floor((gross and 4 or 3) * s + 0.5)), st and Z.stufenFarbe(st, C.gruen) or C.akzent)
    Z.text(L, x0 + b / 2, y0 + (gross and 19 or 14) * s, titel, gross and 14 or 12, st == 2 and C.titelAlarm or C.titel, CENTERED, b - 16 * s)
    local cx = x0 + b / 2
    local cy = y0 + ob + ra + (h - ob - un - ra * 1.71) / 2
    Z.bogen(cx, cy, ra - sw, ra, 225, 495, C.spur)
    if anteil and anteil > 0 then Z.bogen(cx, cy, ra - sw, ra, 225, 225 + anteil * 270, fg) end
    local zahl = fehlt and "---" or (x ~= nil and (q.s == "flugzeit" and Z.zeit(x) or Z.zahl(x, dez)) or nil)
    local lang = zahl and #zahl > 3
    local zg = gross and (lang and 34 or 42) or (lang and 20 or 24)
    local vy = cy - 4 * s
    local _, hw = Z.wert(L, cx, vy, zahl, zg, st and st > 0 and tf or C.weiss, CENTERED, 2 * (ra - sw) - 6 * s, true)
    if eh ~= "" and q.s ~= "flugzeit" then
      Z.text(L, cx, vy + max(hw or 0, 16 * s) / 2 + (gross and 9 or 7) * s, eh, 9, C.titel, CENTERED, 2 * (ra - sw) - 10 * s)
    end
    if zt then Z.text(L, cx, y0 + h - (gross and 16 or 12) * s, zt, gross and 12 or 10, C.titel, CENTERED, b - 16 * s) end

  elseif d == "balken_w" then
    Z.text(L, x0 + tx, y0 + pad + th / 2, titel, gth, C.titel, LEFT, max(8, b * 0.5 - (tx - pad)))
    local bh = max(6, floor(h * 0.22))
    local by = y0 + h - pad - bh - (zt and th or 0)
    local vh = by - (y0 + pad + th) - pad
    Z.wert(L, x0 + b - pad, y0 + pad + th / 2 + max(0, vh - th) / 2, wert, gr(L, max(th, min(vh + th, 44))), tf, RIGHT, b * 0.55, true)
    Z.balken(L, x0 + pad, by, b - 2 * pad, bh, anteil, fg)      -- wie die Preset-Balken: Spur als Rahmen, Füllung 2 px innen
    if zt then Z.text(L, x0 + b - pad, y0 + h - pad - th / 2, zt, gth, C.gelb, RIGHT, b - 2 * pad) end

  elseif d == "balken_s" then
    Z.text(L, tcx, y0 + pad + th / 2, titel, gth, C.titel, CENTERED, tb)
    local vh = min(30, max(12, h * 0.16))
    local zh = zt and th or 0
    local bt = y0 + 2 * pad + th
    local bhoch = y0 + h - pad - vh - zh - pad - bt
    local bb = min(b * 0.4, 40)
    local bx = x0 + (b - bb) / 2
    if bhoch > 4 then
      Z.rund(bx, bt, bb, bhoch, 3, C.spur)                     -- Spur als Rahmen, Füllung 2 px innen
      if anteil and anteil > 0 then local f = max(2, (bhoch - 4) * anteil) Z.rund(bx + 2, bt + bhoch - 2 - f, bb - 4, f, 2, fg) end
    end
    Z.wert(L, x0 + b / 2, y0 + h - pad - zh - vh / 2, wert, gr(L, vh), tf, CENTERED, b - 2 * pad, true)
    if zt then Z.text(L, x0 + b / 2, y0 + h - pad - th / 2, zt, gth, C.gelb, CENTERED, b - 2 * pad) end

  elseif d == "kurve" then
    Z.text(L, x0 + tx, y0 + pad + th / 2, titel, gth, C.titel, LEFT, max(8, b * 0.5 - (tx - pad)))
    Z.wert(L, x0 + b - pad, y0 + pad + th / 2, wert, gr(L, th * 1.3), tf, RIGHT, b * 0.48, true)
    local px, py, pb, ph = x0 + pad, y0 + 2 * pad + th, b - 2 * pad, h - 3 * pad - th - (zt and th or 0)
    if ph > 4 then
      Z.rechteck(px, py + ph, pb, 1, C.linie)
      local K = w.studio.kurven[i]
      if K and K.n > 0 then
        local n = K.voll and 120 or K.n
        local dx = pb / 119
        lcd.color(fg)
        local lx, ly = nil, nil
        for j = 1, n do
          local idx = K.voll and ((K.n + j - 1) % 120 + 1) or j   -- älteste zuerst
          local v = K.p[idx]
          local sx = px + (120 - n + j - 1) * dx
          if v then
            local a = max(0, min(1, (v - lo) / (hi - lo)))
            local sy = py + ph - a * ph
            if lx then lcd.drawLine(floor(lx), floor(ly), floor(sx), floor(sy)) end
            lx, ly = sx, sy
          else
            lx = nil
          end
        end
      end
    end
    if zt then Z.text(L, x0 + b - pad, y0 + h - pad - th / 2, zt, gth, C.gelb, RIGHT, b - 2 * pad) end

  else                                                   -- "zahl"
    Z.text(L, x0 + tx, y0 + pad + th / 2, titel, gth, st == 2 and C.titelAlarm or C.titel, LEFT, tb)
    local vy = y0 + pad + th + (h - 2 * pad - th - (zt and th or 0)) / 2
    Z.wert(L, x0 + b - pad, vy, wert, gr(L, min(h * 0.42, 52)), tf, RIGHT, b - 2 * pad, true)
    if zt then Z.text(L, x0 + b - pad, y0 + h - pad - th / 2, zt, gth, C.gelb, RIGHT, b - 2 * pad) end
  end

  -- antippbar wie im eingebauten Standard
  if q.w == "lua:fluege" then Z.ziel(w, "fluege", x0, y0, b, h)
  elseif q.w == "lua:verbraucht" then Z.ziel(w, "auf0", x0, y0, b, h) end
end

-- 0.13.0: feste Werte eines Platzes (Titel, Abstände, Einheit im Titel, Grenzen) einmal rechnen, im wakeup.
local function berechne(w, L, q, ST)
  local x0, b, h = q.x, q.b, q.h
  local _, eh, _, name = ST.wert(w, q.w, q.art, q.s, w.sp)
  eh = eh or ""
  local SY = w.sym
  local k = { L = L, SY = SY, sp = w.sp }
  local titel = q.titel or name
  local th = min(18, max(9, h * 0.2))                   -- Titelhöhe in Pixeln
  local pad = max(4, floor(6 * L.s))
  -- Format 2 (studio_symbole.lua): Symbol und fette Einheit oben links, Titel rückt ein; Einheit am Wert nur, wenn
  -- die Referenz es so sagt. Bei Flugzeit und Status gibt es keine Einheit.
  local ein, amWert = 0, true
  if SY and q.roh then
    local zeitOderStatus = q.s == "flugzeit" or q.darst == "status"
    -- 0.7.3 (Sendertest 22.11.): keine grosse, fette Einheit im Kopf. «fett» gilt wie «Einheit am Wert» (klein);
    -- steht die Einheit schon im Titel (z. B. «Akku %»), entfällt sie ganz.
    local r = q.rohK
    if r == nil then
      r = {}
      for n2, v in pairs(q.roh) do r[n2] = v end
      if r.einheitZeigen == "fett" then r.einheitZeigen = true end
      q.rohK = r
    end
    r._einheit = nil
    ein, amWert = SY.platz(r)                         -- 0.8.0: ohne Symbole, nur noch «Einheit am Wert ja/nein»
    if not amWert or zeitOderStatus or (eh ~= "" and imTitel(titel, eh)) then eh = "" end
  end
  local tx = max(floor((L.kompakt and 12 or 16) * L.s), ein)   -- Titel links: rechts vom Balken links (Linie)
  local tb = max(8, b - tx - pad)                       -- Titel links: verfügbare Breite (nie negativ)
  local tcx = x0 + (tx + b - pad) / 2                   -- Titel mittig: Mitte der freien Breite
  local lo = q.min or (q.art == "lua" and ST.WERTE[q.s][4]) or 0
  local hi = q.max or (q.art == "lua" and ST.WERTE[q.s][5]) or 100
  if hi <= lo then hi = lo + 1 end

  k.titel, k.th, k.pad, k.e2, k.tx, k.tb, k.tcx, k.lo, k.hi, k.gth = titel, th, pad, eh, tx, tb, tcx, lo, hi, gr(L, th)
  if q.darst == "ring" then k.ra, k.sw, k.rob, k.run = ringGroesse(L, b, h) end
  q.kc = k
end

-- Bis zu n Plätze der Ansicht vorbereiten; true = alle fertig.
function A.vorbereiten(w, L, ST, ans, n)
  for _, q0 in ipairs(ans.plaetze) do
    local q = kurz(L, q0)
    local k = q.kc
    if q.art ~= "leer" and (k == nil or k.L ~= L or k.SY ~= w.sym or k.sp ~= w.sp) then
      if n <= 0 then return false end
      berechne(w, L, q, ST)
      n = n - 1
    end
  end
  return true
end

-- 0.14.0: veränderliche Werte aller vorbereiteten Plätze (Wert, Stufe, Farben, Wert- und Zusatztext, Anteil) im
-- wakeup rechnen, der paint zeichnet nur (Befehlsgrenze mit Kopfleiste). Aufruf im Bild-Takt nach A.vorbereiten.
function A.werte(w, L, Z, ST, ans)
  for _, q0 in ipairs(ans.plaetze) do
    local q = kurz(L, q0)
    local k = q.kc
    if q.art ~= "leer" and k and k.L == L and k.SY == w.sym and k.sp == w.sp then
      local C = q.dg and Z.CD or Z.C
      local x, _, dez = ST.wert(w, q.w, q.art, q.s, w.sp)
      local u = q.art == "lua" and ST.WERTE[q.s].u
      local st = u and w.st[u] or w.studio.st[q.w]
      local fg = farbeVon(q, st, x, C)
      -- 0.12.0: Schriftfarbe getrennt von der Flächenfarbe (Grün/Orange/Rot im Hellen dunkler, Akzent hell = Orange)
      local tf = fg
      if fg == C.rot then tf = C.sRot elseif fg == C.orange then tf = C.sOrange elseif fg == C.gruen then tf = C.sGruen end
      local eh = k.e2
      local fehlt = (q.art == "sensor" or q.art == "kanal") and w.studio.quellen[q.w] == false
      k.x, k.dez, k.st, k.fg, k.tf, k.fehlt = x, dez, st, fg, tf, fehlt
      k.wert = fehlt and "---" or zahlText(Z, x, dez, eh, q.s)
      k.zt = zusatzText(w, q, Z, dez, eh)
      k.an = x and max(0, min(1, (x - k.lo) / (k.hi - k.lo))) or nil
      k.dz = true
    end
  end
end

function A.zeichne(w, L, Z, ans, ST)
  GEN = Z.gen
  local SY = w.sym
  if SY then                                             -- Format 2: Schmuck nach dem Hintergrund, vor den Plätzen
    SY.bildAnfang()
    if ans.roh then SY.deko(ans.roh, 0, 0, Z.C.titel) end
  end
  for i, q in ipairs(ans.plaetze) do
    local ok, e = pcall(zeichnePlatz, w, L, Z, q, ST, i)
    if not ok and not w.platzFehler then
      w.platzFehler = true
      print(tostring(w.name) .. ": Fehler beim Zeichnen von " .. tostring(q.w) .. ": " .. tostring(e))
    end
  end
  -- reservierte Fläche im Vollbild 800 × 480: Flüge (öffnet die Flugliste), wie im eingebauten Standard
  if L.W == 800 and L.H == 480 then
    local C, T = Z.C, w.T
    local r = 0                                          -- 0.7.3: Streifen unter gekürzten Plätzen frei (kein Schmuck)
    for _, q in ipairs(ans.plaetze) do
      local k = q.kurzQ
      if k and k.h < q.h and k.x + k.b > r then r = k.x + k.b end
    end
    if r > 0 then Z.rechteck(0, 428, r + 2, 52, C.bg) end
    local n = w.dauer.fluege or 0
    Z.zaehler(w, L, 6, 434, 192, 40, n == 1 and T.flug1 or string.format(T.fluege, string.format("%.0f", n)), "fluege")
  end
  if SY and SY.nochZuZeichnen() and lcd.invalidate then lcd.invalidate() end   -- Schmuck-Texte für das nächste Bild
end

return A
