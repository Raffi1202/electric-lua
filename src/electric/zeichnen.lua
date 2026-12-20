-- Electric: Zeichen-Baukasten. Die gemeinsamen Bausteine der Linie (Raster, Farben, Ring, Kachel, Grossfeld,
-- Balken, Pille, Knopf, Zählertaste, Rückfrage …) kommen aus linie.lua; hier steht nur, was Electric allein braucht:
-- Kompaktleiste, geteilte Meldezeile, Studio-Hinweis und die Texte der Rückfragen. Zeichnet nur, rechnet nichts aus.
local f, e = loadfile("linie.lua")
if not f then error(e, 0) end
local Z = f()
local floor, max, min = math.floor, math.max, math.min

local ZUSTAND_FARBE = { ok = "gruen", warnung = "orange", alarm = "rot" }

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

-- Kompaktleiste nach der Linie (784 × 316): y 0–36, links die Flugzeit, dann die Pillen (26 hoch, Zustand mindestens
-- 90 breit, blinkt bei Alarm wie im Vollbild), rechts der Empfang. Eine Warnung, ein Alarm oder ein Hinweis ersetzt
-- die Pillen durch eine breite Pille mit dem Grund. Kein Seitenzähler (blättern mit Wischen und Drehrad).
local function leisteB1(w, L)
  local C, s, W, T, v = Z.C, L.s, L.W, w.T, w.v
  local sb = L.kh
  Z.rechteck(0, 0, W, sb, C.kachel)
  local x = 8 * s
  local a = w.akt
  local zt = Z.zeit(a and a[2] or 0)
  Z.text(L, x, sb / 2, zt, 18, C.weiss, LEFT, nil, true)
  x = x + Z.breite(L, zt, 18) + 12 * s
  local rt = v.empT                                      -- «VFR 97 %», sonst «RSSI 80 dB», immer beschriftet
  local rb = 0
  if rt then
    rb = Z.breite(L, rt, 15)
    Z.text(L, W - 8 * s, sb / 2, rt, 15, C.weiss, RIGHT)
  end
  local rest = W - 8 * s - rb - 12 * s
  local ph = max(18, floor(26 * s))
  local py = floor((sb - ph) / 2)
  local gr = ph * 0.92 / (1.25 * s)
  local mt, mf, tf
  local hw = w.sHinweis or w.kopfGrund
  if w.stufe > 0 and w.meldText then
    mt, mf, tf = w.meldText, w.stufe == 2 and C.rot or C.orange, w.stufe == 2 and C.auf or C.dunkel
    -- Studio-Hinweis bzw. Grund der Standardanzeige neben dem Alarm statt unsichtbar
    if hw and rest - x > 40 and Z.geteilt(L, x, py, rest - x, ph, ph / 2, mt, mf, tf, hw) then return end
  elseif w.hinweis then
    mt, mf, tf = w.hinweis, C.akzent, C.dunkel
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
    Z.pille(L, x, py, b, ph, t, fb, voll, gr, tf2)
    x = x + b + ab
  end
  pille(T[w.zustand] or "", C[ZUSTAND_FARBE[w.zustand] or "grau"], not (w.stufe == 2 and w.blink), 90 * s)
  if v.phaseName then pille(v.phaseName, C.akzent, false, nil, C.weiss) end
  if w.schalterModus then
    if v.motorAus == false then pille(T.scharf, C.akzent, true) else pille(T.motorAus, C.gruen, false) end
  end
end

-- Kompaktleiste; im Vollbild zeichnet kern.lua die Kopfleiste mit kopf.lua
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

-- Rückfrage nach der Linie (Z.rueckfrage): links Abbrechen bzw. Nein, rechts Ja
function Z.dialog(w, L)
  local d = DIALOG[w.dialog]
  if d == nil then
    w.dialog = nil
    return
  end
  local T = w.T
  local titel = T[d[1]]
  if w.dialog == "loeschen" then titel = string.format(titel, tostring(w.wahl or "")) end
  local zeile = T[d[2]]
  if w.dialog == "flug" then
    local a = w.akt or {}
    local t = Z.zeit(a[2] or 0)
    if a[3] then t = t .. ", " .. string.format("%.0f", a[3]) .. " mAh" end
    if a[4] then t = t .. ", " .. Z.zahl(a[4], 1) .. " Wh" end
    zeile = string.format(zeile, t)
  end
  Z.rueckfrage(w, L, titel, zeile, T[d[5]], d[6], T[d[3]], d[4], w.dialog == "loeschen" and w.wahl or nil)
end

return Z
