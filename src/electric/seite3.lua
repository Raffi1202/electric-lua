-- Electric: Seite 3 «Flüge» nach der Linie. Links die Werte des gewählten Flugs (2 Spalten, 5 Zeilen), rechts die
-- Liste (neueste oben, der laufende oder pausierte Flug zuerst, mit Akzentrand), unten die Knopfreihe ZURÜCK,
-- FLUG n LÖSCHEN und LISTE LÖSCHEN (mit Rückfrage). Nach dem Flug ist der beendete Flug gewählt (Entscheid 7 A,
-- kern.lua flugEnde). Vollbild: zwei Felder 391 breit, y 82 bis 428, Knopfreihe 40 hoch. Kompaktfenster: zwei
-- Felder 384 und 385 breit, y 41 bis 274, Knopfreihe 32 hoch.
local S = {}
local floor, max, min = math.floor, math.max, math.min

-- Beschriftung so weit kürzen (mit Punkt), bis sie in die Breite m passt (nur kleine Fenster, einzeilige Werte)
local function kuerzen(Z, L, t, gr, m)
  while #t > 4 and Z.breite(L, t, gr) > m do t = Z.kurz((t:gsub("%.$", "")), #t - 2) end
  return t
end

function S.zeichne(w, L, Z)
  local C, W, H, g, s, T = Z.C, L.W, L.H, L.gp, L.s, w.T
  local komp = L.kompakt
  local y0 = L.y0
  local kh = max(floor((komp and 32 or 40) * s), L.tipp)
  local h = H - y0 - kh - 2 * g
  local bl = (W - 3 * g) / 2
  local xl = 2 * g + bl
  Z.kachel(L, g, y0, bl, h)
  Z.kachel(L, xl, y0, W - g - xl, h)
  local br = W - g - xl

  -- Liste der Flüge (Kern liefert sie neueste zuerst)
  local e = {}
  if w.akt and w.akt[1] then e[1] = w.akt end
  for i = #w.liste, 1, -1 do e[#e + 1] = w.liste[i] end
  local sel = nil
  for _, r in ipairs(e) do if r[1] == w.wahl then sel = r end end
  if sel == nil then w.wahl = nil end

  local tg = komp and 14 or 17                         -- Feldtitel
  local ty = y0 + (komp and 17 or 18) * s
  -- links: Werte des gewählten Flugs (Beschriftung 12 grau, Wert 22; Kompakt 10 und 17)
  if sel then
    local ft = T.flug                                  -- laufend «FLUG n · LÄUFT», pausiert «FLUG n · PAUSE»
    if sel == w.akt then ft = w.akt.pause and T.flugPause or T.flugLaeuft end
    Z.text(L, g + 12 * s, ty, string.format(ft, string.format("%.0f", sel[1])), tg, C.weiss, LEFT, bl - 24 * s, true)
    local function f(x, dez, e2) return x and (Z.zahl(x, dez) .. e2) or nil end
    -- Reihenfolge der Linie: Dauer, Verbrauch, eigene Werte, Höchstwerte, Tiefstwerte, Werte am Ende
    local D = {
      { T.dauer, Z.zeit(sel[2]) }, { T.dVerbrauch, f(sel[3], 0, " mAh") and Z.tsd(f(sel[3], 0, " mAh")) }, { T.dEnergie, f(sel[4], 1, " Wh") },
      { T.dStrom, f(sel[5], 0, " A") }, { T.dLeistung, f(sel[6], 0, " W") }, { T.dTemp, f(sel[7], 0, " °C") },
      { T.dHoehe, f(sel[9], 0, " m") }, { T.dSpeed, f(sel[10], 0, " km/h") }, { T.dZelle, f(sel[8], 2, " V") },
      { T.dAkku, f(sel[11], 0, " %") },
    }
    for i = 1, #D do D[i][3] = i end                  -- Nummer für den Kurztext
    for i = #D, 2, -1 do if D[i][2] == nil then table.remove(D, i) end end   -- ohne Sensor: Wert entfällt, Rest rückt nach
    local oben = (komp and 32 or 36) * s
    local zh = (h - oben - 6 * s) / 5
    local bg, wg = komp and 10 or 12, komp and 17 or 22
    local hb, hw = Z.hoehe(L, bg), Z.hoehe(L, wg)
    local eine = zh < hb + hw + 2                      -- kleine Fenster: Beschriftung und Wert auf einer Zeile
    local sb = bl / 2 - 18 * s
    local kurz = nil
    if eine then kurz = {} for t in (T.dKurz or ""):gmatch("[^|]+") do kurz[#kurz + 1] = t end end
    local pad = max(0, (zh - hb - hw - 2) / 2)
    for i, d in ipairs(D) do
      local cx = g + 12 * s + ((i - 1) % 2) * (bl / 2)
      local cy = y0 + oben + ((i - 1) // 2) * zh
      if eine then
        local vb = Z.wert(L, cx + sb, cy + zh / 2, d[2], bg, C.weiss, RIGHT, sb * 0.6, true) or 0
        local m = sb - vb - 6 * s
        local t = d[1]                                  -- passt die volle Beschriftung nicht: Kurztext, sonst kürzen
        if Z.breite(L, t, bg) > m then t = kuerzen(Z, L, kurz[d[3]] or t, bg, m) end
        Z.text(L, cx, cy + zh / 2, t, bg, C.titel, LEFT, m)
      else                                              -- Beschriftung und Wert als Paar in der Zeile, 2 px Abstand
        Z.text(L, cx, cy + pad + hb / 2, d[1], bg, C.titel, LEFT, sb)
        Z.wert(L, cx, cy + pad + hb + 2 + hw / 2, d[2], wg, C.weiss, LEFT, sb, true)
      end
    end
  else
    Z.text(L, g + bl / 2, y0 + h / 2, #e > 0 and T.antippen or T.keineFluege, 16, C.titel, CENTERED, bl - 20 * s)
  end

  -- rechts: Liste
  Z.text(L, xl + 12 * s, ty, T.flugListe, tg, C.weiss, LEFT, br * 0.5, true)
  Z.text(L, xl + br - 12 * s, ty, string.format(T.fertig, tostring(#w.liste)), komp and 11 or 13, C.titel, RIGHT, br * 0.4)
  local sp = { xl + 14 * s, xl + br * 0.40, xl + br * 0.72, xl + br - 14 * s }
  local yk = y0 + (komp and 40 or 42) * s
  local hg = komp and 10 or 12
  local kopf = { T.nr, T.dauer, T.dVerbrauch, T.dHoehe }
  -- passen die langen Spaltennamen nicht nebeneinander (kleine Fenster): kurze («mAh», «Max m»)
  if Z.breite(L, kopf[3], hg) > sp[3] - sp[2] - 6 * s or Z.breite(L, kopf[4], hg) > sp[4] - sp[3] - 6 * s then
    kopf[3], kopf[4] = T.kVerbrauch, T.kHoehe
  end
  for i = 1, 4 do Z.text(L, sp[i], yk, kopf[i], hg, C.titel, i == 1 and LEFT or RIGHT) end
  local yl = y0 + (komp and 49 or 51) * s
  Z.rechteck(xl + 10 * s, yl, br - 20 * s, 1, C.linie)
  local ys = yl + 4 * s
  local platz = y0 + h - 4 * s - ys
  local sicht = max(1, min(6, floor(platz / L.tipp)))   -- Zeilen sind antippbar: nie niedriger als L.tipp
  local rh = platz / sicht
  w.sicht = sicht
  if #e == 0 then
    Z.text(L, xl + br / 2, y0 + h / 2, T.keineFluege, 16, C.titel, CENTERED, br - 20 * s)
  end
  w.oben = max(0, min(w.oben or 0, max(0, #e - sicht)))
  local zg = komp and 14 or 17
  for k = 1, sicht do
    local r = e[k + w.oben]
    if r == nil then break end
    local yy = ys + (k - 1) * rh
    local gewaehlt = r[1] == w.wahl
    local laeuft = r == w.akt
    local rx, rb = xl + 6 * s, br - 12 * s
    if laeuft then                                     -- laufender Flug: Akzentrand 2 px
      Z.rund(rx, yy + 1, rb, rh - 2, 6 * s, C.akzent)
      Z.rund(rx + 2, yy + 3, rb - 4, rh - 6, 6 * s - 2, gewaehlt and C.wahl or C.kachel)
    elseif gewaehlt then
      Z.rund(rx, yy + 1, rb, rh - 2, 6 * s, C.wahl)
    end
    local farbe = C.weiss
    local nr = string.format("%.0f", r[1])
    if laeuft then nr = nr .. " " .. (w.akt.pause and T.pause or T.laeuft) end
    local t = { nr, Z.zeit(r[2]), r[3] and Z.tsd(string.format("%.0f", r[3])), r[9] and (string.format("%.0f", r[9]) .. " m") }
    for i = 1, 4 do
      Z.wert(L, sp[i], yy + rh / 2, t[i], zg, farbe, i == 1 and LEFT or RIGHT, i == 1 and br * 0.3 or nil, gewaehlt)
    end
    Z.ziel(w, "wahl", xl, yy, br, rh, r[1])
  end

  -- Knopfreihe: Nebenknopf ZURÜCK, Löschen mit orangem Rand (ohne Ziel grau)
  local kb, ky = (W - 4 * g) / 3, H - g - kh
  local kg = komp and 14 or 15
  Z.knopf(w, L, "seite1", g, ky, kb, kh, T.zurueck, C.titel, false, kg, C.weiss)
  local da = sel ~= nil
  Z.knopf(w, L, da and "loeschen" or nil, 2 * g + kb, ky, kb, kh,
    da and string.format(T.flugLoeschen, string.format("%.0f", sel[1])) or T.flugLoeschen0,
    da and C.orange or C.rand, false, kg, da and C.weiss or C.grau)
  local liste = #e > 0
  Z.knopf(w, L, liste and "liste" or nil, 3 * g + 2 * kb, ky, kb, kh, T.listeLoeschen,
    liste and C.orange or C.rand, false, kg, liste and C.weiss or C.grau)
end

return S
