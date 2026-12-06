SerugaiForever = SerugaiForever or {}

local SIZE = 9
local MINE_COUNT = 10
local TILE_SIZE = 24

local minesweeper = CreateFrame("Frame", "SerugaiForeverMinesweeper", UIParent, "BasicFrameTemplateWithInset")
minesweeper:SetSize(520, 338)
minesweeper:SetFrameStrata("FULLSCREEN_DIALOG")
minesweeper:SetFrameLevel(100)
minesweeper:SetPoint("CENTER")
minesweeper:SetMovable(true)
minesweeper:EnableMouse(true)
minesweeper:RegisterForDrag("LeftButton")
minesweeper:SetScript("OnDragStart", minesweeper.StartMoving)
minesweeper:SetScript("OnDragStop", minesweeper.StopMovingOrSizing)
minesweeper:Hide()
minesweeper.TitleText:SetText("Serugai Forever - Minesweeper")

SerugaiForever.minesweeper = minesweeper

local mainMenuButton = CreateFrame("Button", nil, minesweeper, "UIPanelButtonTemplate")
mainMenuButton:SetSize(98, 22)
mainMenuButton:SetPoint("TOPLEFT", 4, 0)
mainMenuButton:SetText("Main Menu")

local header = CreateFrame("Frame", nil, minesweeper, "BackdropTemplate")
header:SetPoint("TOPLEFT", 12, -40)
header:SetSize((SIZE * TILE_SIZE) + 6, 52)
header:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 8,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
header:SetBackdropColor(0.10, 0.10, 0.10, 1)
header:SetBackdropBorderColor(0.65, 0.65, 0.65, 1)

local mineCounter = header:CreateFontString(nil, "OVERLAY", "NumberFontNormalLarge")
mineCounter:SetPoint("LEFT", header, "LEFT", 8, 0)
mineCounter:SetText("010")
mineCounter:SetFont(STANDARD_TEXT_FONT, 28, "OUTLINE")
mineCounter:SetTextColor(0.70, 0.20, 0.20)

local timerText = header:CreateFontString(nil, "OVERLAY", "NumberFontNormalLarge")
timerText:SetPoint("RIGHT", header, "RIGHT", -8, 0)
timerText:SetText("000")
timerText:SetFont(STANDARD_TEXT_FONT, 28, "OUTLINE")
timerText:SetTextColor(0.70, 0.20, 0.20)

local faceButton = CreateFrame("Button", nil, header)
faceButton:SetSize(34, 34)
faceButton:SetPoint("CENTER")
faceButton:SetNormalTexture("Interface\\Icons\\Achievement_Character_Orc_Male")
faceButton:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

local board = CreateFrame("Frame", nil, minesweeper, "BackdropTemplate")
board:SetPoint("TOPLEFT", 12, -96)
board:SetSize((SIZE * TILE_SIZE) + 6, (SIZE * TILE_SIZE) + 6)
board:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 8,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
board:SetBackdropColor(0.18, 0.18, 0.18, 1)
board:SetBackdropBorderColor(0.55, 0.55, 0.55, 1)

local leaderboard = CreateFrame("Frame", nil, minesweeper, "BackdropTemplate")
leaderboard:SetPoint("TOPLEFT", 248, -40)
leaderboard:SetSize(260, 272)
leaderboard:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 8,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
leaderboard:SetBackdropColor(0.10, 0.10, 0.10, 1)
leaderboard:SetBackdropBorderColor(0.55, 0.55, 0.55, 1)

leaderboard.title = leaderboard:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
leaderboard.title:SetPoint("TOP", 0, -8)
leaderboard.title:SetText("Top 10 Scores")

local scoreLines = {}
for i = 1, 10 do
    local line = leaderboard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    line:SetPoint("TOPLEFT", 8, -29 - (i - 1) * 23)
    line:SetWidth(244)
    line:SetHeight(21)
    line:SetJustifyH("LEFT")
    line:SetWordWrap(true)
    line:SetMaxLines(2)
    line:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
    line:SetText("")
    scoreLines[i] = line
end

local tiles = {}
local mines = {}
local revealed = {}
local flagged = {}
local started = false
local gameOver = false
local won = false
local startTime = 0
local elapsed = 0

local function playMineSound(soundKitID)
    if type(PlaySoundKitID) == "function" then
        pcall(PlaySoundKitID, soundKitID, "SFX", false)
    elseif type(PlaySound) == "function" then
        pcall(PlaySound, soundKitID, "SFX", false)
    end
end

local numberColors = {
    [1] = { 0.38, 0.68, 0.88 },
    [2] = { 0.38, 0.68, 0.38 },
    [3] = { 0.88, 0.48, 0.48 },
    [4] = { 0.62, 0.52, 0.72 },
    [5] = { 0.72, 0.48, 0.48 },
    [6] = { 0.40, 0.68, 0.68 },
    [7] = { 0.42, 0.42, 0.42 },
    [8] = { 0.68, 0.68, 0.68 },
}

local function index(row, col)
    return (row - 1) * SIZE + col
end

local function rowCol(tileIndex)
    return math.floor((tileIndex - 1) / SIZE) + 1, ((tileIndex - 1) % SIZE) + 1
end

local function formatCounter(value)
    if value < 0 then
        return string.format("%03d", math.max(value, -99))
    end
    return string.format("%03d", math.min(value, 999))
end

local function getAccountName()
    if C_BattleNet and C_BattleNet.GetAccountInfoByGUID then
        local ok, accountInfo = pcall(C_BattleNet.GetAccountInfoByGUID, UnitGUID("player"))
        if ok and accountInfo then
            return accountInfo.accountName or accountInfo.battleTag or accountInfo.name
        end
    end

    if BNGetInfo then
        local ok, _, accountName, battleTag = pcall(BNGetInfo)
        if ok then
            return battleTag or accountName
        end
    end

    return "Unknown Account"
end

local function getCharacterColor()
    local _, classFile = UnitClass("player")
    if C_ClassColor and C_ClassColor.GetClassColor then
        local color = C_ClassColor.GetClassColor(classFile)
        if color then
            return color.colorStr or string.format("|cff%02x%02x%02x", color.r * 255, color.g * 255, color.b * 255)
        end
    end

    if classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile] then
        local color = RAID_CLASS_COLORS[classFile]
        return color.colorStr or string.format("|cff%02x%02x%02x", color.r * 255, color.g * 255, color.b * 255)
    end

    return "|cffc0c0c0"
end

local function getLocation()
    local location = GetZoneText and GetZoneText()
    if not location or location == "" then
        location = GetRealZoneText and GetRealZoneText() or "Unknown Location"
    end
    return location
end

local function getCharacterName()
    if UnitFullName then
        local name, realm = UnitFullName("player")
        if name then
            return realm and realm ~= "" and (name .. " " .. realm) or name
        end
    end

    local name, realm = UnitName("player")
    if name then
        return realm and realm ~= "" and (name .. " " .. realm) or name
    end
    return "Unknown"
end

local function formatScoreDate(dateText)
    if not dateText or dateText == "" then
        return "Unknown Date"
    end

    local year, month, day, hour, minute = dateText:match("^(%d%d%d%d)[-/](%d%d)[-/](%d%d)[ T](%d+):(%d+)")
    if year then
        hour = tonumber(hour)
        minute = tonumber(minute)
        local suffix = hour >= 12 and "p" or "a"
        hour = hour % 12
        if hour == 0 then hour = 12 end
        return string.format("%02d.%02d.%s %d:%02d%s", tonumber(month), tonumber(day), year:sub(3), hour, minute, suffix)
    end

    return dateText
end

local function ensureScoreDatabase()
    SerugaiForeverDB = SerugaiForeverDB or {}

    if type(SerugaiForeverDB.accountWideMinesweeper) ~= "table" then
        SerugaiForeverDB.accountWideMinesweeper =
            type(SerugaiForeverDB.minesweeper) == "table"
            and SerugaiForeverDB.minesweeper
            or {}
    end

    SerugaiForeverDB.minesweeper = SerugaiForeverDB.accountWideMinesweeper
    return SerugaiForeverDB.accountWideMinesweeper
end

ensureScoreDatabase()

local function refreshLeaderboard()
    local scores = ensureScoreDatabase()
    local sorted = {}
    for _, score in ipairs(scores) do
        table.insert(sorted, score)
    end

    table.sort(sorted, function(a, b)
        if a.time == b.time then
            return (a.date or "") > (b.date or "")
        end
        return a.time < b.time
    end)

    for i = 1, 10 do
        local line = scoreLines[i]
        local score = sorted[i]
        if score then
            local accountName = score.accountName or "Unknown Account"
            local locationText = score.location or "Unknown Location"
            local levelText = score.level or 0
            local displayDate = formatScoreDate(score.date)
            line:SetText(string.format("%d. |cffffd700%d%s|r  %s%s|r  |cff66aaff%s|r  |cff66cc66Lv %d|r\n    |cff999999%s|r • |cff999999%s|r",
                i,
                score.time,
                "s",
                score.characterColor or "|cffc0c0c0",
                score.characterName or "Unknown",
                accountName,
                levelText,
                locationText,
                displayDate))
        else
            line:SetText(string.format("%d. --", i))
        end
    end
end

local function saveHighScore()
    elapsed = math.min(math.floor(GetTime() - startTime), 999)
    local scores = ensureScoreDatabase()

    local characterName = getCharacterName()
    scoreEntry = {
        time = elapsed,
        characterName = characterName,
        characterColor = getCharacterColor(),
        accountName = getAccountName(),
        level = UnitLevel and UnitLevel("player") or 0,
        location = getLocation(),
        date = date("%Y-%m-%d %H:%M"),
    }
    table.insert(scores, scoreEntry)

    table.sort(scores, function(a, b)
        if a.time == b.time then
            return (a.date or "") > (b.date or "")
        end
        return a.time < b.time
    end)

    local rank = nil
    for i = 1, #scores do
        if scores[i] == scoreEntry then
            rank = i
            break
        end
    end

    while #scores > 10 do
        table.remove(scores)
    end

    refreshLeaderboard()
end

local function updateMineCounter()
    local count = 0
    for i = 1, SIZE * SIZE do
        if flagged[i] then
            count = count + 1
        end
    end
    mineCounter:SetText(formatCounter(MINE_COUNT - count))
end

local function hideHitMineBorder(tile)
    if not tile.hitTop then return end
    tile.hitTop:Hide()
    tile.hitBottom:Hide()
    tile.hitLeft:Hide()
    tile.hitRight:Hide()
end

local function showHitMineBorder(tile)
    if not tile.hitTop then return end
    tile.hitTop:Show()
    tile.hitBottom:Show()
    tile.hitLeft:Show()
    tile.hitRight:Show()
end

local function setTileRaised(tile)
    tile:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = nil })
    tile:SetBackdropColor(0.58, 0.58, 0.58, 1)

    tile.topBorder:SetHeight(2)
    tile.bottomBorder:SetHeight(2)
    tile.leftBorder:SetWidth(2)
    tile.rightBorder:SetWidth(2)

    tile.topBorder:SetTexture("Interface\\Buttons\\WHITE8X8")
    tile.topBorder:SetVertexColor(0.68, 0.68, 0.68, 1)
    tile.topBorder:Show()

    tile.leftBorder:SetTexture("Interface\\Buttons\\WHITE8X8")
    tile.leftBorder:SetVertexColor(0.68, 0.68, 0.68, 1)
    tile.leftBorder:Show()

    tile.rightBorder:SetTexture("Interface\\Buttons\\WHITE8X8")
    tile.rightBorder:SetVertexColor(0.16, 0.16, 0.16, 1)
    tile.rightBorder:Show()

    tile.bottomBorder:SetTexture("Interface\\Buttons\\WHITE8X8")
    tile.bottomBorder:SetVertexColor(0.16, 0.16, 0.16, 1)
    tile.bottomBorder:Show()

    hideHitMineBorder(tile)
end

local function setTilePressed(tile)
    tile:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = nil })
    tile:SetBackdropColor(0.42, 0.42, 0.42, 1)

    tile.topBorder:SetHeight(1)
    tile.bottomBorder:SetHeight(1)
    tile.leftBorder:SetWidth(1)
    tile.rightBorder:SetWidth(1)

    tile.topBorder:SetTexture("Interface\\Buttons\\WHITE8X8")
    tile.topBorder:SetVertexColor(0.18, 0.18, 0.18, 1)
    tile.topBorder:Show()

    tile.leftBorder:SetTexture("Interface\\Buttons\\WHITE8X8")
    tile.leftBorder:SetVertexColor(0.18, 0.18, 0.18, 1)
    tile.leftBorder:Show()

    tile.rightBorder:SetTexture("Interface\\Buttons\\WHITE8X8")
    tile.rightBorder:SetVertexColor(0.18, 0.18, 0.18, 1)
    tile.rightBorder:Show()

    tile.bottomBorder:SetTexture("Interface\\Buttons\\WHITE8X8")
    tile.bottomBorder:SetVertexColor(0.18, 0.18, 0.18, 1)
    tile.bottomBorder:Show()

    hideHitMineBorder(tile)
end

local function clearTileLabel(tile)
    tile.label:SetText("")
    tile.icon:SetTexture(nil)
    tile.icon:SetPoint("TOPLEFT", tile, "TOPLEFT", 2, -2)
    tile.icon:SetPoint("BOTTOMRIGHT", tile, "BOTTOMRIGHT", -2, 2)
    hideHitMineBorder(tile)
end

local function placeMines(firstIndex)
    mines = {}
    for i = 1, SIZE * SIZE do
        mines[i] = false
    end

    local protected = {}
    local firstRow, firstCol = rowCol(firstIndex)
    for row = firstRow - 1, firstRow + 1 do
        for col = firstCol - 1, firstCol + 1 do
            if row >= 1 and row <= SIZE and col >= 1 and col <= SIZE then
                protected[index(row, col)] = true
            end
        end
    end

    local placed = 0
    while placed < MINE_COUNT do
        local candidate = math.random(1, SIZE * SIZE)
        if not mines[candidate] and not protected[candidate] then
            mines[candidate] = true
            placed = placed + 1
        end
    end
end

local function adjacentMines(tileIndex)
    local row, col = rowCol(tileIndex)
    local count = 0
    for r = row - 1, row + 1 do
        for c = col - 1, col + 1 do
            if r >= 1 and r <= SIZE and c >= 1 and c <= SIZE then
                if mines[index(r, c)] then
                    count = count + 1
                end
            end
        end
    end
    return count
end

local function revealTile(tileIndex)
    if gameOver or revealed[tileIndex] or flagged[tileIndex] then
        return
    end

    if not started then
        placeMines(tileIndex)
        started = true
        startTime = GetTime()
        minesweeper:SetScript("OnUpdate", function(self)
            if started and not gameOver then
                elapsed = math.min(math.floor(GetTime() - startTime), 999)
                timerText:SetText(formatCounter(elapsed))
            end
        end)
    end

    revealed[tileIndex] = true
    setTilePressed(tiles[tileIndex])

    if mines[tileIndex] then
        tiles[tileIndex].icon:SetPoint("TOPLEFT", tiles[tileIndex], "TOPLEFT", 1, -1)
        tiles[tileIndex].icon:SetPoint("BOTTOMRIGHT", tiles[tileIndex], "BOTTOMRIGHT", -1, 1)
        tiles[tileIndex].icon:SetTexture(2065634)
        tiles[tileIndex].label:SetText("")
        tiles[tileIndex].topBorder:Hide()
        tiles[tileIndex].bottomBorder:Hide()
        tiles[tileIndex].leftBorder:Hide()
        tiles[tileIndex].rightBorder:Hide()
        faceButton:SetNormalTexture("Interface\\Icons\\Spell_Shadow_DeadofNight")
        gameOver = true
        for i = 1, SIZE * SIZE do
            if mines[i] and not revealed[i] then
                revealed[i] = true
                setTilePressed(tiles[i])
                tiles[i].icon:SetPoint("TOPLEFT", tiles[i], "TOPLEFT", 1, -1)
                tiles[i].icon:SetPoint("BOTTOMRIGHT", tiles[i], "BOTTOMRIGHT", -1, 1)
                tiles[i].icon:SetTexture(133709)
                tiles[i].topBorder:Hide()
                tiles[i].bottomBorder:Hide()
                tiles[i].leftBorder:Hide()
                tiles[i].rightBorder:Hide()
            end
        end
        playMineSound(8959)
        return
    end

    local nearby = adjacentMines(tileIndex)
    if nearby > 0 then
        tiles[tileIndex].label:SetText(tostring(nearby))
        tiles[tileIndex].label:SetTextColor(unpack(numberColors[nearby]))
    else
        tiles[tileIndex].label:SetText("")
        local row, col = rowCol(tileIndex)
        for r = row - 1, row + 1 do
            for c = col - 1, col + 1 do
                if r >= 1 and r <= SIZE and c >= 1 and c <= SIZE then
                    local neighbor = index(r, c)
                    if not revealed[neighbor] and not flagged[neighbor] then
                        revealTile(neighbor)
                    end
                end
            end
        end
    end

    local revealedSafe = 0
    for i = 1, SIZE * SIZE do
        if revealed[i] and not mines[i] then
            revealedSafe = revealedSafe + 1
        end
    end

    if revealedSafe == SIZE * SIZE - MINE_COUNT and not gameOver then
        won = true
        gameOver = true
        elapsed = math.min(math.floor(GetTime() - startTime), 999)
        timerText:SetText(formatCounter(elapsed))
        faceButton:SetNormalTexture(3009385)
        for i = 1, SIZE * SIZE do
            if mines[i] and not flagged[i] then
                flagged[i] = true
            end
        end
        updateMineCounter()
        playMineSound(888)
        saveHighScore()
    end
end

local function toggleFlag(tileIndex)
    if gameOver or revealed[tileIndex] then
        return
    end

    flagged[tileIndex] = not flagged[tileIndex]
    if flagged[tileIndex] then
        tiles[tileIndex].topBorder:Hide()
        tiles[tileIndex].bottomBorder:Hide()
        tiles[tileIndex].leftBorder:Hide()
        tiles[tileIndex].rightBorder:Hide()
        tiles[tileIndex].icon:SetTexture(132484)
        tiles[tileIndex].icon:SetPoint("TOPLEFT", tiles[tileIndex], "TOPLEFT", 1, -1)
        tiles[tileIndex].icon:SetPoint("BOTTOMRIGHT", tiles[tileIndex], "BOTTOMRIGHT", -2, 1)
    else
        tiles[tileIndex].icon:SetPoint("TOPLEFT", tiles[tileIndex], "TOPLEFT", 2, -2)
        tiles[tileIndex].icon:SetPoint("BOTTOMRIGHT", tiles[tileIndex], "BOTTOMRIGHT", -2, 2)
        tiles[tileIndex].icon:SetTexture(nil)
        setTileRaised(tiles[tileIndex])
    end
    updateMineCounter()
end

local function resetGame()
    started = false
    gameOver = false
    won = false
    elapsed = 0
    timerText:SetText("000")

    for i = 1, SIZE * SIZE do
        mines[i] = false
        revealed[i] = false
        flagged[i] = false
        clearTileLabel(tiles[i])
        setTileRaised(tiles[i])
    end
    updateMineCounter()

    faceButton:ClearAllPoints()
    faceButton:SetPoint("CENTER", header, "CENTER", 0, 0)
    faceButton:SetNormalTexture("Interface\\Icons\\Achievement_Character_Orc_Male")
end

for row = 1, SIZE do
    for col = 1, SIZE do
        local tileIndex = index(row, col)
        local tile = CreateFrame("Button", nil, board, "BackdropTemplate")
        tile:SetSize(TILE_SIZE, TILE_SIZE)
        tile:SetPoint("TOPLEFT", board, "TOPLEFT", 3 + (col - 1) * TILE_SIZE, -3 - (row - 1) * TILE_SIZE)
        tile:RegisterForClicks("LeftButtonUp", "RightButtonUp")

        tile.label = tile:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        tile.label:SetPoint("CENTER", 0, 0)
        tile.label:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE")

        tile.topBorder = tile:CreateTexture(nil, "BORDER")
        tile.topBorder:SetPoint("TOPLEFT", 0, 0)
        tile.topBorder:SetPoint("TOPRIGHT", 0, 0)
        tile.topBorder:SetHeight(1)

        tile.bottomBorder = tile:CreateTexture(nil, "BORDER")
        tile.bottomBorder:SetPoint("BOTTOMLEFT", 0, 0)
        tile.bottomBorder:SetPoint("BOTTOMRIGHT", 0, 0)
        tile.bottomBorder:SetHeight(1)

        tile.leftBorder = tile:CreateTexture(nil, "BORDER")
        tile.leftBorder:SetPoint("TOPLEFT", 0, 0)
        tile.leftBorder:SetPoint("BOTTOMLEFT", 0, 0)
        tile.leftBorder:SetWidth(1)

        tile.rightBorder = tile:CreateTexture(nil, "BORDER")
        tile.rightBorder:SetPoint("TOPRIGHT", 0, 0)
        tile.rightBorder:SetPoint("BOTTOMRIGHT", 0, 0)
        tile.rightBorder:SetWidth(1)

        tile.icon = tile:CreateTexture(nil, "OVERLAY")
        tile.icon:SetPoint("TOPLEFT", tile, "TOPLEFT", 1, -1)
        tile.icon:SetPoint("BOTTOMRIGHT", tile, "BOTTOMRIGHT", -1, 1)

        tile.hitTop = tile:CreateTexture(nil, "OVERLAY")
        tile.hitTop:SetPoint("TOPLEFT", 0, 0)
        tile.hitTop:SetPoint("TOPRIGHT", 0, 0)
        tile.hitTop:SetHeight(1)

        tile.hitBottom = tile:CreateTexture(nil, "OVERLAY")
        tile.hitBottom:SetPoint("BOTTOMLEFT", 0, 0)
        tile.hitBottom:SetPoint("BOTTOMRIGHT", 0, 0)
        tile.hitBottom:SetHeight(1)

        tile.hitLeft = tile:CreateTexture(nil, "OVERLAY")
        tile.hitLeft:SetPoint("TOPLEFT", 0, 0)
        tile.hitLeft:SetPoint("BOTTOMLEFT", 0, 0)
        tile.hitLeft:SetWidth(1)

        tile.hitRight = tile:CreateTexture(nil, "OVERLAY")
        tile.hitRight:SetPoint("TOPRIGHT", 0, 0)
        tile.hitRight:SetPoint("BOTTOMRIGHT", 0, 0)
        tile.hitRight:SetWidth(1)

        for _, border in ipairs({ tile.hitTop, tile.hitBottom, tile.hitLeft, tile.hitRight }) do
            border:SetTexture("Interface\\Buttons\\WHITE8X8")
            border:SetVertexColor(0.70, 0.20, 0.20, 1)
            border:Hide()
        end

        setTileRaised(tile)

        tile:SetScript("OnClick", function(self, button)
            if button == "RightButton" then
                toggleFlag(tileIndex)
            else
                revealTile(tileIndex)
            end
        end)

        tiles[tileIndex] = tile
    end
end

faceButton:SetScript("OnClick", resetGame)

faceButton:SetScript("OnMouseDown", function()
    faceButton:ClearAllPoints()
    faceButton:SetPoint("CENTER", header, "CENTER", 2, -2)
    playMineSound(1115)
end)

faceButton:SetScript("OnMouseUp", function()
    faceButton:ClearAllPoints()
    faceButton:SetPoint("CENTER", header, "CENTER", 0, 0)
end)

faceButton:SetScript("OnLeave", function()
    faceButton:ClearAllPoints()
    faceButton:SetPoint("CENTER", header, "CENTER", 0, 0)
end)

mainMenuButton:SetScript("OnClick", function()
    if SerugaiForever.mainWindow then
        SerugaiForever.PlayCharacterOpenSound()
        SerugaiForever.CopyPosition(minesweeper, SerugaiForever.mainWindow)
        minesweeper:Hide()
        SerugaiForever.mainWindow:Show()
    end
end)

SerugaiForever.ConfigureCloseButton(minesweeper, 22, -2, -3)
SerugaiForever.ConfigureTitlePosition(minesweeper, -1)

resetGame()
refreshLeaderboard()

local savedVariablesLoader = CreateFrame("Frame")
savedVariablesLoader:RegisterEvent("ADDON_LOADED")
savedVariablesLoader:RegisterEvent("PLAYER_LOGIN")
savedVariablesLoader:SetScript("OnEvent", function(self, event, loadedAddonName)
    if event == "ADDON_LOADED" and loadedAddonName ~= "Serugai_Forever" then
        return
    end

    ensureScoreDatabase()
    refreshLeaderboard()

    if event == "PLAYER_LOGIN" then
        self:UnregisterEvent("ADDON_LOADED")
        self:UnregisterEvent("PLAYER_LOGIN")
    end
end)
