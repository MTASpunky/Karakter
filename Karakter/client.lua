local playerKarakterData = {}
local playerShaders = {}
local loadedCustomModels = {}
local reportedErrors = {}

local hazirlandi = false
local panelAcik = false
local activePreviewData = nil

local CJ_SLOT_MAP = {
    ust      = 0,
    sac      = 1,
    pantolon = 2,
    ayakkabi = 3,
    kolye    = 13,
    saat     = 14,
    gozluk   = 15,
    sapka    = 16,
}

local CJ_CLOTHES_CONFIG = {
    { key = "ust",      isim = "Üst / Tişört", slotType = 0,  allowNone = false },
    { key = "pantolon", isim = "Pantolon",     slotType = 2,  allowNone = false },
    { key = "ayakkabi", isim = "Ayakkabı",     slotType = 3,  allowNone = false },
    { key = "sac",      isim = "Saç & Sakal",  slotType = 1,  allowNone = false },
    { key = "sapka",    isim = "Şapka",        slotType = 16, allowNone = true },
    { key = "gozluk",   isim = "Gözlük",       slotType = 15, allowNone = true },
    { key = "saat",     isim = "Saat",         slotType = 14, allowNone = true },
    { key = "kolye",    isim = "Kolye",        slotType = 13, allowNone = true },
}

local BODY_PRESETS = {
    { id = "zayif",   isim = "Zayıf",          fat = 0,   muscle = 0 },
    { id = "normal",  isim = "Normal",         fat = 50,  muscle = 150 },
    { id = "atletik", isim = "Atletik",        fat = 0,   muscle = 550 },
    { id = "kasli",   isim = "Çok Kaslı",      fat = 0,   muscle = 1000 },
    { id = "iri",     isim = "İri / Kilolu",   fat = 750, muscle = 250 },
}

local TON_PRESETS = {
    { id = "orijinal", isim = "Orijinal",      tint = { 1.00, 1.00, 1.00 }, blend = 0.00 },
    { id = "acik",     isim = "Açık / Parlak", tint = { 1.24, 1.18, 1.15 }, blend = 0.38 },
    { id = "bronz",    isim = "Sıcak / Bronz", tint = { 1.12, 0.90, 0.74 }, blend = 0.42 },
    { id = "koyu",     isim = "Koyu / Siyah",  tint = { 0.52, 0.50, 0.52 }, blend = 0.52 },
    { id = "pembe",    isim = "Pastel Pembe",  tint = { 1.18, 0.76, 0.96 }, blend = 0.40 },
    { id = "mavi",     isim = "Buz Mavisi",    tint = { 0.72, 0.92, 1.22 }, blend = 0.40 },
    { id = "altin",    isim = "Altın / Krem",  tint = { 1.18, 1.05, 0.75 }, blend = 0.36 },
}

local DEFAULT_MALE_SKINS = {
    { no = "1",  isim = "Spor Kapşonlu (21)",        skinId = 21 },
    { no = "2",  isim = "Kaykaycı / Sokak (23)",     skinId = 23 },
    { no = "3",  isim = "Kapşonlu Genç (29)",        skinId = 29 },
    { no = "4",  isim = "Gömlekli Şık (46)",         skinId = 46 },
    { no = "5",  isim = "Klasik Gündelik (60)",      skinId = 60 },
    { no = "6",  isim = "Takımlı İş Adamı (98)",     skinId = 98 },
    { no = "7",  isim = "Ceketli Genç (101)",        skinId = 101 },
    { no = "8",  isim = "Grove Yeşil Tarz (107)",    skinId = 107 },
    { no = "9",  isim = "Aztecas Sokak (115)",       skinId = 115 },
    { no = "10", isim = "Mafya / Siyah Ceket (124)", skinId = 124 },
    { no = "11", isim = "Resmi Takım (147)",         skinId = 147 },
    { no = "12", isim = "Beyaz Tişörtlü (170)",      skinId = 170 },
    { no = "13", isim = "Ceket & Kot (184)",         skinId = 184 },
    { no = "14", isim = "Modern Gözlüklü (240)",     skinId = 240 },
    { no = "15", isim = "Motorcu / Deri (247)",      skinId = 247 },
    { no = "16", isim = "Gösterişli Tarz (249)",     skinId = 249 },
    { no = "17", isim = "Atletik / Cesar (292)",     skinId = 292 },
    { no = "18", isim = "Wu Zi Mu / Takım (294)",    skinId = 294 },
    { no = "19", isim = "Claude / Deri (299)",       skinId = 299 },
    { no = "20", isim = "Şık Mafya (302)",           skinId = 302 },
    { no = "21", isim = "Polis Memuru (280)",        skinId = 280 },
    { no = "22", isim = "Özel Harekat / SWAT (285)", skinId = 285 },
    { no = "23", isim = "Ajan / Siyah Takım (165)",  skinId = 165 },
    { no = "24", isim = "Takımlı Koruma (163)",      skinId = 163 },
}

local DEFAULT_FEMALE_SKINS = {
    { no = "1",  isim = "Genç Siyah Elbise (12)",    skinId = 12 },
    { no = "2",  isim = "Kot & Beyaz Tişört (41)",   skinId = 41 },
    { no = "3",  isim = "Sarışın Günlük (56)",       skinId = 56 },
    { no = "4",  isim = "Şık Sosyete (91)",          skinId = 91 },
    { no = "5",  isim = "Sarışın Beyaz Tişört (93)", skinId = 93 },
    { no = "6",  isim = "Ofis / İş Kadını (141)",    skinId = 141 },
    { no = "7",  isim = "Resmi Takımlı (150)",       skinId = 150 },
    { no = "8",  isim = "Zarif Beyaz Bluz (192)",    skinId = 192 },
    { no = "9",  isim = "Kızıl Saçlı Kadın (193)",   skinId = 193 },
    { no = "10", isim = "Şapkalı Spor Tarz (190)",   skinId = 190 },
    { no = "11", isim = "Kot Ceketli Kadın (233)",   skinId = 233 },
    { no = "12", isim = "Modern Şık Kadın (216)",    skinId = 216 },
    { no = "13", isim = "Siyah Abiye / Elbise (40)", skinId = 40 },
    { no = "14", isim = "Spor Koşucu Kadın (55)",    skinId = 55 },
    { no = "15", isim = "Klasik Sokak Kadın (13)",   skinId = 13 },
    { no = "16", isim = "Günlük Rahat Tarz (69)",    skinId = 69 },
    { no = "17", isim = "Personel / Klasik (211)",   skinId = 211 },
    { no = "18", isim = "Kısa Saçlı Tarz (263)",     skinId = 263 },
    { no = "19", isim = "Klasik Takımlı (9)",        skinId = 9 },
}

local cjCatalog = {}
local maleSkins = {}
local maleLookup = {}
local femaleSkins = {}
local femaleLookup = {}
local validPedLookup = nil
local validPedList = nil

local function ensureValidPedList()
    if validPedLookup then return end
    validPedLookup = {}
    validPedList = {}
    if type(getValidPedModels) == "function" then
        for _, m in ipairs(getValidPedModels()) do
            local num = tonumber(m)
            if num then
                validPedLookup[num] = true
                validPedList[#validPedList + 1] = num
            end
        end
        table.sort(validPedList)
    end
end

function isGecerliPedSkinId(skinId)
    local num = tonumber(skinId)
    if not num or num < 0 then return false end
    ensureValidPedList()
    if next(validPedLookup) ~= nil then
        return validPedLookup[num] == true
    end
    return num <= 312
end

function stepGecerliPedSkinId(currentId, direction)
    ensureValidPedList()
    local cur = tonumber(currentId) or 0
    if validPedList and #validPedList > 0 then
        if direction > 0 then
            for _, m in ipairs(validPedList) do
                if m > cur then return m end
            end
            return validPedList[1]
        else
            for i = #validPedList, 1, -1 do
                if validPedList[i] < cur then return validPedList[i] end
            end
            return validPedList[#validPedList]
        end
    end
    local nxt = (cur + direction) % 313
    if nxt < 0 then nxt = 312 end
    return nxt
end

local function trimStr(s)
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function translateCJClothName(slotKey, tex, mod, num)
    local low = string.lower(tostring(tex or "") .. " " .. tostring(mod or ""))
    if slotKey == "ust" then
        if low:find("player_torso", 1, true) then return "Üstsüz" end
        if low:find("hoody", 1, true) then return "Kapşonlu #" .. num end
        if low:find("suit", 1, true) or low:find("tuxedo", 1, true) then return "Takım Ceket #" .. num end
        if low:find("jacket", 1, true) or low:find("leather", 1, true) then return "Ceket #" .. num end
        if low:find("vest", 1, true) then return "Atlet #" .. num end
        if low:find("shirtb", 1, true) or low:find("hawaii", 1, true) or low:find("plaid", 1, true) then return "Gömlek #" .. num end
        if low:find("jersey", 1, true) or low:find("bball", 1, true) then return "Forma #" .. num end
        if low:find("sweat", 1, true) or low:find("track", 1, true) then return "Eşofman Üst #" .. num end
        return "Tişört #" .. num
    elseif slotKey == "pantolon" then
        if low:find("player_legs", 1, true) then return "İç Çamaşırı" end
        if low:find("jeans", 1, true) then return "Kot Pantolon #" .. num end
        if low:find("shorts", 1, true) or low:find("boxer", 1, true) then return "Şort #" .. num end
        if low:find("track", 1, true) then return "Eşofman Alt #" .. num end
        if low:find("chinos", 1, true) or low:find("suit", 1, true) then return "Kumaş Pantolon #" .. num end
        if low:find("worktr", 1, true) then return "Kargo Pantolon #" .. num end
        return "Pantolon #" .. num
    elseif slotKey == "ayakkabi" then
        if low:find("foot", 1, true) then return "Yalınayak" end
        if low:find("boot", 1, true) or low:find("biker", 1, true) then return "Bot #" .. num end
        if low:find("sandal", 1, true) or low:find("flip", 1, true) then return "Terlik / Sandalet #" .. num end
        if low:find("bask", 1, true) or low:find("sneaker", 1, true) or low:find("conv", 1, true) then return "Spor Ayakkabı #" .. num end
        return "Ayakkabı #" .. num
    elseif slotKey == "sac" then
        if low:find("player_face", 1, true) then return "Klasik Kısa (CJ)" end
        if low:find("afro", 1, true) then return "Afro Saç #" .. num end
        if low:find("cornrows", 1, true) then return "Örgü Saç #" .. num end
        if low:find("mohawk", 1, true) then return "Mohawk #" .. num end
        if low:find("highfade", 1, true) or low:find("flattop", 1, true) then return "Fade / Dik Saç #" .. num end
        if low:find("beard", 1, true) or low:find("stache", 1, true) or low:find("goatee", 1, true) then return "Saç & Sakal #" .. num end
        return "Saç Stili #" .. num
    elseif slotKey == "sapka" then
        if low:find("band", 1, true) then return "Bandana #" .. num end
        if low:find("cowboy", 1, true) then return "Kovboy Şapka #" .. num end
        if low:find("skully", 1, true) or low:find("knit", 1, true) then return "Bere #" .. num end
        if low:find("helmet", 1, true) or low:find("moto", 1, true) then return "Kask #" .. num end
        if low:find("boater", 1, true) or low:find("bowler", 1, true) then return "Fötr Şapka #" .. num end
        return "Şapka #" .. num
    elseif slotKey == "gozluk" then
        if low:find("mask", 1, true) or low:find("bandmask", 1, true) then return "Maske #" .. num end
        if low:find("eyepatch", 1, true) then return "Göz Bandı" end
        if low:find("groucho", 1, true) then return "Komik Gözlük" end
        return "Gözlük #" .. num
    elseif slotKey == "saat" then
        return "Saat #" .. num
    elseif slotKey == "kolye" then
        if low:find("dogtag", 1, true) then return "Künye" end
        if low:find("cross", 1, true) then return "Kolye (Haç) #" .. num end
        return "Kolye / Zincir #" .. num
    end
    return "Seçenek #" .. num
end

local function parseSkinTxtFile(filePath, defaultList, fallbackPrefix)
    local parsed = {}
    if fileExists(filePath) then
        local f = fileOpen(filePath, true)
        if f then
            local icerik = fileRead(f, fileGetSize(f))
            fileClose(f)
            if icerik and icerik ~= "" then
                icerik = icerik:gsub("^\239\187\191", ""):gsub("\r\n", "\n"):gsub("\r", "\n")
                for satir in icerik:gmatch("[^\n]+") do
                    satir = trimStr(satir)
                    if satir ~= "" and not satir:match("^%-%-") and not satir:match("^#") and not satir:match("^//") then
                        local parts = {}
                        for parca in (satir .. "|"):gmatch("([^|]*)|") do
                            parts[#parts + 1] = trimStr(parca)
                        end
                        if #parts >= 3 then
                            local no = parts[1]
                            local isim = parts[2]
                            local sid = tonumber(parts[3])
                            local txd = (parts[4] and parts[4] ~= "") and parts[4] or nil
                            local dff = (parts[5] and parts[5] ~= "") and parts[5] or nil
                            if no ~= "" and sid and sid > 0 then
                                parsed[#parsed + 1] = {
                                    no = tostring(no),
                                    isim = (isim ~= "" and isim) or (fallbackPrefix .. " " .. tostring(sid)),
                                    skinId = sid,
                                    txd = txd,
                                    dff = dff,
                                }
                            end
                        end
                    end
                end
            end
        end
    end

    local result = (#parsed > 0) and parsed or defaultList
    local lookup = {}
    for _, item in ipairs(result) do
        lookup[item.no] = item
    end
    return result, lookup
end

local function loadCJCatalog()
    cjCatalog = {}
    for _, cfg in ipairs(CJ_CLOTHES_CONFIG) do
        local items = {}
        if cfg.allowNone then
            items[#items + 1] = {
                id = "yok",
                isim = "Yok / Çıkar",
                tex = nil,
                mod = nil,
            }
        end
        if type(getClothesByTypeIndex) == "function" then
            local idx = 0
            local num = 1
            while idx <= 120 do
                local tex, mod = getClothesByTypeIndex(cfg.slotType, idx)
                if not tex then break end
                items[#items + 1] = {
                    id = tex .. ":" .. mod,
                    isim = translateCJClothName(cfg.key, tex, mod, num),
                    tex = tex,
                    mod = mod,
                }
                idx = idx + 1
                num = num + 1
            end
        end
        cjCatalog[cfg.key] = items
    end
end

local function ensureCatalogsReady()
    if hazirlandi then return end
    ensureValidPedList()
    maleSkins, maleLookup = parseSkinTxtFile("ErkekListe.txt", DEFAULT_MALE_SKINS, "Erkek Skin")
    femaleSkins, femaleLookup = parseSkinTxtFile("KadinListe.txt", DEFAULT_FEMALE_SKINS, "Kadın Skin")
    loadCJCatalog()
    hazirlandi = true
end

function getPanelKataloglari()
    ensureCatalogsReady()
    return {
        cjSlots         = CJ_CLOTHES_CONFIG,
        cjCatalog       = cjCatalog,
        bodyPresets     = BODY_PRESETS,
        tonPresets      = TON_PRESETS,
        maleSkins       = maleSkins,
        femaleSkins     = femaleSkins,
    }
end

local function findClothInCatalog(slotKey, patterns, fallbackIndex)
    local list = cjCatalog[slotKey] or {}
    for _, pat in ipairs(patterns or {}) do
        for _, item in ipairs(list) do
            if item.tex and string.lower(item.tex):find(pat, 1, true) then
                return { tex = item.tex, mod = item.mod }
            end
        end
    end
    local fb = list[fallbackIndex] or list[1]
    if fb and fb.tex and fb.mod then
        return { tex = fb.tex, mod = fb.mod }
    end
    return nil
end

function getDefaultErkekData()
    ensureCatalogsReady()
    return {
        cinsiyet  = "erkek",
        erkekMod  = "cj",
        skinId    = 0,
        erkekNo   = "0",
        fat       = 0,
        muscle    = 150,
        ton       = "orijinal",
        clothes   = {
            ust      = findClothInCatalog("ust", { "tshirtilovels", "tshirt", "hoody", "vestblack" }, 3),
            pantolon = findClothInCatalog("pantolon", { "jeansdenim", "worktr", "chinos" }, 3),
            ayakkabi = findClothInCatalog("ayakkabi", { "sneaker", "bask", "conv" }, 2),
            sac      = findClothInCatalog("sac", { "highfade", "player_face", "flattop" }, 1),
        },
    }
end

function getDefaultKadinData()
    ensureCatalogsReady()
    local first = femaleSkins[1] or { no = "1", skinId = 12 }
    return {
        cinsiyet  = "kadin",
        skinId    = first.skinId,
        kadinNo   = first.no,
        ton       = "orijinal",
    }
end

-- === Ton Shader Yönetimi ===
local function getTonPreset(tonId)
    for _, p in ipairs(TON_PRESETS) do
        if p.id == tonId then return p end
    end
    return TON_PRESETS[1]
end

local function destroyPlayerShader(ped)
    local sh = playerShaders[ped]
    if sh and isElement(sh) then
        destroyElement(sh)
    end
    playerShaders[ped] = nil
end

local function applyTonShader(ped, tonId)
    if not isElement(ped) then return end
    local preset = getTonPreset(tonId)
    if not preset or preset.blend <= 0.01 then
        destroyPlayerShader(ped)
        return
    end

    local sh = playerShaders[ped]
    if not sh or not isElement(sh) then
        sh = dxCreateShader("ton.fx", 0, 0, false, "ped")
        if not sh then return end
        playerShaders[ped] = sh
        engineApplyShaderToWorldTexture(sh, "*", ped)
    end
    dxSetShaderValue(sh, "gTint", preset.tint[1], preset.tint[2], preset.tint[3])
    dxSetShaderValue(sh, "gBlend", preset.blend)
end

-- === Opsiyonel Özel Erkek/Kadın TXD/DFF Yükleme ===
local function ensureCustomSkinModel(prefix, item)
    if not item or (not item.txd and not item.dff) then
        return tonumber(item and item.skinId) or 21
    end
    local key = prefix .. ":" .. tostring(item.no)
    if loadedCustomModels[key] then
        return loadedCustomModels[key].modelId
    end

    local baseId = tonumber(item.skinId) or 21
    local targetModelId = nil
    local isCustom = false

    if type(engineRequestModel) == "function" then
        local reqId = engineRequestModel("ped", baseId)
        if reqId and reqId ~= false then
            targetModelId = reqId
            isCustom = true
        end
    end
    if not targetModelId then
        targetModelId = baseId
        isCustom = false
        engineRestoreModel(targetModelId)
    end

    local ok = true
    local hata = nil
    if item.txd then
        if fileExists(item.txd) then
            local txd = engineLoadTXD(item.txd, true)
            if not (txd and engineImportTXD(txd, targetModelId)) then
                ok = false
                hata = "TXD yüklenemedi: " .. item.txd
            end
        else
            ok = false
            hata = "TXD bulunamadı: " .. item.txd
        end
    end
    if item.dff then
        if fileExists(item.dff) then
            local dff = engineLoadDFF(item.dff)
            if not (dff and engineReplaceModel(dff, targetModelId, false)) then
                ok = false
                hata = (hata and (hata .. " | ") or "") .. "DFF yüklenemedi: " .. item.dff
            end
        else
            ok = false
            hata = (hata and (hata .. " | ") or "") .. "DFF bulunamadı: " .. item.dff
        end
    end

    if ok then
        loadedCustomModels[key] = { modelId = targetModelId, isCustom = isCustom }
        reportedErrors[key] = nil
        return targetModelId
    else
        if isCustom and type(engineFreeModel) == "function" then
            engineFreeModel(targetModelId)
        else
            engineRestoreModel(targetModelId)
        end
        if hata and not reportedErrors[key] then
            reportedErrors[key] = true
            outputDebugString("[Karakter] " .. hata, 1)
        end
        return baseId
    end
end

-- === Client Ön İzleme & Senkronizasyon ===
local function applyCJClothesClient(ped, clothesTable)
    if not isElement(ped) or getElementModel(ped) ~= 0 then return end
    for t = 0, 17 do
        removePedClothes(ped, t)
    end
    if type(clothesTable) == "table" then
        for slotName, slotType in pairs(CJ_SLOT_MAP) do
            local entry = clothesTable[slotName]
            if type(entry) == "table" and entry.tex and entry.mod then
                addPedClothes(ped, entry.tex, entry.mod, slotType)
            end
        end
    end
end

local function applyFullClientVisual(ped, data, isLocalPreview)
    if not isElement(ped) or type(data) ~= "table" then return end
    ensureCatalogsReady()

    if data.cinsiyet == "erkek" then
        if data.erkekMod == "skin" and tonumber(data.skinId) and tonumber(data.skinId) > 0 then
            local item = data.erkekNo and maleLookup[tostring(data.erkekNo)] or nil
            if item and (item.txd or item.dff) then
                local customId = ensureCustomSkinModel("erkek", item)
                if getElementModel(ped) ~= customId then
                    setElementModel(ped, customId)
                end
            end
        else
            if isLocalPreview and getElementModel(ped) == 0 then
                applyCJClothesClient(ped, data.clothes)
            end
        end
        applyTonShader(ped, data.ton or "orijinal")
    else
        local item = data.kadinNo and femaleLookup[tostring(data.kadinNo)] or nil
        if item and (item.txd or item.dff) then
            local customId = ensureCustomSkinModel("kadin", item)
            if getElementModel(ped) ~= customId then
                setElementModel(ped, customId)
            end
        end
        applyTonShader(ped, data.ton or "orijinal")
    end
end

function onizlemeGuncelle(data, modelDegistir, statDegistir)
    if not panelAcik or type(data) ~= "table" then return end
    activePreviewData = data

    if modelDegistir then
        local hedefModel
        if data.cinsiyet == "erkek" then
            hedefModel = (data.erkekMod == "skin" and tonumber(data.skinId) and tonumber(data.skinId) > 0) and tonumber(data.skinId) or 0
        else
            hedefModel = tonumber(data.skinId) or 12
        end
        triggerServerEvent("karakterModelOnizle", resourceRoot, hedefModel)
    end
    if statDegistir then
        triggerServerEvent("karakterStatOnizle", resourceRoot, data.fat or 0, data.muscle or 0)
    end

    applyFullClientVisual(localPlayer, data, true)
end

addEvent("karakterTopluUygula", true)
addEventHandler("karakterTopluUygula", resourceRoot, function(targetPlayer, data)
    if not isElement(targetPlayer) or type(data) ~= "table" then return end
    ensureCatalogsReady()
    playerKarakterData[targetPlayer] = data
    if targetPlayer == localPlayer and panelAcik then return end
    applyFullClientVisual(targetPlayer, data, false)
end)

-- Sunucu modeli 0'a çevirince aktif CJ önizlemesini veya ekstra skini anında giydir
addEventHandler("onClientElementModelChange", root, function(_, newModel)
    if getElementType(source) ~= "player" then return end
    local hedef = source
    setTimer(function()
        if not isElement(hedef) then return end
        if hedef == localPlayer and panelAcik and activePreviewData then
            if activePreviewData.cinsiyet == "erkek" then
                if activePreviewData.erkekMod ~= "skin" and tonumber(newModel) == 0 then
                    applyCJClothesClient(localPlayer, activePreviewData.clothes)
                end
                applyFullClientVisual(localPlayer, activePreviewData, true)
            elseif activePreviewData.cinsiyet == "kadin" then
                applyFullClientVisual(localPlayer, activePreviewData, true)
            end
            return
        end
        local d = playerKarakterData[hedef]
        if d then
            applyFullClientVisual(hedef, d, false)
        end
    end, 50, 1)
end)

-- === Kabin Kamerası ===
local function kameraAyarla()
    local i = CHARACTER.interior
    local rad = math.rad(i.rot)
    local fx, fy = -math.sin(rad), math.cos(rad)
    local rx, ry = math.cos(rad), math.sin(rad)

    local camX = i.x + fx * 2.55
    local camY = i.y + fy * 2.55
    local camZ = i.z + 0.28

    local lookX = i.x - rx * 0.46
    local lookY = i.y - ry * 0.46
    local lookZ = i.z + 0.05

    setCameraMatrix(camX, camY, camZ, lookX, lookY, lookZ)
end

-- === Panel Aç / Kapat ===
addEvent("karakterPaneliAc", true)
addEventHandler("karakterPaneliAc", resourceRoot, function(zorunluMu, mevcutVeri)
    if panelAcik then return end
    panelAcik = true
    ensureCatalogsReady()

    local baslangic = (type(mevcutVeri) == "table" and mevcutVeri) or getDefaultErkekData()
    activePreviewData = baslangic

    setElementRotation(localPlayer, 0, 0, CHARACTER.interior.rot, "default", true)
    kameraAyarla()

    setTimer(function()
        if panelAcik then
            if activePreviewData then
                applyFullClientVisual(localPlayer, activePreviewData, true)
            end
            kameraAyarla()
        end
    end, 150, 1)

    triggerEvent("panelGoster", resourceRoot, zorunluMu == true, baslangic)
end)

addEvent("karakterPanelKapat", true)
addEventHandler("karakterPanelKapat", resourceRoot, function()
    if not panelAcik then return end
    panelAcik = false
    activePreviewData = nil
    setCameraTarget(localPlayer)
    triggerEvent("panelGizle", resourceRoot)
end)

-- === Başlangıç ve Temizlik ===
addEventHandler("onClientResourceStart", resourceRoot, function()
    ensureCatalogsReady()
    triggerServerEvent("karakterClientHazir", resourceRoot)
end)

addEventHandler("onClientElementStreamIn", root, function()
    if getElementType(source) == "player" and playerKarakterData[source] then
        applyFullClientVisual(source, playerKarakterData[source], false)
    end
end)

addEventHandler("onClientPlayerQuit", root, function()
    playerKarakterData[source] = nil
    destroyPlayerShader(source)
end)

addEventHandler("onClientResourceStop", resourceRoot, function()
    if panelAcik then
        setCameraTarget(localPlayer)
    end
    for ped in pairs(playerShaders) do
        destroyPlayerShader(ped)
    end
    playerShaders = {}
    playerKarakterData = {}
    activePreviewData = nil
    for _, entry in pairs(loadedCustomModels) do
        if entry.isCustom and type(engineFreeModel) == "function" then
            engineFreeModel(entry.modelId)
        else
            engineRestoreModel(entry.modelId)
        end
    end
    loadedCustomModels = {}
end)
