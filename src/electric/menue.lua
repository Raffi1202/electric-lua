-- Electric: Einstellungen im Ethos-Menü (Modell › Bildschirme › Widget antippen, oder Widget lange drücken ›
-- Widget konfigurieren). Baut sich aus felder.lua: Gruppen als aufklappbare Felder, oben die Knöpfe für alles,
-- was sonst nur per Berührung geht (X14, X10 und X12 haben keine Berührung). Jede Löschung fragt nach.
return function(w, F, fertig, suche, aktion)
  local c = w.cfg
  local name = tostring(w.name)
  local sp, T = w.sp or 1, w.T or {}       -- Sprache beim Öffnen; ein Wechsel gilt im Menü ab dem nächsten Öffnen
  -- wie F.text, aber ohne zweiten Aufruf (rund 200 Texte je Öffnen; Befehlsgrenze configure < 10'000, 0.12.3)
  local function tx(t) if type(t) == "table" then return t[sp] or t[1] end return t end

  local function frage(titel, zeile, ja, id, arg)
    if not form.openDialog then return end
    pcall(form.openDialog, {
      title = titel, message = zeile,
      buttons = {     -- Ethos zeigt den letzten Knopf links und wählt ihn vor (gemessen 26.1.2): ABBRECHEN zuletzt
        { label = ja, action = function() pcall(aktion, id, arg) return true end },
        { label = T.abbrechen, action = function() return true end },
      },
    })
  end

  local kopf = form.addLine(T.mSuchen or "Sensoren suchen")
  if form.addButton then
    form.addButton(kopf, nil, { text = T.mKnopf or "Suchen", press = function()
      local ok, n = pcall(suche)
      if ok then
        print(name .. ": Suche " .. tostring(n))
      else
        print(name .. ": Fehler bei der Suche: " .. tostring(n))
        w.fehler = "Suche: " .. tostring(n)
      end
    end })
  end
  form.addStaticText(form.addLine(name), nil, "Version " .. tostring(w.version or ""))
  -- Studio-Datei: Zustand und «Zurück auf Studio-Stand» (mit Datei) bzw. «Zurück auf Standard» (ohne)
  local zs = w.studioZustand
  local zt = (zs == "geladen" and T.sGeladen) or (zs == "kaputt" and T.sKaputt) or (zs == "zuNeu" and T.sZuNeu) or T.sFehlt
  if zs == "geladen" and (w.studioFehler or 0) > 0 then zt = zt .. ", " .. string.format(T.studioFehler, tostring(w.studioFehler)) end
  local ls = form.addLine((T.mStudio or "Studio") .. ": " .. tostring(zt))
  if form.addButton then
    form.addButton(ls, nil, { text = T.mStudioK, press = function()
      if w.studio then frage(T.qStudio, T.qStudioZ, T.jaZurueck, "ja_studio")
      else frage(T.qStandard, T.qStandardZ, T.jaZurueck, "ja_standard") end
    end })
  end
  -- 0.7.0: Studio-Layout wählen (R2). Die Liste entsteht nur hier, beim Öffnen des Menüs.
  if form.addChoiceField and w.studioListe then
    local okL, l = pcall(w.studioListe)
    l = okL and l or {}
    local auto = (w.studioWahl == "standard" and T.mLayoutAutoStd) or T.mLayoutAuto or "automatisch"
    local werte, pfade = { { auto, 1 } }, { "" }
    local akt = 1
    for i, e in ipairs(l) do
      local text = e[4]                                  -- 0.14.0: Text vom wakeup (kern.lua studioListeSchritt)
      if not text then
        text = e[2] .. " (" .. e[3] .. ")"
        if e[2]:match("^Standard%.") then text = (T.mLayoutStd or "Standard") .. " (" .. e[3] .. ")" end   -- 0.9.0
      end
      werte[#werte + 1] = { text, i + 1 }
      pfade[i + 1] = e[1]
      if e[1] == w.lay then akt = i + 1 end
    end
    if akt == 1 and w.lay and w.lay ~= "" then           -- gewählte Datei nicht mehr da: trotzdem anzeigen
      werte[#werte + 1] = { (w.lay:match("[^/]+$") or w.lay) .. " (?)", #werte + 1 }
      pfade[#werte] = w.lay
      akt = #werte
    end
    form.addChoiceField(form.addLine(T.mLayout or "Studio layout"), nil, werte, function() return akt end, function(v)
      akt = v
      pcall(aktion, "lay", pfade[v] or "")
    end)
  end
  local zh = form.addLine(T.mHerkunft)
  w.fHerkunft = form.addStaticText(zh, nil, w.herkunft or "")

  if form.addButton then
    form.addButton(form.addLine(T.mAuf0), nil, { text = T.mAuf0K, press = function()
      frage(T.qAuf0, T.qAuf0Z, T.jaAuf0, "ja_auf0")
    end })
    -- gewählte Nummer bleibt gespeichert (Datei), damit sie nach dem Neustart gleich ist
    local function nr() local x = w.dauer.mnr return (type(x) == "number" and x >= 1 and x <= 99999) and math.floor(x) or 1 end
    form.addNumberField(form.addLine(T.mNr), nil, 1, 99999, nr, function(v)
      w.dauer.mnr = v
      fertig()
    end)
    form.addButton(form.addLine(T.mLoeschen), nil, { text = T.mLoeschenK, press = function()
      local nr = nr()
      frage(string.format(T.qLoeschen, tostring(nr)), T.qLoeschenZ, T.jaLoeschen, "ja_loeschen", nr)
    end })
    form.addButton(form.addLine(T.mListe), nil, { text = T.mLoeschenK, press = function()
      frage(T.qListe, T.qListeZ, T.jaLoeschen, "ja_liste")
    end })
  end

  -- Zuordnung prüfen: je Sensorfeld Name, Physical ID und AppID, damit gleichnamige Sensoren unterscheidbar sind;
  -- nach einer Suche mit mehreren passenden Sensoren der Hinweis «n Sensoren passen».
  local pz = form.addExpansionPanel(T.mZuordnung or "Zuordnung")
  pcall(pz.open, pz, false)
  -- Zahl als Hex-Text, nur wenn sie eine glaubhafte ganze Zahl ist (sonst «?»); fmt "%02X" oder "%04X"
  local fmt, tostr, floor = string.format, tostring, math.floor
  local function hx(x, muster)
    if type(x) ~= "number" or x ~= x or x < 0 or x > 65535 then return "?" end
    return fmt(muster, floor(x))
  end
  local istQuelle, keiner = F.istQuelle, T.mKeiner or "-"
  local function info(q)
    if not istQuelle(q) then return keiner end
    local ok1, nm = pcall(q.name, q)         -- Befehlsgrenze 0.12.3: ohne Hilfsfunktion je Abfrage
    local ok3, id = pcall(q.appId, q)
    local t = tostr(ok1 and nm or "?")
    if ok3 and type(id) == "number" then
      local ok2, ph = pcall(q.physId, q)
      t = t .. "  P" .. hx(ok2 and ph, "%02X") .. " / " .. hx(id, "%04X")
    end
    return t
  end
  local hinweise, passt = w.suchHinweis, T.mPasst
  local zuordnung = F.gruppen[1][2]
  for fi = 1, #zuordnung do
    local f = zuordnung[fi]
    form.addStaticText(form.addLine(tx(f[3]), pz), nil, info(c[f[1]]))
    local h = hinweise and hinweise[f[1]]
    if h and h[5] then                             -- 0.14.0: Text von der Suche (suche.lua)
      form.addStaticText(form.addLine("", pz), nil, h[5])
    elseif h and passt then
      local gew = tostr(h[2]) .. " P" .. hx(h[3], "%02X") .. "/" .. tostr(h[4])
      form.addStaticText(form.addLine("", pz), nil, fmt(passt, tostr(h[1]), gew))
    end
  end

  -- Befehlsgrenze 0.12.3: häufige Namen als lokale Werte, Zahl- und Auswahlfelder zuerst geprüft, tx eingebaut
  local fertigWahl = {}
  local pcall, type, addLine = pcall, type, form.addLine
  local addNumber, addChoice = form.addNumberField, form.addChoiceField
  local gruppen = F.gruppen
  for gi = 1, #gruppen do
    local g = gruppen[gi]
    local panel = form.addExpansionPanel(tx(g[1]))
    pcall(panel.open, panel, false)
    local felder = g[2]
    for fi = 1, #felder do
      local f = felder[fi]
      local feld, art = f[1], f[2]
      local text = f[3]
      if type(text) == "table" then text = text[sp] or text[1] end
      local line = addLine(text, panel)
      local function get() return c[feld] end
      local function set(v)
        if art == "q" and not F.istTelemetrie(feld, v) then v = nil end   -- B6: nur Telemetrie, sonst leer
        if art == "t" then v = F.eigen(v) or f[4] end
        if feld == "akkuart" then                -- Zellen-Schwellen auf dem Werkwert folgen der Akkuart
          local alt, neu = F.ZELLE_WERK[c.akkuart] or F.ZELLE_WERK[1], F.ZELLE_WERK[v] or F.ZELLE_WERK[1]
          if c.zelleW == alt[1] and c.zelleA == alt[2] then c.zelleW, c.zelleA = neu[1], neu[2] end
        end
        c[feld] = v
        if art == "q" then pcall(aktion, "quelleHand", feld) end   -- von Hand gewählt: Merker «RSSI von der Suche» weg
        fertig()
      end
      if art == "z" then
        local fe = addNumber(line, nil, f[5], f[6], get, set)
        if fe then
          if f[7] and f[7] > 0 then pcall(fe.decimals, fe, f[7]) end
          if f[8] then pcall(fe.suffix, fe, f[8]) end
          if f[9] then pcall(fe.step, fe, f[9]) end
          pcall(fe.default, fe, f[4])
        end
      elseif art == "w" then
        -- gleiche Auswahl (INHALT bei 11 Tacho-/Feld-Zeilen) nur einmal bauen, tx eingebaut (Befehlsgrenze 0.12.3)
        local quelle = f[5]
        local wahl = fertigWahl[quelle]
        if not wahl then
          wahl = {}
          for i = 1, #quelle do
            local a = quelle[i]
            local t = a[1]
            if type(t) == "table" then t = t[sp] or t[1] end
            wahl[i] = { t, a[2] }
          end
          fertigWahl[quelle] = wahl
        end
        addChoice(line, nil, wahl, get, set)
      elseif art == "b" then
        form.addBooleanField(line, nil, get, set)
      elseif art == "q" then
        form.addSourceField(line, nil, get, set)
      elseif art == "t" then
        if form.addTextField then form.addTextField(line, nil, get, set) end
      end
    end
  end
end
