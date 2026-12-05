SerugaiForever = SerugaiForever or {}

local soundboard = CreateFrame("Frame", "SerugaiForeverSoundboard", UIParent, "BasicFrameTemplateWithInset")
soundboard:SetSize(500, 375)
soundboard:SetPoint("CENTER")
soundboard:SetMovable(true)
soundboard:EnableMouse(true)
soundboard:RegisterForDrag("LeftButton")
soundboard:SetScript("OnDragStart", soundboard.StartMoving)
soundboard:SetScript("OnDragStop", soundboard.StopMovingOrSizing)
soundboard:Hide()
soundboard.TitleText:SetText("Serugai Forever - Soundboard")

SerugaiForever.soundboard = soundboard

if soundboard.CloseButton then
    soundboard.CloseButton:SetSize(22, 22)
    local point, relativeTo, relativePoint, xOffset, yOffset = soundboard.CloseButton:GetPoint()
    soundboard.CloseButton:ClearAllPoints()
    soundboard.CloseButton:SetPoint(point, relativeTo, relativePoint, (xOffset or 0) - 2, (yOffset or 0) - 2)
    soundboard.CloseButton:SetScript("OnClick", function()
        SerugaiForever.PlayCloseSound()
        soundboard:Hide()
    end)
end

local backButton = CreateFrame("Button", nil, soundboard, "UIPanelButtonTemplate")
backButton:SetSize(80, 24)
backButton:SetPoint("BOTTOMLEFT", 16, 16)
backButton:SetText("Back")

local function soundsEnabled()
    if C_CVar and C_CVar.GetCVar then
        return C_CVar.GetCVar("Sound_EnableSFX") ~= "0"
    end
    return true
end

local function playKit(soundKitID)
    if not soundsEnabled() then
        print("|cffff9900Serugai Forever|r: Enable the game's sound effects to hear sounds.")
        return
    end

    if PlaySoundKitID then
        PlaySoundKitID(soundKitID, "SFX", false)
    elseif PlaySound then
        PlaySound(soundKitID, "SFX", false)
    end
end

local function createSoundButton(icon, label, x, y, onClick)
    local button = CreateFrame("Button", nil, soundboard)
    button:SetSize(96, 96)
    button:SetPoint("CENTER", x, y)
    button:SetNormalTexture(icon)
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

    local text = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    text:SetPoint("TOP", button, "BOTTOM", 0, -8)
    text:SetText(label)

    button:SetScript("OnClick", onClick)
    return button
end

createSoundButton("Interface\\Icons\\INV_Misc_MonsterHead_02", "Murloc", -145, 55, function()
    if not soundsEnabled() then
        print("|cffff9900Serugai Forever|r: Enable the game's sound effects to hear sounds.")
        return
    end

    local murlocKitIDs = {}
    if SOUNDKIT then
        for name, soundKitID in pairs(SOUNDKIT) do
            if type(name) == "string" then
                local upperName = name:upper()
                if upperName:find("MURLOC", 1, true)
                    and not upperName:find("LION", 1, true)
                    and not upperName:find("MUSIC", 1, true) then
                    table.insert(murlocKitIDs, soundKitID)
                end
            end
        end
    end

    if #murlocKitIDs > 0 then
        playKit(murlocKitIDs[math.random(#murlocKitIDs)])
    elseif PlaySoundKitID then
        print("|cffff9900Serugai Forever|r: No Murloc SoundKits were found in this WoW build.")
    end
end)

createSoundButton("Interface\\Icons\\INV_Misc_Coin_01", "UI Click", 0, 55, function()
    playKit(1115)
end)

createSoundButton("Interface\\Icons\\Spell_Holy_DivineSpirit", "Level Up", 145, 55, function()
    playKit(888)
end)

createSoundButton("Interface\\Icons\\INV_Misc_Bomb_04", "Explosion", -145, -95, function()
    if not soundsEnabled() then
        print("|cffff9900Serugai Forever|r: Enable the game's sound effects to hear sounds.")
        return
    end

    local explosionKitIDs = {}
    if SOUNDKIT then
        for name, soundKitID in pairs(SOUNDKIT) do
            if type(name) == "string" then
                local upperName = name:upper()
                if upperName:find("EXPLOS", 1, true)
                    or upperName:find("FIREBLAST", 1, true)
                    or upperName:find("BOMB", 1, true)
                    or upperName:find("FIREBALL_MISSILE_IMPACT", 1, true) then
                    table.insert(explosionKitIDs, soundKitID)
                end
            end
        end
    end

    if #explosionKitIDs > 0 then
        playKit(explosionKitIDs[math.random(#explosionKitIDs)])
    else
        -- Reliable built-in fallback, used because this build exposes no explosion kit name.
        playKit(8959)
    end
end)

createSoundButton("Interface\\Icons\\Spell_Shadow_Charm", "Raid Warning", 0, -95, function()
    playKit(8959)
end)

createSoundButton("Interface\\Icons\\INV_Misc_Bell_01", "Ready Check", 145, -95, function()
    playKit(8960)
end)

backButton:SetScript("OnClick", function()
    if SerugaiForever.mainWindow then
        SerugaiForever.PlayCharacterOpenSound()
        SerugaiForever.CopyPosition(soundboard, SerugaiForever.mainWindow)
        soundboard:Hide()
        SerugaiForever.mainWindow:Show()
    end
end)
