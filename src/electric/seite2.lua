-- Electric: Seite 2 «Elektrik» nach der Linie. Oben die Akkus (je Akku eine Spalte: Antrieb, Akku 2 als eigener
-- Akku, BEC), unten der Empfang (gesamt, 2,4 GHz, 900 MHz; nur Zeilen mit zugeordnetem Sensor). Keine neuen
-- Sensorfelder: alles kommt aus w.v. Vollbild: Akku-Zone y 82 bis 322, Empfang y 328 bis 474. Kompaktfenster:
-- Akku-Zone y 41 bis 191, Empfang y 196 bis 311. Texte und Farben werden im wakeup vorbereitet (S.vorbereiten).
local S = {}
local floor, max, min = math.floor, math.max, math.min

local function hoechst(...)
  local m
  for i = 1, select("#", ...) do
    local x = select(i, ...)
    if x and (m == nil or x > m) then m = x end
  end
  return m
end

local function zellFarbe(Z, u, gw, ga)
  if ga and u < ga then return Z.C.rot end
  if gw and u < gw then return Z.C.orange end
  return Z.C.gruen
end

-- eine Akku-Spalte vorbereiten: { titel, u, zellen = {{text, anteil, farbe}}, anteil, farbe, proz, links, rechts, st }
-- tiefI/diffSt: tiefste Zelle bei «Zellen ungleich» in der Stufenfarbe (wie Seite 1)
local function akku(w, Z, titel, n, u, zn, nz, gw, ga, lv, anteil, st, links, rechts, tiefI, diffSt)
  local C = Z.C
  local k = { titel = titel .. ((n and n > 0) and (" " .. string.format("%.0f", n) .. "S") or ""),
    u = u and (Z.zahl(u, 1) .. " V"), st = st, links = links, rechts = rechts }
  if zn and nz > 0 then
    local z = {}
    for i = 1, nz do
      local x = zn[i] or 0
      local f = zellFarbe(Z, x, gw, ga)
      if i == tiefI and f == C.gruen and diffSt and diffSt > 0 then f = Z.stufenFarbe(diffSt, C.gruen) end
      z[i] = { Z.zahl(x, 2), max(0, min(1, (x - lv[1]) / (lv[2] - lv[1]))), f,
        f == C.gruen and C.weiss or (f == C.rot and C.sRot or C.sOrange) }
    end
    k.zellen = z
  else
    k.anteil = anteil
    k.proz = anteil and (string.format("%.0f", anteil * 100) .. " %")
    k.farbe = Z.stufenFarbe(st, C.gruen)
  end
  return k
end

-- Empfangszeile: { name, wert, anteil, farbe, klein, st }
local function zeile(Z, name, x, e, st, klein)
  return { name, x and (string.format("%.0f", x) .. " " .. e), x and max(0, min(1, x / 100)),
    Z.stufenFarbe(st, Z.C.gruen), klein, st }
end

function S.vorbereiten(w, Z, L)
  local v, c, T, g, st = w.v, w.cfg, w.T, w.g, w.st
  local lv = Z.LEER_VOLL[c.akkuart] or Z.LEER_VOLL[1]
  local sp = {}
  -- Antrieb: Zellen des Zellensensors (in Serie auch die von «Zellen 2»), sonst ein Balken mit Akku %
  local z2 = v.zFall == 2
  sp[1] = akku(w, Z, T.eAntrieb, v.zellen, v.uGes, z2 and w.zn, z2 and #w.zn or 0, g.zelleW, g.zelleA, lv,
    v.proz and v.proz / 100, hoechst(st.akku, st.zelle, st.diff),
    z2 and v.zDiff and ("Δ " .. Z.zahl(v.zDiff, 2) .. " V") or nil,
    v.zelleTief and (T.tief .. " " .. Z.zahl(v.zelleTief, 2) .. " V") or nil, z2 and v.zTiefI, st.diff)
  -- Akku 2 als eigener Akku (Zellen 2, Modus «eigener Akku»)
  -- Zeile bzw. Spalte, wenn ein Sensor zugeordnet ist oder ein Wert da ist (einen Wert gibt es nur mit Sensor;
  -- so zeigen auch die Testhaken des Simulators die Seite)
  if v.u2 or (c.zellen2 and (c.z2modus or 1) == 2) then
    local lv2 = Z.LEER_VOLL[c.akkuart2 or c.akkuart] or lv
    local zn2, n2, lo, hi = w.zn2 or {}, 0, nil, nil
    if v.u2 then
      n2 = #zn2
      for i = 1, n2 do local x = zn2[i] if lo == nil or x < lo then lo = x end if hi == nil or x > hi then hi = x end end
    end
    sp[#sp + 1] = akku(w, Z, T.eAkku2, v.zellen2, v.u2, zn2, n2, g.zelle2W, g.zelle2A, lv2,
      v.proz2 and v.proz2 / 100, hoechst(st.akku2, st.zelle2),
      (lo and hi) and ("Δ " .. Z.zahl(hi - lo, 2) .. " V") or nil, nil)
  end
  -- BEC bzw. Empfänger-Akku als Spannung (Balken wie auf Seite 1: 8,4 V = voll), Akku 2 klein unten links
  if c.bec or c.bec2 or v.bec or v.bec2 then
    local k = akku(w, Z, T.t13, nil, v.bec, nil, 0, nil, nil, lv, v.bec and max(0, min(1, v.bec / 8.4)),
      hoechst(st.bec, st.bec2), v.bec2 and ("2: " .. Z.zahl(v.bec2, 1) .. " V") or nil,
      v.becTief and (T.tief .. " " .. Z.zahl(v.becTief, 1) .. " V") or nil)
    k.proz = nil
    sp[#sp + 1] = k
  end
  -- Empfang: gesamt (RX VFR, sonst LQ), dann 2,4 GHz und 900 MHz. Der Balken zeigt den Wert, auf den der Alarm
  -- schaut (VFR vor RSSI), der andere steht klein daneben.
  local d0 = v.dbm and 120 or 0
  local re = v.dbm and "dBm" or "dB"
  local z = {}
  local zwei = v.zweiBand or c.rssi2 or c.vfr2
  local r24 = zwei and v.rssi24 or v.rssi
  local hatV24, hatR24 = c.vfr or v.vfr24, c.rssi or r24
  local hatV9, hatR9 = c.vfr2 or v.vfr900, c.rssi2 or v.rssi900
  if c.rxvfr or v.rxvfr then z[#z + 1] = zeile(Z, "VFR", v.rxvfr, "%", st.rxvfr)
  elseif c.lq or v.lq then z[#z + 1] = zeile(Z, "LQ", v.lq, "%", st.lq, v.lqTief and (T.tief .. " " .. string.format("%.0f", v.lqTief)))
  end
  if hatV24 or hatR24 then
    local name = (zwei or hatV24) and T.e24 or "RSSI"
    local kl = (hatV24 and r24) and ("RSSI " .. string.format("%.0f", r24 - d0) .. " " .. re) or nil
    if not zwei and v.rssiTief then
      local m = T.tief .. " " .. string.format("%.0f", v.rssiTief - d0)
      kl = kl and (kl .. "  " .. m) or m
    end
    if hatV24 then z[#z + 1] = zeile(Z, name, v.vfr24, "%", hoechst(st.vfr24, st.rssi24), kl)
    else
      local r = zeile(Z, name, r24 and (r24 - d0), re, hoechst(st.rssi24, not zwei and st.rssi or nil), kl)
      r[3] = r24 and max(0, min(1, r24 / 100))
      z[#z + 1] = r
    end
  end
  if hatV9 or hatR9 then
    local kl = (hatV9 and v.rssi900) and ("RSSI " .. string.format("%.0f", v.rssi900 - d0) .. " " .. re) or nil
    if hatV9 then z[#z + 1] = zeile(Z, T.e900, v.vfr900, "%", hoechst(st.vfr900, st.rssi900), kl)
    else
      local r = zeile(Z, T.e900, v.rssi900 and (v.rssi900 - d0), re, st.rssi900, kl)
      r[3] = v.rssi900 and max(0, min(1, v.rssi900 / 100))
      z[#z + 1] = r
    end
  end
  local se
  for _, r in ipairs(z) do if r[6] and (se == nil or r[6] > se) then se = r[6] end end
  w.e2 = { sp = sp, z = z, st = se }
end

-- eine Akku-Spalte zeichnen
local function spalte(w, L, Z, x, y, b, h, k)
  local C, s = Z.C, L.s
  local komp = L.kompakt
  Z.kachel(L, x, y, b, h, k.st == 2 and C.rot or nil)
  local ty = y + (komp and 15 or 20) * s
  local ub = Z.wert(L, x + b - 12 * s, ty, k.u, komp and 22 or 34, Z.stufenSchrift(k.st, C.weiss), RIGHT, b * 0.55, true) or 0
  Z.text(L, x + 12 * s, ty, k.titel, komp and 12 or 14, k.st == 2 and C.titelAlarm or C.titel, LEFT, b - 30 * s - ub)
  local fy = y + h - (komp and 11 or 18) * s
  if k.links then Z.text(L, x + 12 * s, fy, k.links, komp and 10 or 13, C.titel, LEFT, b * 0.48) end
  if k.rechts then Z.text(L, x + b - 12 * s, fy, k.rechts, komp and 10 or 13, C.titel, RIGHT, b * 0.48) end
  local oben = y + (komp and 30 or 44) * s
  local unten = fy - (komp and 10 or 16) * s
  local z = k.zellen
  if z then
    local n = #z
    local reihen = n >= 7 and 2 or 1
    local je = (n + reihen - 1) // reihen
    local fb = (b - 24 * s) / je
    local vg = komp and 12 or 15                           -- Schrift der Zellwerte; schmale Spalten eine Stufe kleiner
    if fb < 40 * s then vg = komp and 10 or 12 end
    local vh = Z.hoehe(L, vg)
    local rh = (unten - oben) / reihen
    local bh = floor(min(rh - vh - 6 * s, ((reihen == 2) and (komp and 30 or 40) or (komp and 70 or 120)) * s))
    local bb = floor(min(44 * s, fb * 0.62))
    -- viele Zellen: einfache Rechtecke und direkte Aufrufe (Befehlsgrenze im paint, 2 × 14 Zellen)
    local l = lcd
    local rect, text = l.drawFilledRectangle, l.drawText
    Z.schrift(L, vg)
    local spur = C.spur
    local x0 = x + 12 * s + fb / 2 - bb / 2
    local dy = (rh - bh - vh - 4 * s) / 2
    local ty = floor(bh + 3 * s)
    for i = 1, n do
      local r = (i - 1) // je
      local j = i - 1 - r * je
      local bx = floor(x0 + fb * j)
      local by = floor(oben + r * rh + dy)
      local e = z[i]
      l.color(spur)
      rect(bx, by, bb, bh)
      local fh = floor((bh - 4) * e[2])
      if fh > 0 then
        l.color(e[3])
        rect(bx + 2, by + bh - 2 - fh, bb - 4, fh)
      end
      l.color(e[4])
      text(bx + bb // 2, by + ty, e[1], CENTERED)
    end
  else
    -- ohne Zellensensor: ein waagrechter Balken für den ganzen Akku (34 hoch) mit % darunter
    local bh = (komp and 22 or 34) * s
    local my = (oben + unten) / 2
    local py = k.proz and (komp and 10 or 14) * s or 0
    Z.balken(L, x + 12 * s, my - bh / 2 - py, b - 24 * s, bh, k.anteil, k.farbe)
    if k.proz then Z.text(L, x + b / 2, my + bh / 2 + 4 * s, k.proz, komp and 14 or 18, C.weiss, CENTERED, b - 24 * s, true) end
  end
end

function S.zeichne(w, L, Z)
  local C, W, H, g, s, T = Z.C, L.W, L.H, L.gp, L.s, w.T
  local komp = L.kompakt
  local e = w.e2
  local y0 = L.y0
  local hA = floor((komp and 150 or 240) * s)
  local yE = y0 + hA + g
  local hE = H - g - yE
  if not e then
    Z.kachel(L, g, y0, W - 2 * g, hA)
    Z.kachel(L, g, yE, W - 2 * g, hE)
    return
  end
  -- Akkus
  local n = #e.sp
  local b = (W - (n + 1) * g) / n
  for i = 1, n do spalte(w, L, Z, g + (i - 1) * (b + g), y0, b, hA, e.sp[i]) end
  -- Empfang
  local bE = W - 2 * g
  Z.kachel(L, g, yE, bE, hE, e.st == 2 and C.rot or nil)
  Z.text(L, g + 12 * s, yE + (komp and 13 or 17) * s, T.t12, komp and 12 or 14, e.st == 2 and C.titelAlarm or C.titel, LEFT, bE * 0.5)
  local z = e.z
  if #z == 0 then
    Z.strich(L, g + bE / 2, yE + hE / 2, 22, C.grau, CENTERED)
    return
  end
  local r0 = yE + (komp and 36 or 48) * s
  local rs = min((komp and 26 or 32) * s, (yE + hE - 10 * s - r0) / max(1, #z - 1))
  -- Spalten aus den Texten: Name, Balken, Wert, rechts klein der zweite Wert bzw. MIN
  local lg, vg, kg = komp and 10 or 13, komp and 13 or 16, komp and 10 or 12
  local lx = g + 12 * s
  local nb, vb, kb2 = 0, 0, 0
  for _, r in ipairs(z) do
    nb = max(nb, Z.breite(L, r[1], lg))
    if r[2] then vb = max(vb, Z.breite(L, r[2], vg) + 4) end
    if r[5] then kb2 = max(kb2, Z.breite(L, r[5], kg)) end
  end
  local bx = lx + max(nb + 10 * s, (komp and 78 or 98) * s)
  local rechts = g + bE - 12 * s
  local wx0 = rechts - kb2 - 16 * s                    -- rechte Kante des Werts
  local bl = min(bE * 0.42, wx0 - vb - 10 * s - bx)
  local wx = bx + bl + 10 * s + vb
  local bh = max(6, floor((komp and 10 or 14) * s))
  for i, r in ipairs(z) do
    local ym = r0 + (i - 1) * rs
    Z.text(L, lx, ym, r[1], lg, C.titel, LEFT, bx - lx - 6 * s)
    if bl > 8 then Z.balken(L, bx, ym - bh / 2, bl, bh, r[3], r[4]) end
    Z.wert(L, wx, ym, r[2], vg, Z.stufenSchrift(r[6], C.weiss), RIGHT, vb + 4, true)
    if r[5] then Z.text(L, rechts, ym, r[5], kg, C.titel, RIGHT, rechts - wx - 8 * s) end
  end
end

return S
