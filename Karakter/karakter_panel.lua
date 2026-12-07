-- === Modern Mavi Tema DX CJ Kıyafet, Erkek Skin & Kadın Skin Paneli ===

local katalog = nil
local editData = nil
local seciliSlotKey = "ust"
local zorunluMod = false
local acik = false
local renderEkli = false

local rowScroll = 0
local maxRowScroll = 0

local manualIdText = "21"
local manualInputFocused = false

local baseRot = 180
local targetRot = 180
local currentRot = 180
local holdingSpin = 0 -- -1: sol, 1: sag, 0: yok
local draggingPed = false
local lastDragX = nil

local function deepCopy(tbl)
    if type(tbl) ~= "table" then return tbl end
    local copy = {}
    for k, v in pairs(tbl) do
        copy[k] = deepCopy(v)
    end
    return copy
end

local function angleDiff(a, b)
    return ((a - b + 540) % 360) - 180
end

local function isMouseIn(x, y, w, h)
    if not isCursorShowing() then return false end
    local cx, cy = getCursorPosition()
    if not cx or not cy then return false end
    local sw, sh = guiGetScreenSize()
    local mx, my = cx * sw, cy * sh
    return mx >= x and mx <= x + w and my >= y and my <= y + h
end

local function drawBorderRect(x, y, w, h, bgCol, borderCol, borderSize)
    local b = borderSize or 1
    dxDrawRectangle(x, y, w, h, bgCol)
    dxDrawRectangle(x, y, w, b, borderCol)
    dxDrawRectangle(x, y + h - b, w, b, borderCol)
    dxDrawRectangle(x, y, b, h, borderCol)
    dxDrawRectangle(x + w - b, y, b, h, borderCol)
end

local function setInputFocus(state)
    local aktif = (state == true)
    if manualInputFocused ~= aktif then
        manualInputFocused = aktif
        guiSetInputEnabled(aktif)
    end
end

local function getAktifAnaMod()
    if not editData then return "erkek_cj" end
    if editData.cinsiyet == "kadin" then
        return "kadin"
    elseif editData.erkekMod == "skin" then
        return "erkek_skin"
    else
        return "erkek_cj"
    end
end

local function getAktifSlotSekmeleri()
    local mod = getAktifAnaMod()
    if mod == "erkek_cj" then
        return {
            { key = "ust",      isim = "Üst" },
            { key = "pantolon", isim = "Pantolon" },
            { key = "ayakkabi", isim = "Ayakkabı" },
            { key = "sac",      isim = "Saç/Sakal" },
            { key = "sapka",    isim = "Şapka" },
            { key = "gozluk",   isim = "Gözlük" },
            { key = "saat",     isim = "Saat" },
            { key = "kolye",    isim = "Kolye" },
            { key = "vucut",    isim = "Vücut" },
            { key = "ton",      isim = "Ten/Ton" },
        }
    elseif mod == "erkek_skin" then
        return {
            { key = "erkekSkin", isim = "Erkek Karakter" },
            { key = "ton",       isim = "Stil Tonu (Deneme)" },
        }
    else
        return {
            { key = "kadinSkin", isim = "Kadın Karakter" },
            { key = "ton",       isim = "Stil Tonu (Deneme)" },
        }
    end
end

local function ensureValidSlotKey()
    local sekmeler = getAktifSlotSekmeleri()
    for _, s in ipairs(sekmeler) do
        if s.key == seciliSlotKey then
            return s.isim
        end
    end
    seciliSlotKey = sekmeler[1].key
    return sekmeler[1].isim
end

local function getAktifSecenekListesi()
    if not katalog or not editData then return {} end
    local mod = getAktifAnaMod()

    if mod == "erkek_cj" then
        if seciliSlotKey == "vucut" then
            local list = {}
            for _, v in ipairs(katalog.bodyPresets or {}) do
                list[#list + 1] = {
                    key = v.id,
                    label = v.isim,
                    selected = (tonumber(editData.fat) == v.fat and tonumber(editData.muscle) == v.muscle),
                    data = v,
                }
            end
            return list
        elseif seciliSlotKey == "ton" then
            local list = {}
            for _, t in ipairs(katalog.tonPresets or {}) do
                list[#list + 1] = {
                    key = t.id,
                    label = t.isim,
                    selected = ((editData.ton or "orijinal") == t.id),
                    data = t,
                }
            end
            return list
        else
            local raw = (katalog.cjCatalog and katalog.cjCatalog[seciliSlotKey]) or {}
            local cur = editData.clothes and editData.clothes[seciliSlotKey]
            local list = {}
            for _, item in ipairs(raw) do
                local isSel = false
                if item.id == "yok" then
                    isSel = (cur == nil or cur == false)
                elseif cur and cur.tex == item.tex and cur.mod == item.mod then
                    isSel = true
                end
                list[#list + 1] = {
                    key = item.id,
                    label = item.isim,
                    selected = isSel,
                    data = item,
                }
            end
            return list
        end
    elseif mod == "erkek_skin" then
        if seciliSlotKey == "erkekSkin" then
            local list = {}
            for _, m in ipairs(katalog.maleSkins or {}) do
                local secili = (tonumber(editData.skinId) == tonumber(m.skinId)) and (tostring(editData.erkekNo or "") == tostring(m.no) or tostring(editData.erkekNo or "") == "")
                list[#list + 1] = {
                    key = "m_" .. m.no,
                    label = m.isim,
                    selected = secili,
                    data = m,
                }
            end
            return list
        elseif seciliSlotKey == "ton" then
            local list = {}
            for _, t in ipairs(katalog.tonPresets or {}) do
                list[#list + 1] = {
                    key = t.id,
                    label = t.isim,
                    selected = ((editData.ton or "orijinal") == t.id),
                    data = t,
                }
            end
            return list
        end
    else
        if seciliSlotKey == "kadinSkin" then
            local list = {}
            for _, k in ipairs(katalog.femaleSkins or {}) do
                list[#list + 1] = {
                    key = k.no,
                    label = k.isim,
                    selected = (tostring(editData.kadinNo) == tostring(k.no) or tonumber(editData.skinId) == tonumber(k.skinId)),
                    data = k,
                }
            end
            return list
        elseif seciliSlotKey == "ton" then
            local list = {}
            for _, t in ipairs(katalog.tonPresets or {}) do
                list[#list + 1] = {
                    key = t.id,
                    label = t.isim,
                    selected = ((editData.ton or "orijinal") == t.id),
                    data = t,
                }
            end
            return list
        end
    end

    return {}
end

local function getSeciliOzet(list)
    for _, opt in ipairs(list) do
        if opt.selected then
            return opt.label
        end
    end
    if getAktifAnaMod() == "erkek_skin" then
        return "Özel ID " .. tostring(editData.skinId)
    end
    return "Yok"
end

local function getLayout()
    local sw, sh = guiGetScreenSize()
    local w = math.min(540, sw - 28)
    local h = math.min(650, sh - 24)
    local px = math.max(14, sw - w - 28)
    local py = math.max(12, (sh - h) / 2)

    local headerH = 54
    local rotH = 50
    local actionH = 42
    local pad = 14
    local cardW = w - (pad * 2)

    local cardsTop = py + headerH + 8
    local rotY = py + h - actionH - rotH - 14
    local cardsBottom = rotY - 8

    -- Kart 1: 3 Ayrı Bölüm (CJ Kıyafet | Erkek Skin | Kadın Skin)
    local genderCard = {
        x = px + pad,
        y = cardsTop,
        w = cardW,
        h = 56,
        btns = {},
    }
    local gGap = 6
    local gBtnW = math.floor((cardW - 16 - (2 * gGap)) / 3)
    genderCard.btns = {
        { key = "erkek_cj",   label = "CJ Kıyafet",  x = px + pad + 8,                    y = cardsTop + 22, w = gBtnW,                 h = 27 },
        { key = "erkek_skin", label = "Erkek Skin",  x = px + pad + 8 + gBtnW + gGap,     y = cardsTop + 22, w = gBtnW,                 h = 27 },
        { key = "kadin",      label = "Kadın Skin",  x = px + pad + 8 + (gBtnW + gGap)*2, y = cardsTop + 22, w = cardW - 16 - (gBtnW + gGap)*2, h = 27 },
    }

    -- Kart 2: Parça / Kategori Sekmeleri
    local sekmeler = getAktifSlotSekmeleri()
    local slotCols = (#sekmeler <= 3) and #sekmeler or 4
    local slotRows = math.ceil(#sekmeler / slotCols)
    local slotBtnH = 25
    local slotGap = 5
    local slotCardY = genderCard.y + genderCard.h + 8
    local slotCardH = 26 + (slotRows * slotBtnH) + ((slotRows - 1) * slotGap) + 8
    local slotInnerW = cardW - 16
    local slotBtnW = math.floor((slotInnerW - ((slotCols - 1) * slotGap)) / slotCols)

    local slotBtns = {}
    for idx, sek in ipairs(sekmeler) do
        local c = (idx - 1) % slotCols
        local r = math.floor((idx - 1) / slotCols)
        slotBtns[#slotBtns + 1] = {
            key = sek.key,
            label = sek.isim,
            x = px + pad + 8 + c * (slotBtnW + slotGap),
            y = slotCardY + 24 + r * (slotBtnH + slotGap),
            w = slotBtnW,
            h = slotBtnH,
        }
    end

    local slotCard = {
        x = px + pad,
        y = slotCardY,
        w = cardW,
        h = slotCardH,
        btns = slotBtns,
    }

    -- Kart 3: Seçenek Listesi
    local aktifSlotIsim = ensureValidSlotKey()
    local options = getAktifSecenekListesi()
    local mod = getAktifAnaMod()

    local listCardY = slotCard.y + slotCard.h + 8
    local listCardH = math.max(110, cardsBottom - listCardY)

    -- Erkek Skin bölümünde manuel Skin ID girişi barı (CJ dışı 1-312)
    local manualBar = nil
    local listStartY = listCardY + 28
    if mod == "erkek_skin" and seciliSlotKey == "erkekSkin" then
        local barY = listCardY + 27
        local bx = px + pad + 8
        local bw = slotInnerW
        local applyW = 78
        local stepW = 28
        local boxW = 74
        local rightStart = bx + bw - (stepW * 2 + boxW + applyW + 14)
        manualBar = {
            x = bx, y = barY, w = bw, h = 26,
            minusBtn = { x = rightStart, y = barY, w = stepW, h = 26 },
            inputBox = { x = rightStart + stepW + 4, y = barY, w = boxW, h = 26 },
            plusBtn  = { x = rightStart + stepW + 4 + boxW + 4, y = barY, w = stepW, h = 26 },
            applyBtn = { x = bx + bw - applyW, y = barY, w = applyW, h = 26 },
        }
        listStartY = barY + 32
    end

    local listAvailH = math.max(30, (listCardY + listCardH - 8) - listStartY)

    local count = math.max(1, #options)
    local isWideSkinList = (mod == "kadin" and seciliSlotKey == "kadinSkin") or (mod == "erkek_skin" and seciliSlotKey == "erkekSkin")
    local cols = (count == 1) and 1 or ((count == 2 or count == 4 or isWideSkinList) and 2 or 3)
    local totalRows = math.ceil(count / cols)
    local btnH = 26
    local rowGap = 5

    local visibleRows = math.max(1, math.floor((listAvailH + rowGap) / (btnH + rowGap)))
    maxRowScroll = math.max(0, totalRows - visibleRows)
    if rowScroll > maxRowScroll then rowScroll = maxRowScroll end
    if rowScroll < 0 then rowScroll = 0 end

    local btnGap = 6
    local btnW = math.floor((slotInnerW - ((cols - 1) * btnGap)) / cols)
    local listBtns = {}

    local startIdx = rowScroll * cols + 1
    local endIdx = math.min(#options, (rowScroll + visibleRows) * cols)
    for j = startIdx, endIdx do
        local opt = options[j]
        local relIdx = j - startIdx
        local c = relIdx % cols
        local r = math.floor(relIdx / cols)
        listBtns[#listBtns + 1] = {
            opt = opt,
            x = px + pad + 8 + c * (btnW + btnGap),
            y = listStartY + r * (btnH + rowGap),
            w = btnW,
            h = btnH,
        }
    end

    local listCard = {
        x = px + pad,
        y = listCardY,
        w = cardW,
        h = listCardH,
        title = aktifSlotIsim .. " (" .. tostring(#options) .. ")",
        ozet = getSeciliOzet(options),
        btns = listBtns,
    }

    -- Döndürme Butonları
    local rotDefs = {
        { id = "spinL", label = "◀",    angle = nil },
        { id = "sol",   label = "SOL",  angle = (baseRot - 90) % 360 },
        { id = "on",    label = "ÖN",   angle = baseRot % 360 },
        { id = "arka",  label = "ARKA", angle = (baseRot + 180) % 360 },
        { id = "sag",   label = "SAĞ",  angle = (baseRot + 90) % 360 },
        { id = "spinR", label = "▶",    angle = nil },
    }
    local rGap = 6
    local rBtnW = math.floor((cardW - 16 - (5 * rGap)) / 6)
    local rotBtns = {}
    for idx, rd in ipairs(rotDefs) do
        rotBtns[idx] = {
            id = rd.id,
            label = rd.label,
            angle = rd.angle,
            x = px + pad + 8 + (idx - 1) * (rBtnW + rGap),
            y = rotY + 19,
            w = rBtnW,
            h = 25,
        }
    end

    -- Alt Aksiyon Butonları
    local actY = py + h - actionH - 6
    local actBtns = {}
    if zorunluMod then
        actBtns.kaydet = {
            x = px + pad,
            y = actY,
            w = cardW,
            h = 35,
            label = "KARAKTERİ ONAYLA VE BAŞLA",
        }
    else
        local halfW = math.floor((cardW - 8) / 2)
        actBtns.iptal = {
            x = px + pad,
            y = actY,
            w = halfW,
            h = 35,
            label = "İPTAL",
        }
        actBtns.kaydet = {
            x = px + pad + halfW + 8,
            y = actY,
            w = cardW - halfW - 8,
            h = 35,
            label = "KAYDET",
        }
    end

    return {
        sw = sw, sh = sh,
        px = px, py = py, w = w, h = h,
        headerH = headerH,
        randomBtn = { x = px + w - 98, y = py + 14, w = 84, h = 26 },
        genderCard = genderCard,
        slotCard = slotCard,
        listCard = listCard,
        manualBar = manualBar,
        scrollUpBtn = maxRowScroll > 0 and { x = listCard.x + listCard.w - 58, y = listCard.y + 4, w = 22, h = 20 } or nil,
        scrollDownBtn = maxRowScroll > 0 and { x = listCard.x + listCard.w - 32, y = listCard.y + 4, w = 22, h = 20 } or nil,
        rotBox = { x = px + pad, y = rotY, w = cardW, h = rotH },
        rotBtns = rotBtns,
        actBtns = actBtns,
    }
end

local function guncelDonusuIsle()
    local sw = guiGetScreenSize()
    if not getKeyState("mouse1") then
        holdingSpin = 0
        draggingPed = false
        lastDragX = nil
    elseif draggingPed and isCursorShowing() then
        local cx = getCursorPosition()
        if cx then
            local mx = cx * sw
            if lastDragX then
                local dx = mx - lastDragX
                targetRot = (targetRot + dx * 0.55) % 360
            end
            lastDragX = mx
        end
    end

    if not manualInputFocused then
        if holdingSpin == -1 or getKeyState("arrow_l") or getKeyState("a") then
            targetRot = (targetRot - 2.2) % 360
        elseif holdingSpin == 1 or getKeyState("arrow_r") or getKeyState("d") then
            targetRot = (targetRot + 2.2) % 360
        end
    end

    local diff = angleDiff(targetRot, currentRot)
    if math.abs(diff) < 0.25 then
        currentRot = targetRot
    else
        currentRot = (currentRot + diff * 0.24) % 360
    end

    if isElement(localPlayer) then
        setElementRotation(localPlayer, 0, 0, currentRot, "default", true)
    end
end

local function uygulaManuelErkekSkin(skinIdInput)
    local idNum = tonumber(skinIdInput)
    if not idNum or idNum <= 0 then
        outputChatBox("#ffaa00Erkek Skin bölümüne CJ dışında (1-312) geçerli bir Skin ID girin!", 255, 255, 255, true)
        return
    end
    if not isGecerliPedSkinId(idNum) then
        outputChatBox("#ff4444Geçersiz GTA Skin ID'si (" .. tostring(idNum) .. ")! Başka bir ID deneyin.", 255, 255, 255, true)
        return
    end
    editData.cinsiyet = "erkek"
    editData.erkekMod = "skin"
    editData.skinId = idNum
    editData.erkekNo = ""
    for _, m in ipairs((katalog and katalog.maleSkins) or {}) do
        if tonumber(m.skinId) == idNum then
            editData.erkekNo = m.no
            break
        end
    end
    manualIdText = tostring(idNum)
    onizlemeGuncelle(editData, true, false)
end

local function panelCiz()
    if not acik or not editData then return end
    guncelDonusuIsle()

    local L = getLayout()
    local px, py, w, h = L.px, L.py, L.w, L.h
    local mod = getAktifAnaMod()

    -- Ana pencere gölgesi ve gövdesi
    dxDrawRectangle(px - 3, py - 3, w + 6, h + 6, tocolor(2, 8, 20, 155))
    drawBorderRect(px, py, w, h, tocolor(9, 17, 32, 242), tocolor(37, 99, 235, 195), 1)

    -- Üst başlık
    dxDrawRectangle(px + 1, py + 1, w - 2, L.headerH, tocolor(14, 34, 68, 250))
    dxDrawRectangle(px + 1, py + L.headerH - 1, w - 2, 2, tocolor(56, 189, 248, 235))

    local baslik = zorunluMod and "KARAKTER & KIYAFET OLUŞTUR" or "KIYAFET & SKİN DÜZENLE"
    dxDrawText(baslik, px + 16, py + 8, px + w - 110, py + 30, tocolor(240, 249, 255, 255), 1.08, "default-bold", "left", "center")
    local altBilgi = (mod == "erkek_cj")
        and "CJ (ID 0) Tam Kıyafet & Vücut Kombinasyonu"
        or ((mod == "erkek_skin")
            and ("Erkek Skin Bölümü (CJ Dışı) · Skin ID " .. tostring(editData.skinId or 21))
            or ("Kadın Skin Bölümü · Skin ID " .. tostring(editData.skinId or 12)))
    dxDrawText(altBilgi, px + 16, py + 30, px + w - 110, py + 48, tocolor(147, 197, 253, 225), 0.85, "default", "left", "center", true)

    -- Rastgele Kombin Butonu
    local rbTop = L.randomBtn
    local rHov = isMouseIn(rbTop.x, rbTop.y, rbTop.w, rbTop.h)
    drawBorderRect(rbTop.x, rbTop.y, rbTop.w, rbTop.h, rHov and tocolor(37, 99, 235, 240) or tocolor(12, 74, 110, 225), tocolor(56, 189, 248, 215), 1)
    dxDrawText("RASTGELE", rbTop.x, rbTop.y, rbTop.x + rbTop.w, rbTop.y + rbTop.h, tocolor(224, 242, 254, 255), 0.82, "default-bold", "center", "center")

    -- Kart 1: CJ Kıyafet / Erkek Skin / Kadın Skin
    local gc = L.genderCard
    drawBorderRect(gc.x, gc.y, gc.w, gc.h, tocolor(14, 25, 46, 225), tocolor(37, 99, 235, 95), 1)
    dxDrawRectangle(gc.x, gc.y, 3, gc.h, tocolor(56, 189, 248, 220))
    dxDrawText("Karakter Türü", gc.x + 12, gc.y + 3, gc.x + 220, gc.y + 20, tocolor(191, 219, 254, 255), 0.92, "default-bold", "left", "center")
    local rozetText = (mod == "erkek_cj")
        and "MODEL 0 (CJ)"
        or ((mod == "erkek_skin") and ("ERKEK SKIN " .. tostring(editData.skinId or 21)) or ("KADIN SKIN " .. tostring(editData.skinId or 12)))
    dxDrawText(rozetText, gc.x + 225, gc.y + 3, gc.x + gc.w - 10, gc.y + 20, tocolor(56, 189, 248, 245), 0.84, "default-bold", "right", "center")

    for _, b in ipairs(gc.btns) do
        local aktif = (mod == b.key)
        local hover = isMouseIn(b.x, b.y, b.w, b.h)
        local bgCol = aktif and tocolor(37, 99, 235, 250) or (hover and tocolor(29, 64, 122, 245) or tocolor(19, 35, 64, 235))
        local brCol = aktif and tocolor(125, 211, 252, 255) or (hover and tocolor(96, 165, 250, 220) or tocolor(59, 130, 246, 85))
        local txtCol = aktif and tocolor(255, 255, 255, 255) or tocolor(203, 213, 225, 245)
        drawBorderRect(b.x, b.y, b.w, b.h, bgCol, brCol, 1)
        dxDrawText(b.label, b.x + 4, b.y, b.x + b.w - 4, b.y + b.h, txtCol, 0.86, "default-bold", "center", "center", true)
    end

    -- Kart 2: Parçalar / Sekmeler
    local sc = L.slotCard
    drawBorderRect(sc.x, sc.y, sc.w, sc.h, tocolor(14, 25, 46, 225), tocolor(37, 99, 235, 95), 1)
    dxDrawRectangle(sc.x, sc.y, 3, sc.h, tocolor(56, 189, 248, 220))
    dxDrawText("Özelleştirme Bölümü", sc.x + 12, sc.y + 4, sc.x + sc.w - 10, sc.y + 21, tocolor(191, 219, 254, 255), 0.92, "default-bold", "left", "center")

    for _, b in ipairs(sc.btns) do
        local aktif = (seciliSlotKey == b.key)
        local hover = isMouseIn(b.x, b.y, b.w, b.h)
        local bgCol = aktif and tocolor(37, 99, 235, 250) or (hover and tocolor(29, 64, 122, 245) or tocolor(19, 35, 64, 235))
        local brCol = aktif and tocolor(125, 211, 252, 255) or (hover and tocolor(96, 165, 250, 220) or tocolor(59, 130, 246, 85))
        local txtCol = aktif and tocolor(255, 255, 255, 255) or tocolor(203, 213, 225, 245)
        drawBorderRect(b.x, b.y, b.w, b.h, bgCol, brCol, 1)
        dxDrawText(b.label, b.x + 4, b.y, b.x + b.w - 4, b.y + b.h, txtCol, 0.82, "default-bold", "center", "center", true)
    end

    -- Kart 3: Seçenek Listesi
    local lc = L.listCard
    drawBorderRect(lc.x, lc.y, lc.w, lc.h, tocolor(14, 25, 46, 225), tocolor(37, 99, 235, 95), 1)
    dxDrawRectangle(lc.x, lc.y, 3, lc.h, tocolor(56, 189, 248, 220))
    dxDrawText(lc.title, lc.x + 12, lc.y + 4, lc.x + 210, lc.y + 24, tocolor(191, 219, 254, 255), 0.92, "default-bold", "left", "center")
    local ozetMaxX = L.scrollUpBtn and (lc.x + lc.w - 66) or (lc.x + lc.w - 10)
    dxDrawText("Seçili: " .. lc.ozet, lc.x + 212, lc.y + 4, ozetMaxX, lc.y + 24, tocolor(56, 189, 248, 245), 0.83, "default-bold", "right", "center", true)

    if L.scrollUpBtn and L.scrollDownBtn then
        local u = L.scrollUpBtn
        local d = L.scrollDownBtn
        local uHov = isMouseIn(u.x, u.y, u.w, u.h)
        local dHov = isMouseIn(d.x, d.y, d.w, d.h)
        drawBorderRect(u.x, u.y, u.w, u.h, uHov and tocolor(37, 99, 235, 240) or tocolor(16, 40, 78, 230), tocolor(56, 189, 248, 200), 1)
        dxDrawText("▲", u.x, u.y, u.x + u.w, u.y + u.h, tocolor(224, 242, 254, 255), 0.78, "default-bold", "center", "center")
        drawBorderRect(d.x, d.y, d.w, d.h, dHov and tocolor(37, 99, 235, 240) or tocolor(16, 40, 78, 230), tocolor(56, 189, 248, 200), 1)
        dxDrawText("▼", d.x, d.y, d.x + d.w, d.y + d.h, tocolor(224, 242, 254, 255), 0.78, "default-bold", "center", "center")
    end

    -- Erkek Skin: Manuel Skin ID Çubuğu (1-312)
    if L.manualBar then
        local mb = L.manualBar
        dxDrawText("İstediğin Skin ID'yi Gir (1-312):", mb.x, mb.y, mb.minusBtn.x - 6, mb.y + mb.h, tocolor(147, 197, 253, 235), 0.83, "default-bold", "left", "center", true)

        local mHov = isMouseIn(mb.minusBtn.x, mb.minusBtn.y, mb.minusBtn.w, mb.minusBtn.h)
        drawBorderRect(mb.minusBtn.x, mb.minusBtn.y, mb.minusBtn.w, mb.minusBtn.h, mHov and tocolor(37, 99, 235, 240) or tocolor(19, 35, 64, 235), tocolor(56, 189, 248, 160), 1)
        dxDrawText("-", mb.minusBtn.x, mb.minusBtn.y, mb.minusBtn.x + mb.minusBtn.w, mb.minusBtn.y + mb.minusBtn.h, tocolor(255, 255, 255, 255), 0.95, "default-bold", "center", "center")

        local iHov = isMouseIn(mb.inputBox.x, mb.inputBox.y, mb.inputBox.w, mb.inputBox.h)
        local iBr = manualInputFocused and tocolor(56, 189, 248, 255) or (iHov and tocolor(96, 165, 250, 220) or tocolor(59, 130, 246, 120))
        drawBorderRect(mb.inputBox.x, mb.inputBox.y, mb.inputBox.w, mb.inputBox.h, tocolor(7, 13, 25, 250), iBr, 1)
        local displayId = manualIdText .. (manualInputFocused and ((math.floor(getTickCount() / 450) % 2 == 0) and "_" or "") or "")
        dxDrawText(displayId, mb.inputBox.x + 4, mb.inputBox.y, mb.inputBox.x + mb.inputBox.w - 4, mb.inputBox.y + mb.inputBox.h, tocolor(240, 249, 255, 255), 0.90, "default-bold", "center", "center")

        local pHov = isMouseIn(mb.plusBtn.x, mb.plusBtn.y, mb.plusBtn.w, mb.plusBtn.h)
        drawBorderRect(mb.plusBtn.x, mb.plusBtn.y, mb.plusBtn.w, mb.plusBtn.h, pHov and tocolor(37, 99, 235, 240) or tocolor(19, 35, 64, 235), tocolor(56, 189, 248, 160), 1)
        dxDrawText("+", mb.plusBtn.x, mb.plusBtn.y, mb.plusBtn.x + mb.plusBtn.w, mb.plusBtn.y + mb.plusBtn.h, tocolor(255, 255, 255, 255), 0.95, "default-bold", "center", "center")

        local aHov = isMouseIn(mb.applyBtn.x, mb.applyBtn.y, mb.applyBtn.w, mb.applyBtn.h)
        drawBorderRect(mb.applyBtn.x, mb.applyBtn.y, mb.applyBtn.w, mb.applyBtn.h, aHov and tocolor(14, 165, 233, 255) or tocolor(2, 132, 199, 240), tocolor(125, 211, 252, 240), 1)
        dxDrawText("UYGULA", mb.applyBtn.x, mb.applyBtn.y, mb.applyBtn.x + mb.applyBtn.w, mb.applyBtn.y + mb.applyBtn.h, tocolor(255, 255, 255, 255), 0.80, "default-bold", "center", "center")
    end

    for _, item in ipairs(lc.btns) do
        local opt = item.opt
        local hover = isMouseIn(item.x, item.y, item.w, item.h)
        local bgCol, brCol, txtCol
        if opt.selected then
            bgCol = tocolor(37, 99, 235, 250)
            brCol = tocolor(125, 211, 252, 255)
            txtCol = tocolor(255, 255, 255, 255)
        elseif hover then
            bgCol = tocolor(29, 64, 122, 245)
            brCol = tocolor(96, 165, 250, 220)
            txtCol = tocolor(239, 246, 255, 255)
        else
            bgCol = tocolor(19, 35, 64, 235)
            brCol = tocolor(59, 130, 246, 85)
            txtCol = tocolor(203, 213, 225, 245)
        end
        drawBorderRect(item.x, item.y, item.w, item.h, bgCol, brCol, 1)
        dxDrawText(opt.label, item.x + 6, item.y, item.x + item.w - 6, item.y + item.h, txtCol, 0.82, "default-bold", "center", "center", true)
    end

    -- Döndürme alanı
    local rb = L.rotBox
    drawBorderRect(rb.x, rb.y, rb.w, rb.h, tocolor(12, 24, 46, 235), tocolor(56, 189, 248, 120), 1)
    dxDrawText("KARAKTERİ DÖNDÜR (Sol / Ön / Arka / Sağ veya Sürükle)", rb.x + 10, rb.y + 2, rb.x + rb.w - 10, rb.y + 17, tocolor(125, 211, 252, 240), 0.80, "default-bold", "left", "center", true)

    for _, b in ipairs(L.rotBtns) do
        local hover = isMouseIn(b.x, b.y, b.w, b.h)
        local aktif = false
        if b.angle ~= nil then
            aktif = math.abs(angleDiff(targetRot, b.angle)) < 12
        elseif (b.id == "spinL" and holdingSpin == -1) or (b.id == "spinR" and holdingSpin == 1) then
            aktif = true
        end

        local bgCol = aktif and tocolor(2, 132, 199, 250) or (hover and tocolor(30, 64, 120, 245) or tocolor(20, 38, 70, 235))
        local brCol = aktif and tocolor(186, 230, 253, 255) or (hover and tocolor(96, 165, 250, 220) or tocolor(59, 130, 246, 100))
        local txtCol = aktif and tocolor(255, 255, 255, 255) or tocolor(219, 234, 254, 255)

        drawBorderRect(b.x, b.y, b.w, b.h, bgCol, brCol, 1)
        dxDrawText(b.label, b.x, b.y, b.x + b.w, b.y + b.h, txtCol, 0.86, "default-bold", "center", "center")
    end

    -- Alt aksiyon butonları
    if L.actBtns.iptal then
        local b = L.actBtns.iptal
        local hover = isMouseIn(b.x, b.y, b.w, b.h)
        local bgCol = hover and tocolor(153, 27, 27, 235) or tocolor(30, 41, 64, 240)
        local brCol = hover and tocolor(248, 113, 113, 230) or tocolor(71, 85, 105, 190)
        drawBorderRect(b.x, b.y, b.w, b.h, bgCol, brCol, 1)
        dxDrawText(b.label, b.x, b.y, b.x + b.w, b.y + b.h, tocolor(248, 250, 252, 255), 0.96, "default-bold", "center", "center")
    end

    if L.actBtns.kaydet then
        local b = L.actBtns.kaydet
        local hover = isMouseIn(b.x, b.y, b.w, b.h)
        local bgCol = hover and tocolor(14, 165, 233, 255) or tocolor(2, 132, 199, 250)
        local brCol = hover and tocolor(186, 230, 253, 255) or tocolor(56, 189, 248, 235)
        drawBorderRect(b.x, b.y, b.w, b.h, bgCol, brCol, 1)
        dxDrawText(b.label, b.x, b.y, b.x + b.w, b.y + b.h, tocolor(255, 255, 255, 255), 0.98, "default-bold", "center", "center")
    end
end

local function rastgeleKombinYap()
    if not katalog or not editData then return end
    setInputFocus(false)
    local mod = getAktifAnaMod()

    if mod == "erkek_cj" then
        editData.clothes = editData.clothes or {}
        for _, cfg in ipairs(katalog.cjSlots or {}) do
            local list = (katalog.cjCatalog and katalog.cjCatalog[cfg.key]) or {}
            if #list > 0 then
                local startIdx = (cfg.key == "ust" or cfg.key == "pantolon" or cfg.key == "ayakkabi") and math.min(2, #list) or 1
                local pick = list[math.random(startIdx, #list)]
                if pick.id == "yok" then
                    editData.clothes[cfg.key] = nil
                else
                    editData.clothes[cfg.key] = { tex = pick.tex, mod = pick.mod }
                end
            end
        end
        local bodies = katalog.bodyPresets or {}
        if #bodies > 0 then
            local b = bodies[math.random(1, #bodies)]
            editData.fat = b.fat
            editData.muscle = b.muscle
        end
        onizlemeGuncelle(editData, false, true)
    elseif mod == "erkek_skin" then
        local skins = katalog.maleSkins or {}
        if #skins > 0 then
            local m = skins[math.random(1, #skins)]
            editData.skinId = m.skinId
            editData.erkekNo = m.no
            manualIdText = tostring(m.skinId)
        end
        local tons = katalog.tonPresets or {}
        if #tons > 0 then
            editData.ton = tons[math.random(1, #tons)].id
        end
        onizlemeGuncelle(editData, true, false)
    else
        local skins = katalog.femaleSkins or {}
        if #skins > 0 then
            local s = skins[math.random(1, #skins)]
            editData.kadinNo = s.no
            editData.skinId = s.skinId
        end
        local tons = katalog.tonPresets or {}
        if #tons > 0 then
            editData.ton = tons[math.random(1, #tons)].id
        end
        onizlemeGuncelle(editData, true, false)
    end
end

local function panelTikla(button, state)
    if not acik or not editData or button ~= "left" then return end
    if state == "up" then
        holdingSpin = 0
        draggingPed = false
        lastDragX = nil
        return
    end
    if state ~= "down" then return end

    local L = getLayout()
    local mod = getAktifAnaMod()

    -- Manuel ID input focus kontrolü
    if L.manualBar and isMouseIn(L.manualBar.inputBox.x, L.manualBar.inputBox.y, L.manualBar.inputBox.w, L.manualBar.inputBox.h) then
        setInputFocus(true)
        return
    else
        setInputFocus(false)
    end

    if L.manualBar then
        local mb = L.manualBar
        if isMouseIn(mb.minusBtn.x, mb.minusBtn.y, mb.minusBtn.w, mb.minusBtn.h) then
            local cur = tonumber(manualIdText) or tonumber(editData.skinId) or 21
            local prevId = stepGecerliPedSkinId(cur, -1)
            if prevId == 0 then prevId = stepGecerliPedSkinId(0, -1) end
            uygulaManuelErkekSkin(prevId)
            return
        elseif isMouseIn(mb.plusBtn.x, mb.plusBtn.y, mb.plusBtn.w, mb.plusBtn.h) then
            local cur = tonumber(manualIdText) or tonumber(editData.skinId) or 21
            local nextId = stepGecerliPedSkinId(cur, 1)
            if nextId == 0 then nextId = stepGecerliPedSkinId(0, 1) end
            uygulaManuelErkekSkin(nextId)
            return
        elseif isMouseIn(mb.applyBtn.x, mb.applyBtn.y, mb.applyBtn.w, mb.applyBtn.h) then
            uygulaManuelErkekSkin(manualIdText)
            return
        end
    end

    -- Rastgele
    if isMouseIn(L.randomBtn.x, L.randomBtn.y, L.randomBtn.w, L.randomBtn.h) then
        rastgeleKombinYap()
        return
    end

    -- Kaydırma butonları
    if L.scrollUpBtn and isMouseIn(L.scrollUpBtn.x, L.scrollUpBtn.y, L.scrollUpBtn.w, L.scrollUpBtn.h) then
        rowScroll = math.max(0, rowScroll - 1)
        return
    end
    if L.scrollDownBtn and isMouseIn(L.scrollDownBtn.x, L.scrollDownBtn.y, L.scrollDownBtn.w, L.scrollDownBtn.h) then
        rowScroll = math.min(maxRowScroll, rowScroll + 1)
        return
    end

    -- Üst 3 Bölüm Geçişi (CJ Kıyafet / Erkek Skin / Kadın Skin)
    for _, b in ipairs(L.genderCard.btns) do
        if isMouseIn(b.x, b.y, b.w, b.h) then
            if mod ~= b.key then
                rowScroll = 0
                if b.key == "erkek_cj" then
                    editData = getDefaultErkekData()
                    seciliSlotKey = "ust"
                    onizlemeGuncelle(editData, true, true)
                elseif b.key == "erkek_skin" then
                    local firstMale = (katalog and katalog.maleSkins and katalog.maleSkins[1]) or { no = "1", skinId = 21 }
                    editData = {
                        cinsiyet  = "erkek",
                        erkekMod  = "skin",
                        skinId    = firstMale.skinId,
                        erkekNo   = firstMale.no,
                        clothes   = {},
                        fat       = 0,
                        muscle    = 150,
                        ton       = "orijinal",
                    }
                    seciliSlotKey = "erkekSkin"
                    manualIdText = tostring(firstMale.skinId)
                    onizlemeGuncelle(editData, true, false)
                else
                    editData = getDefaultKadinData()
                    seciliSlotKey = "kadinSkin"
                    onizlemeGuncelle(editData, true, false)
                end
            end
            return
        end
    end

    -- Parça / Kategori sekmesi
    for _, b in ipairs(L.slotCard.btns) do
        if isMouseIn(b.x, b.y, b.w, b.h) then
            if seciliSlotKey ~= b.key then
                seciliSlotKey = b.key
                rowScroll = 0
            end
            return
        end
    end

    -- Seçenek tıklama
    for _, item in ipairs(L.listCard.btns) do
        if isMouseIn(item.x, item.y, item.w, item.h) then
            local opt = item.opt
            if mod == "erkek_cj" then
                if seciliSlotKey == "vucut" then
                    editData.fat = opt.data.fat
                    editData.muscle = opt.data.muscle
                    onizlemeGuncelle(editData, false, true)
                elseif seciliSlotKey == "ton" then
                    editData.ton = opt.data.id
                    onizlemeGuncelle(editData, false, false)
                else
                    editData.clothes = editData.clothes or {}
                    if opt.data.id == "yok" then
                        editData.clothes[seciliSlotKey] = nil
                    else
                        editData.clothes[seciliSlotKey] = { tex = opt.data.tex, mod = opt.data.mod }
                    end
                    onizlemeGuncelle(editData, false, false)
                end
            elseif mod == "erkek_skin" then
                if seciliSlotKey == "erkekSkin" then
                    editData.skinId = opt.data.skinId
                    editData.erkekNo = opt.data.no
                    manualIdText = tostring(opt.data.skinId)
                    onizlemeGuncelle(editData, true, false)
                elseif seciliSlotKey == "ton" then
                    editData.ton = opt.data.id
                    onizlemeGuncelle(editData, false, false)
                end
            else
                if seciliSlotKey == "kadinSkin" then
                    editData.kadinNo = opt.data.no
                    editData.skinId = opt.data.skinId
                    onizlemeGuncelle(editData, true, false)
                elseif seciliSlotKey == "ton" then
                    editData.ton = opt.data.id
                    onizlemeGuncelle(editData, false, false)
                end
            end
            return
        end
    end

    -- Döndürme butonları
    for _, b in ipairs(L.rotBtns) do
        if isMouseIn(b.x, b.y, b.w, b.h) then
            if b.id == "spinL" then
                holdingSpin = -1
                targetRot = (targetRot - 25) % 360
            elseif b.id == "spinR" then
                holdingSpin = 1
                targetRot = (targetRot + 25) % 360
            elseif b.angle ~= nil then
                holdingSpin = 0
                targetRot = b.angle
            end
            return
        end
    end

    -- İptal
    if L.actBtns.iptal and isMouseIn(L.actBtns.iptal.x, L.actBtns.iptal.y, L.actBtns.iptal.w, L.actBtns.iptal.h) then
        if not zorunluMod then
            kapat(false)
        end
        return
    end

    -- Kaydet
    if L.actBtns.kaydet and isMouseIn(L.actBtns.kaydet.x, L.actBtns.kaydet.y, L.actBtns.kaydet.w, L.actBtns.kaydet.h) then
        panelHandlerKapat()
        showCursor(false)
        acik = false
        triggerServerEvent("karakterKaydet", resourceRoot, editData)
        return
    end

    -- Panel dışındaki sol alanda sürükleyerek döndürme
    if not isMouseIn(L.px, L.py, L.w, L.h) and isCursorShowing() then
        local cx = getCursorPosition()
        if cx then
            draggingPed = true
            lastDragX = cx * L.sw
        end
    end
end

local function panelKarakterYaz(char)
    if not acik or not manualInputFocused then return end
    if char:match("^%d$") and #manualIdText < 3 then
        if manualIdText == "0" then
            manualIdText = char
        else
            manualIdText = manualIdText .. char
        end
    end
end

local function panelTusBas(key, press)
    if not acik or not press or not manualInputFocused then return end
    if key == "backspace" then
        if #manualIdText > 0 then
            manualIdText = manualIdText:sub(1, #manualIdText - 1)
        end
    elseif key == "enter" or key == "num_enter" then
        setInputFocus(false)
        uygulaManuelErkekSkin(manualIdText)
    elseif key == "escape" then
        setInputFocus(false)
    end
end

local function panelTekerlek(key)
    if not acik or maxRowScroll <= 0 then return end
    if key == "mouse_wheel_up" then
        rowScroll = math.max(0, rowScroll - 1)
    elseif key == "mouse_wheel_down" then
        rowScroll = math.min(maxRowScroll, rowScroll + 1)
    end
end

function panelHandlerAc()
    if renderEkli then return end
    renderEkli = true
    addEventHandler("onClientRender", root, panelCiz)
    addEventHandler("onClientClick", root, panelTikla)
    addEventHandler("onClientCharacter", root, panelKarakterYaz)
    addEventHandler("onClientKey", root, panelTusBas)
    bindKey("mouse_wheel_up", "down", panelTekerlek)
    bindKey("mouse_wheel_down", "down", panelTekerlek)
end

function panelHandlerKapat()
    setInputFocus(false)
    if not renderEkli then return end
    renderEkli = false
    holdingSpin = 0
    draggingPed = false
    lastDragX = nil
    removeEventHandler("onClientRender", root, panelCiz)
    removeEventHandler("onClientClick", root, panelTikla)
    removeEventHandler("onClientCharacter", root, panelKarakterYaz)
    removeEventHandler("onClientKey", root, panelTusBas)
    unbindKey("mouse_wheel_up", "down", panelTekerlek)
    unbindKey("mouse_wheel_down", "down", panelTekerlek)
end

-- === Kapat (İptal) ===
function kapat(kaydedildi)
    if kaydedildi then return end
    panelHandlerKapat()
    showCursor(false)
    acik = false
    triggerServerEvent("karakterPanelIptal", resourceRoot)
end

-- === Panel göster ===
addEvent("panelGoster", true)
addEventHandler("panelGoster", resourceRoot, function(zorunlu, baslangicData)
    zorunluMod = (zorunlu == true)
    acik = true
    rowScroll = 0

    katalog = getPanelKataloglari()
    editData = deepCopy(baslangicData or getDefaultErkekData())
    if editData.cinsiyet ~= "kadin" then
        editData.cinsiyet = "erkek"
        editData.clothes = editData.clothes or {}
        if editData.erkekMod == "skin" and tonumber(editData.skinId) and tonumber(editData.skinId) > 0 then
            seciliSlotKey = "erkekSkin"
            manualIdText = tostring(editData.skinId)
        else
            editData.erkekMod = "cj"
            editData.skinId = 0
            seciliSlotKey = "ust"
            manualIdText = "21"
        end
    else
        seciliSlotKey = "kadinSkin"
        manualIdText = "21"
    end

    baseRot = (CHARACTER and CHARACTER.interior and CHARACTER.interior.rot) or 180
    targetRot = baseRot
    currentRot = baseRot
    holdingSpin = 0
    draggingPed = false
    lastDragX = nil

    onizlemeGuncelle(editData, true, true)

    panelHandlerAc()
    showCursor(true)
end)

-- === Panel gizle ===
addEvent("panelGizle", true)
addEventHandler("panelGizle", resourceRoot, function()
    panelHandlerKapat()
    showCursor(false)
    acik = false
end)

-- === ESC ile iptal (sadece zorunlu olmayan modda) ===
bindKey("escape", "down", function()
    if acik and not zorunluMod and not manualInputFocused then
        kapat(false)
    end
end)

-- === Resource durunca temizle ===
addEventHandler("onClientResourceStop", resourceRoot, function()
    panelHandlerKapat()
    if acik then
        showCursor(false)
        acik = false
    end
end)