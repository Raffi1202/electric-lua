-- Electric: Seite 1 (Hauptseite) im Raster der Linie. Vollbild: oben vier Ringe, unten links das Grossfeld (ab Werk
-- Gas %) und die Zählertaste, rechts sechs Kacheln. Kompaktfenster: oben vier Ringe, unten acht Felder (Grossfeld,
-- Feld 1–6, Flüge). Was in welchem Ring und Feld steht, wählt man im Menü.
-- Eine Seite zeichnet nur: Werte kommen aus w.v, Texte aus w.T.
local S = {}
local floor, max, min = math.floor, math.max, math.min

-- Inhalt Nummer n für Ring oder Kachel: { titel, wert, einheit, anteil, farbe, unten, untenFarbe, st, akzent }
-- Linie: genau ein Leerzeichen vor der Einheit. Streifen und Balken (akzent) nach Entscheid 2: grün, wenn der Wert
-- überwacht wird (w.st hat einen Eintrag, Warnung und Alarm färben dann orange und rot), sonst in Akzent.
local function inhalt(w, Z, n, klein)
  local v, c, T, C, st = w.v, w.cfg, w.T, Z.C, w.st
  local function mx(x, e) return x and (T.max .. " " .. x .. e) or nil end
  local function ak(x) return x ~= nil and C.gruen or C.akzent end
  if n == 1 then
    local unten = v.uGes and ((v.zellen and (string.format("%.0f", v.zellen) .. "S ") or "") .. Z.zahl(v.uGes, 1) .. " V")
    if v.ruhe and unten then unten = unten .. " " .. T.ruhe end
    local uf = C.titel
    if v.zellenFehlt and v.proz == nil then unten, uf = T.zellenEinst, C.sOrange end
    return { titel = T.t1, wert = Z.zahl(v.proz, 0), einheit = "%", anteil = v.proz and v.proz / 100,
      farbe = Z.stufenFarbe(st.akku, C.gruen), unten = unten, untenFarbe = uf, st = st.akku, akzent = ak(st.akku) }
  elseif n == 2 then
    return { titel = T.t2, wert = Z.zahl(v.strom, 0), einheit = T.ampere, anteil = v.strom and v.strom / max(1, c.maxStrom),
      farbe = Z.stufenFarbe(st.strom, C.akzent), unten = mx(Z.zahl(v.stromHoch, 0), " A"), st = st.strom,
      akzent = ak(st.strom), einheitKurz = " A" }
  elseif n == 3 then
    return { titel = T.t3, wert = Z.tsd(Z.zahl(v.rpm, 0)), einheit = T.umin, anteil = v.rpm and v.rpm / max(1, c.maxRpm),
      farbe = C.akzent, unten = mx(Z.tsd(Z.zahl(v.rpmHoch, 0)), ""), akzent = C.akzent }
  elseif n == 4 then
    return { titel = T.t4, wert = Z.zahl(v.temp, 0), einheit = "°C", anteil = v.temp and v.temp / max(1, c.maxTemp),
      farbe = Z.stufenFarbe(st.temp, C.gruen), unten = mx(Z.zahl(v.tempHoch, 0), " °C"), st = st.temp,
      akzent = ak(st.temp) }
  elseif n == 5 then
    local lv = Z.LEER_VOLL[c.akkuart] or Z.LEER_VOLL[1]
    local titel = v.zFall == 2 and (klein and T.t5k or T.t5z) or T.t5
    local unten = v.zFall == 2 and (v.zDiff and ("Δ " .. Z.zahl(v.zDiff, 2) .. " V"))
      or (v.zelleTief and ((klein and "↓" or (T.tief .. " ")) .. Z.zahl(v.zelleTief, 2) .. " V"))
    local uf = C.titel
    if v.zellenFehlt then unten, uf = T.zellenKurz, C.sOrange end
    if v.zelle2 then unten, uf = (klein and "2: " or "Akku 2 ") .. Z.zahl(v.zelle2, 2) .. " V", Z.stufenSchrift(st.zelle2, C.titel) end
    local stz = st.zelle
    if st.zelle2 and (stz == nil or st.zelle2 > stz) then stz = st.zelle2 end
    if st.diff and (stz == nil or st.diff > stz) then stz = st.diff end
    return { titel = titel, wert = v.zelle and (Z.zahl(v.zelle, 2) .. " V"), einheit = "V",
      anteil = v.zelle and (v.zelle - lv[1]) / (lv[2] - lv[1]), farbe = Z.stufenFarbe(stz, C.gruen),
      unten = unten, untenFarbe = uf, st = stz, zellen = true, akzent = ak(stz) }
  elseif n == 6 then
    return { titel = T.t6, wert = v.uGes and (Z.zahl(v.uGes, 1) .. " V"), einheit = "V",
      anteil = v.zelle and (v.zelle - 3.3) / 0.9, farbe = C.gruen,
      unten = v.zellen and (string.format("%.0f", v.zellen) .. "S"), akzent = C.akzent }
  elseif n == 7 then
    return { titel = klein and T.t7k or T.t7, wert = v.mah and Z.tsd(string.format("%.0f", v.mah)), einheit = "mAh",
      anteil = v.kap and v.kap / 100, farbe = Z.stufenFarbe(st.kap, C.akzent), unten = "mAh", st = st.kap, knopf = true,
      akzent = ak(st.kap) }
  elseif n == 8 then
    local p = v.leistung and (v.leistung >= 10000 and (Z.zahl(v.leistung / 1000, 1) .. " kW") or (string.format("%.0f", v.leistung) .. " W"))
    return { titel = klein and T.t8k or T.t8, wert = p, einheit = "W",
      anteil = v.leistung and v.uGes and v.leistung / max(1, v.uGes * c.maxStrom), farbe = C.akzent,
      unten = v.wh and (Z.zahl(v.wh, 1) .. " Wh"), akzent = C.akzent }
  elseif n == 9 then
    local e = (w.dz.hoehe or 0) > 0 and 1 or 0
    return { titel = T.t9, wert = v.hoehe and (Z.zahl(v.hoehe, e) .. " m"), einheit = "m",
      anteil = v.hoehe and v.hoehe / max(1, (w.g.hoeheA or 150) * 1.2), farbe = Z.stufenFarbe(st.hoehe, C.akzent),
      unten = v.vario and ((v.vario >= 0 and "↑ " or "↓ ") .. Z.zahl(math.abs(v.vario), 1) .. " m/s"),
      links = (not klein) and v.hoeheHoch and (T.max .. " " .. Z.zahl(v.hoeheHoch, 0) .. " m") or nil,
      ringUnten = v.hoeheHoch and (T.max .. " " .. Z.zahl(v.hoeheHoch, 0) .. " m"), st = st.hoehe, akzent = ak(st.hoehe) }
  elseif n == 10 then
    return { titel = T.t10, wert = v.vario and ((v.vario >= 0 and "↑" or "↓") .. Z.zahl(math.abs(v.vario), 1)),
      einheit = "m/s", anteil = v.vario and math.abs(v.vario) / 5, farbe = C.akzent, unten = "m/s", akzent = C.akzent }
  elseif n == 11 then
    return { titel = T.t11, wert = v.speed and (string.format("%.0f", v.speed) .. " km/h"), einheit = "km/h",
      anteil = v.speed and v.speed / 200, farbe = C.akzent, unten = mx(v.speedHoch and string.format("%.0f", v.speedHoch), ""),
      akzent = C.akzent }
  elseif n == 12 then
    -- Linie: Empfang in der Form «Art Wert Einheit». In Ring und Kachel steht der Wert mit Einheit gross, die Art
    -- (VFR, RSSI, LQ) in der Zusatzzeile; die Bänder 2,4 GHz und 900 MHz stehen auf Seite 2 Elektrik.
    local stx = st.rssi
    for _, k in ipairs({ "lq", "rssi24", "rssi900", "vfr24", "vfr900", "rxvfr" }) do
      if st[k] and (stx == nil or st[k] > stx) then stx = st[k] end
    end
    local eh = v.empE or "dB"
    local z = v.empZ and string.format("%.0f", v.empZ)
    return { titel = T.t12, wert = z and (z .. " " .. eh), zahl = z, einheit = eh,
      anteil = (v.vfr and v.vfr / 100) or (v.rssi and v.rssi / 100) or (v.lq and v.lq / 100),
      farbe = Z.stufenFarbe(stx, C.gruen), unten = v.empN, st = stx, akzent = ak(stx) }
  elseif n == 13 then
    local stb = (st.bec or st.bec2) and math.max(st.bec or 0, st.bec2 or 0) or nil
    return { titel = T.t13, wert = v.bec and (Z.zahl(v.bec, 1) .. " V"), einheit = "V", anteil = v.bec and v.bec / 8.4,
      farbe = Z.stufenFarbe(stb, C.gruen),
      unten = (v.bec2 and ("2: " .. Z.zahl(v.bec2, 1) .. " V")) or (v.becTief and (T.tief .. " " .. Z.zahl(v.becTief, 1) .. " V")),
      st = stb, akzent = ak(stb) }
  elseif n == 14 then
    local a = w.akt
    return { titel = T.t14, wert = Z.zeit(a and a[2] or 0), einheit = "", anteil = a and a[2] and a[2] / 600,
      farbe = C.akzent, unten = nil, akzent = C.akzent }
  elseif n == 15 then                                    -- Gas % aus dem Gaskanal, zum Vergleich mit dem Strom
    local unten, uf = nil, C.titel
    if c.gas == nil and v.gasP == nil then
      unten, uf = T.gasWaehlen, C.sOrange
    elseif v.strom then
      unten = string.format(T.bei, string.format("%.0f", v.strom))
    end
    return { titel = T.t15, wert = v.gasP and (string.format("%.0f", v.gasP) .. " %"), einheit = "%",
      anteil = v.gasP and v.gasP / 100, farbe = C.akzent, unten = unten, untenFarbe = uf, akzent = C.akzent, gas = true }
  end
  return nil
end

-- 0.14.0: Inhalt der Kacheln im wakeup vorbereiten (S.vorbereiten), der paint zeichnet nur (Befehlsgrenze mit
-- Kopfleiste). tachoK / feldK geben die fertige Tabelle für Z.ring / Z.feld zurück, false = leere Kachel.
local function tachoK(w, Z, L, n)
  local k = inhalt(w, Z, n, L.klein)
  if k == nil then return false end
  if n == 9 then k.unten = k.ringUnten end
  if k.wert and k.einheit and (n == 5 or n == 6 or n == 8 or n == 9 or n == 11 or n == 13) then
    k.wert = k.wert:gsub("%s*[%a/]+$", "")             -- im Ring steht die Einheit unter der Zahl
  end
  if n == 12 then k.wert = k.zahl end                   -- Empfang: Zahl, Einheit darunter, Art in der Zusatzzeile
  if n == 8 and w.v.leistung and w.v.leistung >= 10000 then k.einheit = "kW" end
  if n == 15 and w.v.gasP then k.wert = string.format("%.0f", w.v.gasP) end
  return k
end

local function feldK(w, Z, L, n, gross)
  local C = Z.C
  local k = inhalt(w, Z, n, L.klein)
  if k == nil then return false end
  if gross then                                          -- Grossfeld: Wert 42, Balken, Zusatz darunter
    return { titel = k.titel, wert = k.wert, zusatz = k.unten, zusatzFarbe = k.untenFarbe,
      st = k.st, akzent = k.akzent, gross = true, balken = k.anteil or 0, balkenFarbe = k.farbe }
  end
  local zusatz = k.unten
  if n == 7 then zusatz = nil end                        -- Einheit steht im Wert, links unten der Knopf AUF 0
  if n == 1 then k.wert = k.wert and (k.wert .. " %") end
  if n == 2 or n == 3 or n == 4 then k.wert = k.wert and (k.wert .. (k.einheitKurz or (n == 4 and " °C" or ""))) end
  if n == 7 then k.wert = k.wert and (k.wert .. " mAh") end
  return { titel = k.titel, wert = k.wert, zusatz = zusatz, zusatzFarbe = k.untenFarbe,
    zusatzB = (n == 5 and w.v.zelle and not w.v.zellenFehlt) and (L.spB * 0.5 - 8 * L.s) or nil,   -- neben den Zellenbalken
    st = k.st, akzent = k.akzent, links = k.links, knopf = k.knopf, n = n }
end

-- Aufruf im wakeup (kern.lua, Bild-Takt): alle Plätze der Seite in w.kz (t1 … t4, fG, f1 … f6)
function S.vorbereiten(w, Z, L)
  local c = w.cfg
  local kz = w.kz
  if not kz then kz = {} w.kz = kz end
  for i = 1, 4 do kz["t" .. i] = tachoK(w, Z, L, c["t" .. i] or 0) end
  kz.fG = feldK(w, Z, L, c.fGross or 15, true)
  for i = 1, 6 do kz["f" .. i] = feldK(w, Z, L, c["f" .. i] or 0) end
end

local function tacho(w, L, Z, x, y, b, h, platz)
  local k = w.kz and w.kz[platz]
  if not k then                                          -- leer oder noch nicht vorbereitet (erstes Bild)
    Z.kachel(L, x, y, b, h)
    return
  end
  Z.ring(L, x, y, b, h, k)
end

local function feld(w, L, Z, x, y, b, h, platz)
  local C, s = Z.C, L.s
  local k = w.kz and w.kz[platz]
  if not k then
    Z.kachel(L, x, y, b, h)
    return
  end
  Z.feld(L, x, y, b, h, k)
  local n = k.n
  if n == 7 then                                         -- Knopf «AUF 0» (Nebenknopf): fragt immer nach
    if L.kompakt then
      local kb, kh = max(54 * s, 46), max(20 * s, 16)
      Z.knopf(w, L, "auf0", x + 12 * s, y + h - 8 * s - kh, kb, kh, w.T.auf0, C.titel, false, 10, C.weiss)
      Z.ziel(w, "auf0", x, y, b, h)                     -- ganze Kachel antippbar
    else
      local kb, kh = max(64 * s, 46), max(30 * s, 20)
      Z.knopf(w, L, "auf0", x + 12 * s, y + h - 6 * s - kh, kb, kh, w.T.auf0, C.titel, false, 13, C.weiss)
      Z.ziel(w, "auf0", x, y + h * 0.45, b * 0.5, h * 0.55)   -- grössere Tippfläche für den Finger (unsichtbar)
    end
  elseif n == 5 and w.v.zelle and not w.v.zellenFehlt then
    -- Fall 1: Balken mit der Gesamtspannung; Fall 2: ein Balken je Zelle (tiefste in der Akzentfarbe)
    local v, cfg = w.v, w.cfg
    local lv = Z.LEER_VOLL[cfg.akkuart] or Z.LEER_VOLL[1]
    local function anteil(u) return max(0, min(1, (u - lv[1]) / (lv[2] - lv[1]))) end
    local bx, bb = x + (L.kompakt and 12 or 16) * s, b * 0.40
    local bh = max(6, floor(10 * s))
    local by = y + h - (L.kompakt and 10 or 14) * s - bh / 2
    if L.kompakt then by = y + h - 10 * s - bh end
    local fz = Z.stufenFarbe(k.st, C.gruen)
    if v.zFall == 2 then
      local n2 = #w.zn
      local sb = bb / max(1, n2)
      local ph = max(12, floor((L.kompakt and 18 or 22) * s))
      for i = 1, n2 do
        local u = w.zn[i] or 0
        local hh = ph * (0.25 + 0.75 * anteil(u))
        Z.rechteck(bx + (i - 1) * sb, by + bh - ph, max(1, sb - 2), ph, C.spur)
        Z.rechteck(bx + (i - 1) * sb, by + bh - hh, max(1, sb - 2), hh, i == v.zTiefI and (w.st.diff and w.st.diff > 0 and Z.stufenFarbe(w.st.diff, C.akzent) or C.akzent) or C.gruen)
      end
    else
      Z.balken(L, bx, by, bb, bh, anteil(v.zelle), fz)
      if v.uGes and not L.kompakt then Z.text(L, bx, by - max(9 * s, 7), Z.zahl(v.uGes, 1) .. " V", 11, C.titel, LEFT, bb) end
    end
  end
end

-- Zahl der Flüge (antippen öffnet die Flüge-Seite): im Vollbild die Zählertaste, im Kompaktfenster das letzte Feld
local function fluege(w, L, Z, x, y, b, h, alsFeld)
  local C, T = Z.C, w.T
  local n = w.dauer.fluege or 0
  if alsFeld then
    Z.feld(L, x, y, b, h, { titel = T.flugListe, wert = string.format("%.0f", n), akzent = C.akzent })
    Z.ziel(w, "fluege", x, y, b, h)
  else
    Z.zaehler(w, L, x, y, b, h, n == 1 and T.flug1 or string.format(T.fluege, string.format("%.0f", n)), "fluege")
  end
end

-- Kompaktfenster 784 × 316: vier Ringe (y 41, 144 hoch), darunter zwei Reihen mit je vier Feldern (58 hoch);
-- das letzte Feld ist der Flugzähler
local function kompakt(w, L, Z)
  local H, g = L.H, L.gp
  local y1 = L.y0
  local b1 = L.spB
  for i = 1, 4 do tacho(w, L, Z, Z.spalte(L, i), y1, b1, L.ringH, "t" .. i) end
  local y2 = y1 + L.ringH + g
  local hf = (H - y2 - 2 * g) / 2
  local liste = { "fG", "f1", "f2", "f3", "f4", "f5", "f6" }
  for i = 1, 8 do
    local x, y = Z.spalte(L, (i - 1) % 4 + 1), y2 + ((i - 1) // 4) * (hf + g)
    if i == 8 then fluege(w, L, Z, x, y, b1, hf, true) else feld(w, L, Z, x, y, b1, hf, liste[i]) end
  end
end

-- Vollbild 800 × 480: Ringreihe (196 hoch) über 4 Spalten; darunter Spalte 1 Grossfeld und Zählertaste (40 hoch),
-- Spalten 2–4 sechs Kacheln in zwei Reihen
function S.zeichne(w, L, Z)
  if L.kompakt then return kompakt(w, L, Z) end
  local H, g, s = L.H, L.gp, L.s
  local y1 = L.y0
  local b1 = L.spB
  for i = 1, 4 do tacho(w, L, Z, Z.spalte(L, i), y1, b1, L.ringH, "t" .. i) end
  local y2 = y1 + L.ringH + g
  local h2 = H - y2 - g
  local fh = max(floor(40 * s), L.tipp)
  feld(w, L, Z, g, y2, b1, h2 - fh - g, "fG")
  fluege(w, L, Z, g, H - g - fh, b1, fh, false)
  local hf = (h2 - g) / 2
  for i = 1, 6 do
    local col, row = (i - 1) % 3, (i - 1) // 3
    feld(w, L, Z, Z.spalte(L, col + 2), y2 + row * (hf + g), b1, hf, "f" .. i)
  end
end

return S
