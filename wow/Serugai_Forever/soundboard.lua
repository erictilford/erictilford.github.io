SerugaiForever = SerugaiForever or {}

local soundboard = CreateFrame("Frame", "SerugaiForeverSoundboard", UIParent, "BasicFrameTemplateWithInset")
soundboard:SetSize(500, 375)
soundboard:SetFrameStrata("FULLSCREEN_DIALOG")
soundboard:SetFrameLevel(100)
soundboard:SetPoint("CENTER")
soundboard:SetMovable(true)
soundboard:EnableMouse(true)
soundboard:RegisterForDrag("LeftButton")
soundboard:SetScript("OnDragStart", soundboard.StartMoving)
soundboard:SetScript("OnDragStop", soundboard.StopMovingOrSizing)
soundboard:Hide()
soundboard.TitleText:SetText("Serugai Forever - Soundboard")

SerugaiForever.soundboard = soundboard

local mainMenuButton = CreateFrame("Button", nil, soundboard, "UIPanelButtonTemplate")
mainMenuButton:SetSize(98, 22)
mainMenuButton:SetPoint("TOPLEFT", 0, 0)
mainMenuButton:SetText("Main Menu")
if mainMenuButton.GetFontString then
    local label = mainMenuButton:GetFontString()
    if label then
        label:ClearAllPoints()
        label:SetPoint("CENTER", mainMenuButton, "CENTER", 0, -1)
    end
end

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
    button:SetSize(72, 72)
    button:SetPoint("CENTER", x, y)
    button:SetNormalTexture(icon)
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

    local text = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    text:SetPoint("TOP", button, "BOTTOM", 0, -8)
    text:SetText(label)

    button:SetScript("OnClick", onClick)
    return button
end

local function findKitIDs(matchPatterns, excludePatterns)
    local kitIDs = {}
    if not SOUNDKIT then
        return kitIDs
    end

    for name, soundKitID in pairs(SOUNDKIT) do
        if type(name) == "string" then
            local upperName = name:upper()
            local matches = false
            for _, pattern in ipairs(matchPatterns) do
                if upperName:find(pattern, 1, true) then
                    matches = true
                    break
                end
            end

            local excluded = false
            if matches and excludePatterns then
                for _, pattern in ipairs(excludePatterns) do
                    if upperName:find(pattern, 1, true) then
                        excluded = true
                        break
                    end
                end
            end

            if matches and not excluded then
                table.insert(kitIDs, soundKitID)
            end
        end
    end

    return kitIDs
end

local function playRandomKit(matchPatterns, excludePatterns, fallbackKitID, label)
    if not soundsEnabled() then
        print("|cffff9900Serugai Forever|r: Enable the game's sound effects to hear sounds.")
        return
    end

    local kitIDs = findKitIDs(matchPatterns, excludePatterns)
    if #kitIDs > 0 then
        playKit(kitIDs[math.random(#kitIDs)])
    elseif fallbackKitID then
        playKit(fallbackKitID)
    else
        print("|cffff9900Serugai Forever|r: No " .. label .. " SoundKits were found in this WoW build.")
    end
end

createSoundButton("Interface\\Icons\\INV_Misc_MonsterHead_02", "Murloc", -180, 105, function()
    playRandomKit({ "MURLOC" }, { "LION", "MUSIC" }, nil, "Murloc")
end)

createSoundButton("Interface\\Icons\\INV_Misc_Coin_01", "UI Click", -60, 105, function()
    playKit(1115)
end)

createSoundButton("Interface\\Icons\\Spell_Holy_DivineSpirit", "Level Up", 60, 105, function()
    playKit(888)
end)

createSoundButton("Interface\\Icons\\INV_Misc_Bomb_04", "Explosion", 180, 105, function()
    playRandomKit({ "EXPLOS", "FIREBLAST", "BOMB", "FIREBALL_MISSILE_IMPACT" }, nil, 8959, "Explosion")
end)

createSoundButton("Interface\\Icons\\INV_Misc_PocketWatch_01", "Ready Check", -60, -5, function()
    playKit(8960)
end)

createSoundButton("Interface\\Icons\\INV_Misc_Bell_01", "Bell", 60, -5, function()
    playRandomKit({ "BELL" }, nil, 8960, "Bell")
end)

createSoundButton("Interface\\Icons\\INV_Misc_Horn_03", "Horn", 180, -5, function()
    playRandomKit({ "HORN" }, nil, nil, "Horn")
end)

createSoundButton("Interface\\Icons\\Spell_Shadow_DeathScream", "Laugh", -180, -115, function()
    playRandomKit({ "LAUGH", "GIGGLE", "CHUCKLE" }, nil, nil, "Laugh")
end)

createSoundButton("Interface\\Icons\\Spell_Nature_Cyclone", "Thunder", -60, -115, function()
    playRandomKit({ "THUNDER", "LIGHTNING" }, nil, nil, "Thunder")
end)

createSoundButton("Interface\\Icons\\INV_Misc_Drum_04", "Drum", 60, -115, function()
    playRandomKit({ "DRUM", "TIMPANI", "BONGO" }, nil, nil, "Drum")
end)

createSoundButton("Interface\\Icons\\INV_Misc_Map02", "Quest", 180, -115, function()
    playRandomKit({ "QUEST", "OBJECTIVE" }, nil, 888, "Quest")
end)

createSoundButton("Interface\\Icons\\Spell_Shadow_MindBomb", "Raid Warning", -180, -5, function()
    playKit(8959)
end)

mainMenuButton:SetScript("OnClick", function()
    if SerugaiForever.mainWindow then
        SerugaiForever.PlayCharacterOpenSound()
        SerugaiForever.CopyPosition(soundboard, SerugaiForever.mainWindow)
        soundboard:Hide()
        SerugaiForever.mainWindow:Show()
    end
end)

SerugaiForever.ConfigureCloseButton(soundboard, 22, -2, -3)
SerugaiForever.ConfigureTitlePosition(soundboard, -1)
