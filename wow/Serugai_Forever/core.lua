SerugaiForever = SerugaiForever or {}

function SerugaiForever.PlayUISound()
    if PlaySoundKitID then
        PlaySoundKitID(1115, "SFX", false)
    elseif PlaySound then
        PlaySound(1115, "SFX", false)
    end
end

function SerugaiForever.PlayCharacterOpenSound()
    if PlaySoundKitID then
        PlaySoundKitID(839, "SFX", false)
    elseif PlaySound then
        PlaySound(839, "SFX", false)
    end
end

function SerugaiForever.PlayCloseSound()
    -- IG_MAINMENU_CLOSE is the standard close/chime-style window SoundKit.
    if PlaySoundKitID then
        PlaySoundKitID(840, "SFX", false)
    elseif PlaySound then
        PlaySound(840, "SFX", false)
    end
end

local mainWindow = CreateFrame("Frame", "SerugaiForeverWindow", UIParent, "BasicFrameTemplateWithInset")
mainWindow:SetSize(500, 375)
mainWindow:SetFrameStrata("FULLSCREEN_DIALOG")
mainWindow:SetFrameLevel(100)
mainWindow:SetPoint("CENTER")
mainWindow:SetMovable(true)
mainWindow:EnableMouse(true)
mainWindow:RegisterForDrag("LeftButton")
mainWindow:SetScript("OnDragStart", mainWindow.StartMoving)
mainWindow:SetScript("OnDragStop", mainWindow.StopMovingOrSizing)
mainWindow:Hide()
mainWindow.TitleText:SetText("Serugai Forever")

SerugaiForever.mainWindow = mainWindow

function SerugaiForever.CopyPosition(source, target)
    local point, _, relativePoint, x, y = source:GetPoint()
    target:ClearAllPoints()
    target:SetPoint(point, UIParent, relativePoint, x, y)
end

local soundboardButton = CreateFrame("Button", nil, mainWindow)
soundboardButton:SetSize(64, 64)
soundboardButton:SetPoint("TOPLEFT", 30, -46) -- widget icon; text anchors to this button
soundboardButton:SetNormalTexture("Interface\\Icons\\INV_Misc_MonsterHead_02")
soundboardButton:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

soundboardButton.title = soundboardButton:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
soundboardButton.title:SetPoint("LEFT", soundboardButton, "RIGHT", 16, 12)
soundboardButton.title:SetText("Soundboard")

soundboardButton.description = soundboardButton:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
soundboardButton.description:SetPoint("TOPLEFT", soundboardButton.title, "BOTTOMLEFT", 0, -6)
soundboardButton.description:SetText("description text")

soundboardButton:SetScript("OnClick", function()
    if SerugaiForever.soundboard then
        SerugaiForever.PlayUISound()
        SerugaiForever.CopyPosition(mainWindow, SerugaiForever.soundboard)
        mainWindow:Hide()
        SerugaiForever.soundboard:Show()
    end
end)

local minesweeperButton = CreateFrame("Button", nil, mainWindow)
minesweeperButton:SetSize(64, 64)
minesweeperButton:SetPoint("TOPLEFT", 30, -126)
minesweeperButton:SetNormalTexture("Interface\\Icons\\INV_Misc_Bomb_04")
minesweeperButton:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

minesweeperButton.title = minesweeperButton:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
minesweeperButton.title:SetPoint("LEFT", minesweeperButton, "RIGHT", 16, 12)
minesweeperButton.title:SetText("Minesweeper")

minesweeperButton.description = minesweeperButton:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
minesweeperButton.description:SetPoint("TOPLEFT", minesweeperButton.title, "BOTTOMLEFT", 0, -6)
minesweeperButton.description:SetText("Defuse a 9x9 Azerothian minefield")

minesweeperButton:SetScript("OnClick", function()
    if SerugaiForever.minesweeper then
        SerugaiForever.PlayUISound()
        SerugaiForever.CopyPosition(mainWindow, SerugaiForever.minesweeper)
        mainWindow:Hide()
        SerugaiForever.minesweeper:Show()
    end
end)

function SerugaiForever.ConfigureCloseButton(frame, size, xOffset, yOffset)
    if not frame.CloseButton then
        return
    end

    frame.CloseButton:SetSize(size, size)

    local point, relativeTo, relativePoint, currentX, currentY = frame.CloseButton:GetPoint()
    if point then
        frame.CloseButton:ClearAllPoints()
        frame.CloseButton:SetPoint(point, relativeTo, relativePoint, (currentX or 0) + xOffset, (currentY or 0) + yOffset)
    end

    frame.CloseButton:SetScript("OnClick", function()
        SerugaiForever.PlayCloseSound()
        frame:Hide()
    end)
end

function SerugaiForever.HideAllWindows()
    mainWindow:Hide()
    if SerugaiForever.soundboard then
        SerugaiForever.soundboard:Hide()
    end
    if SerugaiForever.minesweeper then
        SerugaiForever.minesweeper:Hide()
    end
end

function SerugaiForever.ToggleWindows()
    if mainWindow:IsShown()
        or (SerugaiForever.soundboard and SerugaiForever.soundboard:IsShown())
        or (SerugaiForever.minesweeper and SerugaiForever.minesweeper:IsShown()) then
        SerugaiForever.PlayCloseSound()
        SerugaiForever.HideAllWindows()
    else
        SerugaiForever.PlayCharacterOpenSound()
        mainWindow:Show()
    end
end

function SerugaiForever.ConfigureTitlePosition(frame, yOffset)
    if not frame.TitleText then
        return
    end

    local point, relativeTo, relativePoint, xOffset, currentY = frame.TitleText:GetPoint()
    if point then
        frame.TitleText:ClearAllPoints()
        frame.TitleText:SetPoint(point, relativeTo, relativePoint, xOffset or 0, (currentY or 0) + yOffset)
    end
end

SerugaiForever.ConfigureCloseButton(mainWindow, 22, -2, -3)
SerugaiForever.ConfigureTitlePosition(mainWindow, -1)

SLASH_SERUGAIFOREVER1 = "/sf"
SlashCmdList["SERUGAIFOREVER"] = SerugaiForever.ToggleWindows

local addonName = "|cff46d0c6Serugai Forever|r"
local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self, event, loadedAddonName)
    if loadedAddonName == "Serugai_Forever" then
        print(addonName .. " loaded successfully! Use |cff46d0c6/sf|r to open the window.")
        loader:UnregisterEvent("ADDON_LOADED")
    end
end)
