-- === CJ Kıyafet, Erkek Ekstra Skin & Kadın Skin/Stil Yönetim Sistemi ===
local karakterler = {}
local online = {}
local oncekiKonum = {}
local panelAcik = {}
local zorunluAcik = {}
local spawned = {}
local clientHazir = {}
local bekleyenZorunluPanel = {}

local DEFAULT_SPAWN = {
    x = 1481.0,
    y = -1771.0,
    z = 18.79,
    rz = 0,
    int = 0,
    dim = 0,
}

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

local validPedLookup = nil
local function isValidSkinId(skinId)
    local idNum = tonumber(skinId)
    if not idNum or idNum < 0 then return false end
    if not validPedLookup and type(getValidPedModels) == "function" then
        validPedLookup = {}
        for _, m in ipairs(getValidPedModels()) do
            validPedLookup[tonumber(m)] = true
        end
    end
    if validPedLookup then
        return validPedLookup[idNum] == true
    end
    return idNum <= 312
end

local function findDefaultCloth(slotType, preferredList, fallbackIdx)
    if type(getClothesByTypeIndex) ~= "function" then return nil end
    local firstValid = nil
    local fallbackItem = nil
    for idx = 0, 120 do
        local tex, mod = getClothesByTypeIndex(slotType, idx)
        if not tex then break end
        if idx > 0 and not firstValid then
            firstValid = { tex = tex, mod = mod }
        end
        if idx == fallbackIdx then
            fallbackItem = { tex = tex, mod = mod }
        end
        if preferredList then
            local low = string.lower(tex)
            for _, pat in ipairs(preferredList) do
                if low:find(pat, 1, true) then
                    return { tex = tex, mod = mod }
                end
            end
        end
    end
    return fallbackItem or firstValid
end

local function buildDefaultCJRecord()
    return {
        cinsiyet  = "erkek",
        erkekMod  = "cj",
        skinId    = 0,
        erkekNo   = "0",
        fat       = 0,
        muscle    = 150,
        ton       = "orijinal",
        clothes   = {
            ust      = findDefaultCloth(0, { "tshirtilovels", "tshirt", "hoody", "vestblack" }, 2),
            sac      = findDefaultCloth(1, { "highfade", "player_face", "flattop" }, 0),
            pantolon = findDefaultCloth(2, { "jeansdenim", "worktr", "chinos" }, 2),
            ayakkabi = findDefaultCloth(3, { "sneaker", "bask", "conv" }, 1),
        },
    }
end

local function getDefaultFemaleSkin()
    return tonumber(CHARACTER.defaultFemaleSkin) or 12
end

-- Eski veya yeni CJ / Ekstra Erkek Skin / Kadın kayıtlarını tek formata çevir
local function normalizeKayit(kayit)
    if type(kayit) ~= "table" then return nil end

    -- Eski SkinListe.txt kaydı uyumluluğu
    if not kayit.cinsiyet and tonumber(kayit.skinId) ~= nil then
        local sid = tonumber(kayit.skinId)
        if tostring(kayit.kategori) == "kadin" then
            return {
                cinsiyet  = "kadin",
                skinId    = isValidSkinId(sid) and sid or getDefaultFemaleSkin(),
                kadinNo   = tostring(kayit.no or "1"),
                ton       = "orijinal",
            }
        elseif sid == 0 then
            return buildDefaultCJRecord()
        else
            return {
                cinsiyet  = "erkek",
                erkekMod  = "skin",
                skinId    = isValidSkinId(sid) and sid or 21,
                erkekNo   = tostring(kayit.no or ""),
                clothes   = {},
                fat       = 0,
                muscle    = 150,
                ton       = "orijinal",
            }
        end
    end

    if kayit.cinsiyet == "erkek" then
        local temizClothes = {}
        if type(kayit.clothes) == "table" then
            for slotName in pairs(CJ_SLOT_MAP) do
                local item = kayit.clothes[slotName]
                if type(item) == "table" and type(item.tex) == "string" and item.tex ~= "" and type(item.mod) == "string" and item.mod ~= "" then
                    temizClothes[slotName] = { tex = item.tex, mod = item.mod }
                end
            end
        end

        local sid = tonumber(kayit.skinId) or 0
        local mod = tostring(kayit.erkekMod or ((sid > 0) and "skin" or "cj"))
        if mod ~= "skin" or sid <= 0 or not isValidSkinId(sid) then
            mod = "cj"
            sid = 0
        end

        return {
            cinsiyet  = "erkek",
            erkekMod  = mod,
            skinId    = sid,
            erkekNo   = (mod == "skin") and tostring(kayit.erkekNo or "") or "0",
            clothes   = temizClothes,
            fat       = math.max(0, math.min(1000, tonumber(kayit.fat) or 0)),
            muscle    = math.max(0, math.min(1000, tonumber(kayit.muscle) or 0)),
            ton       = tostring(kayit.ton or "orijinal"),
        }
    elseif kayit.cinsiyet == "kadin" then
        local sid = tonumber(kayit.skinId) or getDefaultFemaleSkin()
        if not isValidSkinId(sid) then sid = getDefaultFemaleSkin() end
        return {
            cinsiyet  = "kadin",
            skinId    = sid,
            kadinNo   = tostring(kayit.kadinNo or "1"),
            ton       = tostring(kayit.ton or "orijinal"),
        }
    end

    return nil
end

local function gecerliKayitMi(kayit)
    return normalizeKayit(kayit) ~= nil
end

-- === Yetkili kontrolü ===
function isYetkili(player)
    if not isElement(player) then return false end
    if getElementType(player) ~= "player" then return true end
    local acc = getPlayerAccount(player)
    if not acc or isGuestAccount(acc) then return false end
    local accName = getAccountName(acc)
    for aclName in pairs(CHARACTER.allowedACLs) do
        local grup = aclGetGroup(aclName)
        if grup and isObjectInACLGroup("user." .. accName, grup) then
            return true
        end
    end
    return false
end

-- === Dosya işlemleri ===
local function dosyaYolu()
    return CHARACTER.saveFile
end

local function dosyaOku()
    if not fileExists(dosyaYolu()) then return {} end
    local file = fileOpen(dosyaYolu(), true)
    if not file then return {} end
    local icerik = fileRead(file, fileGetSize(file))
    fileClose(file)
    if not icerik or icerik == "" then return {} end
    local veri = fromJSON(icerik)
    if type(veri) ~= "table" then return {} end
    return veri
end

local function dosyaYaz(veri)
    local file = fileCreate(dosyaYolu())
    if not file then
        outputDebugString("[Karakter] Dosya yazilamadi!", 1)
        return false
    end
    fileWrite(file, toJSON(veri))
    fileClose(file)
    return true
end

local function getAccName(player)
    if not isElement(player) then return nil end
    local acc = getPlayerAccount(player)
    if not acc or isGuestAccount(acc) then return nil end
    return getAccountName(acc)
end

-- === Sunucu tarafı karakter, CJ kıyafet & ekstra skin uygulama ===
local function uygulaServer(player, rawKayit)
    if not isElement(player) then return end
    local kayit = normalizeKayit(rawKayit) or buildDefaultCJRecord()

    if kayit.cinsiyet == "erkek" then
        if kayit.erkekMod == "skin" and tonumber(kayit.skinId) and tonumber(kayit.skinId) > 0 then
            local hedefSkin = tonumber(kayit.skinId)
            if getElementModel(player) ~= hedefSkin then
                setElementModel(player, hedefSkin)
            end
            setPedHeadless(player, false)
        else
            if getElementModel(player) ~= 0 then
                setElementModel(player, 0)
            end
            setPedHeadless(player, false)

            for t = 0, 17 do
                removePedClothes(player, t)
            end
            if type(kayit.clothes) == "table" then
                for slotName, slotType in pairs(CJ_SLOT_MAP) do
                    local item = kayit.clothes[slotName]
                    if item and item.tex and item.mod then
                        addPedClothes(player, item.tex, item.mod, slotType)
                    end
                end
            end

            setPedStat(player, 21, tonumber(kayit.fat) or 0)
            setPedStat(player, 23, tonumber(kayit.muscle) or 0)
        end
    else
        local hedefSkin = tonumber(kayit.skinId) or getDefaultFemaleSkin()
        if getElementModel(player) ~= hedefSkin then
            setElementModel(player, hedefSkin)
        end
        setPedHeadless(player, false)
    end
end

local function kabindeMi(player)
    if not isElement(player) then return false end
    local i = CHARACTER.interior
    return getElementInterior(player) == i.interior and getElementDimension(player) == i.dimension
end

local function kabineTasi(player, mevcutKayit)
    if not isElement(player) then return end
    local i = CHARACTER.interior
    setElementInterior(player, i.interior, i.x, i.y, i.z)
    setElementPosition(player, i.x, i.y, i.z)
    setElementRotation(player, 0, 0, i.rot)
    setElementDimension(player, i.dimension)
    uygulaServer(player, mevcutKayit or buildDefaultCJRecord())
    setElementFrozen(player, true)
end

local function eskiKonumaDondur(player)
    if not isElement(player) then return end
    local konum = oncekiKonum[player]
    oncekiKonum[player] = nil
    if not konum then
        konum = DEFAULT_SPAWN
    end
    local accName = online[player] or getAccName(player)
    local kayit = accName and karakterler[accName] or nil
    setElementInterior(player, konum.int or 0, konum.x, konum.y, konum.z)
    setElementPosition(player, konum.x, konum.y, konum.z)
    setElementRotation(player, 0, 0, konum.rz or 0)
    setElementDimension(player, konum.dim or 0)
    setElementFrozen(player, false)
    uygulaServer(player, kayit)
end

local function karakteriSenkronizeEt(player, rawKayit)
    local kayit = normalizeKayit(rawKayit)
    if not isElement(player) or not kayit then return end
    for hedef in pairs(clientHazir) do
        if isElement(hedef) then
            triggerClientEvent(hedef, "karakterTopluUygula", resourceRoot, player, kayit)
        end
    end
end

local function tumKarakterleriGonder(alici)
    if not isElement(alici) then return end
    for _, p in ipairs(getElementsByType("player")) do
        local accName = online[p] or getAccName(p)
        local kayit = accName and normalizeKayit(karakterler[accName]) or nil
        if kayit then
            triggerClientEvent(alici, "karakterTopluUygula", resourceRoot, p, kayit)
        end
    end
end

local function panelAc(player, zorunlu)
    if not isElement(player) then return false end
    if panelAcik[player] then return false end
    if not clientHazir[player] then return false end

    local accName = online[player] or getAccName(player)
    if not accName then
        if not zorunlu then
            outputChatBox("#ff0000Önce hesabına giriş yapmalısın!", player, 255, 255, 255, true)
        end
        return false
    end
    online[player] = accName

    if isPedInVehicle(player) then
        removePedFromVehicle(player)
    end

    if not kabindeMi(player) then
        local px, py, pz = getElementPosition(player)
        local _, _, rz = getElementRotation(player)
        oncekiKonum[player] = {
            x = px,
            y = py,
            z = pz,
            rz = rz,
            dim = getElementDimension(player),
            int = getElementInterior(player),
        }
    elseif not oncekiKonum[player] then
        oncekiKonum[player] = {
            x = DEFAULT_SPAWN.x,
            y = DEFAULT_SPAWN.y,
            z = DEFAULT_SPAWN.z,
            rz = DEFAULT_SPAWN.rz,
            dim = DEFAULT_SPAWN.dim,
            int = DEFAULT_SPAWN.int,
        }
    end

    panelAcik[player] = true
    zorunluAcik[player] = (zorunlu == true)
    bekleyenZorunluPanel[player] = nil

    local mevcut = normalizeKayit(karakterler[accName]) or false
    kabineTasi(player, mevcut)
    triggerClientEvent(player, "karakterPaneliAc", resourceRoot, zorunlu == true, mevcut)
    return true
end

-- === Ortak kontrol ===
local function karakterKontrol(player)
    if not isElement(player) then return end
    local accName = getAccName(player)
    if not accName then return end
    online[player] = accName

    local kayit = normalizeKayit(karakterler[accName])
    if kayit then
        karakterler[accName] = kayit
        bekleyenZorunluPanel[player] = nil
        if not panelAcik[player] and not isPedDead(player) then
            uygulaServer(player, kayit)
            karakteriSenkronizeEt(player, kayit)
        end
    else
        if panelAcik[player] then return end
        if spawned[player] then
            if clientHazir[player] then
                panelAc(player, true)
            else
                bekleyenZorunluPanel[player] = true
            end
        else
            bekleyenZorunluPanel[player] = true
        end
    end
end

-- === Resource başlarken ===
addEventHandler("onResourceStart", resourceRoot, function()
    local ham = dosyaOku()
    local sayi = 0
    for accName, raw in pairs(ham) do
        local norm = normalizeKayit(raw)
        if norm then
            karakterler[accName] = norm
            sayi = sayi + 1
        end
    end
    outputDebugString("[Karakter] " .. sayi .. " kayit yuklendi.")

    for _, p in ipairs(getElementsByType("player")) do
        local px, py, pz = getElementPosition(p)
        if not isPedDead(p) and (px ~= 0 or py ~= 0 or pz ~= 0) then
            spawned[p] = true
        end
        local accName = getAccName(p)
        if accName then
            online[p] = accName
        end
    end
end)

-- === Client dosyaları hazır olunca ===
addEvent("karakterClientHazir", true)
addEventHandler("karakterClientHazir", resourceRoot, function()
    local player = client
    if not isElement(player) then return end
    clientHazir[player] = true

    tumKarakterleriGonder(player)

    local accName = getAccName(player)
    if accName then
        online[player] = accName
        local kayit = normalizeKayit(karakterler[accName])
        if kayit then
            if not isPedDead(player) then
                uygulaServer(player, kayit)
                karakteriSenkronizeEt(player, kayit)
            end
        elseif (bekleyenZorunluPanel[player] or spawned[player]) and spawned[player] then
            karakterKontrol(player)
        end
    end
end)

-- === Login ===
addEventHandler("onPlayerLogin", root, function(_, account)
    local player = source
    if not isElement(player) or not account then return end
    local accName = getAccountName(account)
    online[player] = accName

    local kayit = normalizeKayit(karakterler[accName])
    if kayit then
        setTimer(function()
            if isElement(player) then
                karakterKontrol(player)
            end
        end, 400, 1)
    else
        bekleyenZorunluPanel[player] = true
        setTimer(function()
            if not isElement(player) then return end
            if gecerliKayitMi(karakterler[accName]) or panelAcik[player] then return end
            if spawned[player] then
                karakterKontrol(player)
            end
        end, 500, 1)

        -- Eğer sunucuda ayrı bir spawn scripti oyuncuyu hiç spawn etmezse güvenli fallback
        setTimer(function()
            if not isElement(player) then return end
            if gecerliKayitMi(karakterler[accName]) or panelAcik[player] then return end
            if not spawned[player] then
                local px, py, pz = getElementPosition(player)
                if isPedDead(player) or (px == 0 and py == 0 and pz == 0) then
                    spawnPlayer(player, DEFAULT_SPAWN.x, DEFAULT_SPAWN.y, DEFAULT_SPAWN.z, DEFAULT_SPAWN.rz, 0, DEFAULT_SPAWN.int, DEFAULT_SPAWN.dim)
                    setCameraTarget(player, player)
                else
                    spawned[player] = true
                    karakterKontrol(player)
                end
            else
                karakterKontrol(player)
            end
        end, 2500, 1)
    end
end)

-- === Spawn ===
addEventHandler("onPlayerSpawn", root, function()
    local player = source
    if not isElement(player) then return end
    spawned[player] = true

    if panelAcik[player] then
        if not kabindeMi(player) then
            local px, py, pz = getElementPosition(player)
            local _, _, rz = getElementRotation(player)
            oncekiKonum[player] = {
                x = px,
                y = py,
                z = pz,
                rz = rz,
                dim = getElementDimension(player),
                int = getElementInterior(player),
            }
        end
        setTimer(function()
            if isElement(player) and panelAcik[player] then
                local accName = online[player] or getAccName(player)
                kabineTasi(player, accName and karakterler[accName] or nil)
            end
        end, 150, 1)
        return
    end

    setTimer(function()
        if isElement(player) then
            karakterKontrol(player)
        end
    end, 250, 1)

    setTimer(function()
        if not isElement(player) or panelAcik[player] or isPedDead(player) then return end
        local accName = online[player] or getAccName(player)
        local kayit = accName and normalizeKayit(karakterler[accName]) or nil
        if kayit then
            local hedefModel = (kayit.cinsiyet == "erkek") and ((kayit.erkekMod == "skin" and tonumber(kayit.skinId)) or 0) or (tonumber(kayit.skinId) or getDefaultFemaleSkin())
            if getElementModel(player) ~= hedefModel then
                uygulaServer(player, kayit)
            end
            karakteriSenkronizeEt(player, kayit)
        end
    end, 1200, 1)
end)

-- === Panel içi model / vücut önizlemesi ===
addEvent("karakterModelOnizle", true)
addEventHandler("karakterModelOnizle", resourceRoot, function(modelId)
    local player = client
    if not isElement(player) or not panelAcik[player] then return end
    local idNum = tonumber(modelId)
    if idNum and isValidSkinId(idNum) and getElementModel(player) ~= idNum then
        setElementModel(player, idNum)
        setPedHeadless(player, false)
    end
end)

addEvent("karakterStatOnizle", true)
addEventHandler("karakterStatOnizle", resourceRoot, function(fat, muscle)
    local player = client
    if not isElement(player) or not panelAcik[player] then return end
    if getElementModel(player) == 0 then
        setPedStat(player, 21, math.max(0, math.min(1000, tonumber(fat) or 0)))
        setPedStat(player, 23, math.max(0, math.min(1000, tonumber(muscle) or 0)))
    end
end)

-- === Karakter & kıyafet kaydet ===
addEvent("karakterKaydet", true)
addEventHandler("karakterKaydet", resourceRoot, function(data)
    local player = client
    if not isElement(player) or type(data) ~= "table" then return end

    local accName = online[player] or getAccName(player)
    if not accName then
        outputChatBox("#ff0000Karakter kaydedilemedi (hesap yok).", player, 255, 255, 255, true)
        return
    end
    online[player] = accName

    local temizData = normalizeKayit(data)
    if not temizData then
        outputChatBox("#ff0000Lütfen geçerli bir karakter ve kıyafet seçin!", player, 255, 255, 255, true)
        return
    end

    karakterler[accName] = temizData

    if dosyaYaz(karakterler) then
        local etiket
        if temizData.cinsiyet == "erkek" then
            etiket = (temizData.erkekMod == "skin") and ("Erkek Skin #" .. tostring(temizData.skinId)) or "CJ Kıyafet Kombini"
        else
            etiket = "Kadın Skin #" .. tostring(temizData.skinId)
        end
        outputChatBox("#00ff00Karakterin başarıyla kaydedildi! (" .. etiket .. ")", player, 255, 255, 255, true)
    else
        outputChatBox("#ff0000Dosyaya yazilamadi!", player, 255, 255, 255, true)
    end

    panelAcik[player] = nil
    zorunluAcik[player] = nil
    bekleyenZorunluPanel[player] = nil
    eskiKonumaDondur(player)
    karakteriSenkronizeEt(player, temizData)
    triggerClientEvent(player, "karakterPanelKapat", resourceRoot)
end)

-- === İptal ===
addEvent("karakterPanelIptal", true)
addEventHandler("karakterPanelIptal", resourceRoot, function()
    local player = client
    if not isElement(player) or not panelAcik[player] then return end
    if zorunluAcik[player] then return end

    panelAcik[player] = nil
    zorunluAcik[player] = nil
    eskiKonumaDondur(player)

    local accName = online[player] or getAccName(player)
    local kayit = accName and normalizeKayit(karakterler[accName]) or nil
    if kayit then
        karakteriSenkronizeEt(player, kayit)
    end
    triggerClientEvent(player, "karakterPanelKapat", resourceRoot)
end)

-- === Komutlar: /kiyafet, /karakterayarla, /skinayarla, /skindegistir ===
local function karakterPanelKomutu(player)
    if not isElement(player) then return end
    local accName = getAccName(player)
    if not accName then
        outputChatBox("#ff0000Önce hesabına giriş yapmalısın!", player, 255, 255, 255, true)
        return
    end
    if panelAcik[player] then
        outputChatBox("#ffff00Kıyafet ve karakter paneli zaten açık!", player, 255, 255, 255, true)
        return
    end
    if not clientHazir[player] then
        outputChatBox("#ffaa00Dosyalar yükleniyor, birkaç saniye sonra tekrar dene.", player, 255, 255, 255, true)
        return
    end

    if panelAc(player, false) then
        outputChatBox("#00ff00Kıyafet ve karakter düzenleme paneli açıldı.", player, 255, 255, 255, true)
    end
end
addCommandHandler("kiyafet", karakterPanelKomutu)
addCommandHandler("karakterayarla", karakterPanelKomutu)
addCommandHandler("skinayarla", karakterPanelKomutu)
addCommandHandler("skindegistir", karakterPanelKomutu)

-- === Ölüm ve çıkış temizliği ===
addEventHandler("onPlayerWasted", root, function()
    spawned[source] = nil
    if panelAcik[source] then
        panelAcik[source] = nil
        zorunluAcik[source] = nil
        oncekiKonum[source] = nil
        setElementFrozen(source, false)
        setPedHeadless(source, false)
        if clientHazir[source] then
            triggerClientEvent(source, "karakterPanelKapat", resourceRoot)
        end
        local accName = online[source] or getAccName(source)
        if accName and not gecerliKayitMi(karakterler[accName]) then
            bekleyenZorunluPanel[source] = true
        end
    end
end)

addEventHandler("onPlayerLogout", root, function()
    online[source] = nil
    bekleyenZorunluPanel[source] = nil
    if panelAcik[source] then
        panelAcik[source] = nil
        zorunluAcik[source] = nil
        eskiKonumaDondur(source)
        if clientHazir[source] then
            triggerClientEvent(source, "karakterPanelKapat", resourceRoot)
        end
    end
end)

addEventHandler("onPlayerQuit", root, function()
    online[source] = nil
    oncekiKonum[source] = nil
    panelAcik[source] = nil
    zorunluAcik[source] = nil
    spawned[source] = nil
    clientHazir[source] = nil
    bekleyenZorunluPanel[source] = nil
end)