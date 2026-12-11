-- TODO
-- More Themes!
-- Night Elf wisp death icon?
-- Flag icon adjustment?
-- Random theme
-- /ms help command 

MinesweeperForever = MinesweeperForever or {}

local SYSTEM_HIGHLIGHT_COLOR = "#ff5050"

local function highlightText(text)
    local hex = (SYSTEM_HIGHLIGHT_COLOR or "#FFFFFF"):gsub("#", "")
    return string.format("|cff%s%s|r", hex, tostring(text))
end

local COLS = 9
local ROWS = 9
local MINE_COUNT = 10
local TILE_SIZE = 24
local MAX_COLS = 30
local MAX_ROWS = 16

local SIZE_PRESETS = {
    Beginner = { cols = 9, rows = 9, mines = 10 },
    Intermediate = { cols = 16, rows = 16, mines = 40 },
    Expert = { cols = 30, rows = 16, mines = 99 },
}

-- Theme cycle order (right-click the face to cycle)
local currentTheme = "Horde"

local THEME_ORDER = {
    "Horde",
    "Alliance",
    "Undead",
    "Gnome",
    "Tauren",
    "Night Elf",
    "Troll",
    "Human",
    "Cat",
    "Fish",
    "Squirrel",
}

local THEMES = {
    Horde = {
        face = "Interface\\Icons\\Achievement_Character_Orc_Male",
        flag = 132485, -- horde banner
        color = "#af2222",
    },

    Alliance = {
        face = 236444,
        flag = 132486, -- alliance banner
        color = "#466ab9",
    },

    -- Undead - Warlock Purple
    Undead = {
        face = 236457,
        flag = 132485, -- horde banner
        color = "#AD5ED6",
    },

    -- Gnome
    Gnome = {
        face = 4226119,
        flag = 132486, -- alliance banner
        -- color = "#5296EB", -- Mage Blue
        color = "#ED8AB8", -- Paladin Pink
    },

    -- Tauren - Warrior Brown
    Tauren = {
        face = 236454,
        flag = 132485, -- horde banner
        color = "#996E54",
    },

    -- Night Elf - Hunter Green
    ["Night Elf"] = {
        face = 236449,
        flag = 132486, -- alliance banner
        color = "#64af6a",
    },

    -- Troll - Rogue Yellow
    Troll = {
        face = 236456,
        flag = 132485, -- horde banner
        color = "#e9d572",
    },

    -- Human
    Human = {
        face = 236447,
        flag = 132486, -- alliance banner
        color = "#dfdfdf", -- Priest Very Light Gray
    },

    -- Cat - Druid Orange
    Cat = {
        face = 656578,
        flag = 132484, -- neutral red banner
        color = "#ED964A",
    },

    -- Fish
    Fish = {
        face = 133888,
        flag = 132484, -- neutral red banner
        color = "#63A1ED", -- Mage Blue
    },

    -- Squirrel - Red Orange
    Squirrel = {
        face = 656559,
        flag = 132484, -- neutral red banner
        color = "#F07557",
    },
}

local currentPresetName = "Beginner"
local configureBoardSizeDynamic
local updateSizeButtonDirection
local updateMinimapButtonPosition
local setMinimapButtonShown

local minesweeper = CreateFrame("Frame", "MinesweeperForeverFrame", UIParent, "BasicFrameTemplateWithInset")
if minesweeper.Bg then
    minesweeper.Bg:SetColorTexture(0.08, 0.08, 0.08, 1)
end
minesweeper:SetSize(248, 328)
minesweeper:SetFrameStrata("FULLSCREEN_DIALOG")
minesweeper:SetFrameLevel(100)
minesweeper:SetPoint("CENTER")
minesweeper:SetMovable(true)
minesweeper:EnableMouse(true)
minesweeper:RegisterForDrag("LeftButton")
minesweeper:SetScript("OnDragStart", minesweeper.StartMoving)
minesweeper:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, relativeTo, relativePoint, xOfs, yOfs = self:GetPoint()
    if point and xOfs and yOfs then
        self:ClearAllPoints()
        self:SetPoint(point, relativeTo, relativePoint, math.floor(xOfs + 0.5), math.floor(yOfs + 0.5))
    end
end)
minesweeper:Hide()
local function snapFrameToPixels(frame)
    local left = frame:GetLeft()
    local top = frame:GetTop()
    if left and top then
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", math.floor(left + 0.5), math.floor(top + 0.5))
    end
end

minesweeper:SetScript("OnShow", function(self)
    snapFrameToPixels(self)
    if not started and not gameOver and type(configureBoardSizeDynamic) == "function" then
        configureBoardSizeDynamic(currentPresetName)
        updateSizeButtonDirection()
    end
end)
minesweeper:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    snapFrameToPixels(self)
end)
minesweeper.TitleText:SetText("Minesweeper")
minesweeper.TitleText:SetPoint("TOP", minesweeper, "TOP", 0, -6)

MinesweeperForever.minesweeper = minesweeper

local header = CreateFrame("Frame", nil, minesweeper, "BackdropTemplate")
header:SetPoint("TOPLEFT", 12, -35)
header:SetSize((COLS * TILE_SIZE) + 6, 52)
header:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 8,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
header:SetBackdropColor(0.10, 0.10, 0.10, 0.90)
header:SetBackdropBorderColor(0.65, 0.65, 0.65, 1)

local mineCounter = header:CreateFontString(nil, "OVERLAY", "NumberFontNormalLarge")
mineCounter:SetPoint("LEFT", header, "LEFT", 8, 0)
mineCounter:SetText("010")
mineCounter:SetFont(STANDARD_TEXT_FONT, 28, "OUTLINE")
mineCounter:SetTextColor(0.72, 0.18, 0.18)

local timerText = header:CreateFontString(nil, "OVERLAY", "NumberFontNormalLarge")
timerText:SetPoint("RIGHT", header, "RIGHT", -8, 0)
timerText:SetText("000")
timerText:SetFont(STANDARD_TEXT_FONT, 28, "OUTLINE")
timerText:SetTextColor(0.72, 0.18, 0.18)

local faceButton = CreateFrame("Button", nil, header)
faceButton:SetSize(34, 34)
faceButton:SetPoint("CENTER")
faceButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")
faceButton:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

local board = CreateFrame("Frame", nil, minesweeper, "BackdropTemplate")
board:SetPoint("TOPLEFT", 12, -91)
board:SetSize((COLS * TILE_SIZE) + 6, (ROWS * TILE_SIZE) + 6)
board:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 8,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
board:SetBackdropColor(0.18, 0.18, 0.18, 0.90)
board:SetBackdropBorderColor(0.55, 0.55, 0.55, 1)

local leaderboard = CreateFrame("Frame", nil, minesweeper, "BackdropTemplate")
leaderboard:ClearAllPoints()
leaderboard:SetPoint("TOPLEFT", minesweeper, "TOPRIGHT", 5, -35)
leaderboard:SetSize(250, 274)
leaderboard:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 8,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
leaderboard:SetBackdropColor(0.10, 0.10, 0.10, 0.95)
leaderboard:SetBackdropBorderColor(0.55, 0.55, 0.55, 1)
leaderboard:Hide()

leaderboard.title = leaderboard:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
leaderboard.title:SetPoint("TOP", 0, -8)
leaderboard.title:SetText("High Scores (9Ã—9)")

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
    line:SetText(string.format("%d. --", i))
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
local leftMousePressed = false
local rightMousePressed = false
local pressedTileIndex = nil
local hoveredTileIndex = nil
local tileSlots = {}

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
    [3] = { 0.88, 0.38, 0.38 },
    [4] = { 0.62, 0.52, 0.72 },
    [5] = { 0.76, 0.32, 0.32 },
    [6] = { 0.40, 0.68, 0.68 },
    [7] = { 0.42, 0.42, 0.42 },
    [8] = { 0.68, 0.68, 0.68 },
}

local function index(row, col)
    return (row - 1) * COLS + col
end

local function rowCol(tileIndex)
    return math.floor((tileIndex - 1) / COLS) + 1, ((tileIndex - 1) % COLS) + 1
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
    MinesweeperForeverDB = MinesweeperForeverDB or {}

    if type(MinesweeperForeverDB.highScores) ~= "table" then
        MinesweeperForeverDB.highScores = {}
    end

    if type(MinesweeperForeverDB.stats) ~= "table" then
        MinesweeperForeverDB.stats = {}
    end

    if type(MinesweeperForeverDB.stats.wins) ~= "table" then
        MinesweeperForeverDB.stats.wins = {}
    end

    for presetName in pairs(SIZE_PRESETS) do
        if type(MinesweeperForeverDB.stats.wins[presetName]) ~= "number" then
            MinesweeperForeverDB.stats.wins[presetName] = 0
        end
    end

    if type(MinesweeperForeverDB.stats.deaths) ~= "number" then
        MinesweeperForeverDB.stats.deaths = 0
    end

    return MinesweeperForeverDB.highScores
end
ensureScoreDatabase()

local function recordWin(presetName)
    ensureScoreDatabase()
    local mode = SIZE_PRESETS[presetName] and presetName or "Beginner"
    MinesweeperForeverDB.stats.wins[mode] = (MinesweeperForeverDB.stats.wins[mode] or 0) + 1
end

local function recordDeath()
    ensureScoreDatabase()
    MinesweeperForeverDB.stats.deaths = (MinesweeperForeverDB.stats.deaths or 0) + 1
end

local function getTotalWins()
    ensureScoreDatabase()
    local total = 0
    for presetName in pairs(SIZE_PRESETS) do
        total = total + (MinesweeperForeverDB.stats.wins[presetName] or 0)
    end
    return total
end

local function refreshLeaderboard()
    local scores = ensureScoreDatabase()
    local sorted = {}
    local preset = SIZE_PRESETS[currentPresetName] or SIZE_PRESETS.Beginner

    leaderboard.title:SetText(string.format("High Scores (%dx%d)", preset.cols, preset.rows))

    for _, score in ipairs(scores) do
        local scoreDifficulty = score.difficulty or "Beginner"
        if scoreDifficulty == currentPresetName then
            table.insert(sorted, score)
        end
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
            local locationText = score.location or "Unknown Location"
            local displayDate = formatScoreDate(score.date)
            line:SetText(string.format("%d. |cffffd700%d%s|r  %s%s|r\n     |cff999999%s • %s|r",
                i,
                score.time,
                "s",
                score.characterColor or "|cffc0c0c0",
                score.characterName or "Unknown",
                locationText,
                displayDate))
        else
            line:SetText(string.format("%d. --", i))
        end
    end

    local maxWidth = math.max(leaderboard.title:GetStringWidth(), 80)
    for _, line in ipairs(scoreLines) do
        local text = line:GetText() or ""
        if text ~= "" then
            local plainText = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
            line:SetWidth(1000)
            for segment in (plainText .. "\n"):gmatch("([^\n]*)\n") do
                line:SetText(segment)
                maxWidth = math.max(maxWidth, line:GetStringWidth())
            end
            line:SetText(text)
        end
        line:SetWidth(maxWidth)
    end

    local occupiedRows = 10
    leaderboard:SetWidth(maxWidth + 16)
    leaderboard:SetHeight(29 + (occupiedRows * 23) + 8)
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
        difficulty = currentPresetName,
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

    local difficultyScores = {}
    for _, score in ipairs(scores) do
        if (score.difficulty or "Beginner") == currentPresetName then
            table.insert(difficultyScores, score)
        end
    end

    table.sort(difficultyScores, function(a, b)
        if a.time == b.time then
            return (a.date or "") > (b.date or "")
        end
        return a.time < b.time
    end)

    while #difficultyScores > 10 do
        local removed = table.remove(difficultyScores)
        for i = #scores, 1, -1 do
            if scores[i] == removed then
                table.remove(scores, i)
                break
            end
        end
    end

    refreshLeaderboard()
end

local function updateMineCounter()
    local count = 0
    for i = 1, COLS * ROWS do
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

    if PixelUtil then
        PixelUtil.SetHeight(tile.topBorder, 2)
        PixelUtil.SetHeight(tile.bottomBorder, 2)
        PixelUtil.SetWidth(tile.leftBorder, 2)
        PixelUtil.SetWidth(tile.rightBorder, 2)
    else
        tile.topBorder:SetHeight(2)
        tile.bottomBorder:SetHeight(2)
        tile.leftBorder:SetWidth(2)
        tile.rightBorder:SetWidth(2)
    end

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

    if PixelUtil then
        PixelUtil.SetHeight(tile.topBorder, 1)
        PixelUtil.SetHeight(tile.bottomBorder, 1)
        PixelUtil.SetWidth(tile.leftBorder, 1)
        PixelUtil.SetWidth(tile.rightBorder, 1)
    else
        tile.topBorder:SetHeight(1)
        tile.bottomBorder:SetHeight(1)
        tile.leftBorder:SetWidth(1)
        tile.rightBorder:SetWidth(1)
    end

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
    for i = 1, COLS * ROWS do
        mines[i] = false
    end

    local protected = {}
    local firstRow, firstCol = rowCol(firstIndex)
    for row = firstRow - 1, firstRow + 1 do
        for col = firstCol - 1, firstCol + 1 do
            if row >= 1 and row <= ROWS and col >= 1 and col <= COLS then
                protected[index(row, col)] = true
            end
        end
    end

    local placed = 0
    while placed < MINE_COUNT do
        local candidate = math.random(1, COLS * ROWS)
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
            if r >= 1 and r <= ROWS and c >= 1 and c <= COLS then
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
        for i = 1, COLS * ROWS do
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
        recordDeath()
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
                if r >= 1 and r <= ROWS and c >= 1 and c <= COLS then
                    local neighbor = index(r, c)
                    if not revealed[neighbor] and not flagged[neighbor] then
                        revealTile(neighbor)
                    end
                end
            end
        end
    end

    local revealedSafe = 0
    for i = 1, COLS * ROWS do
        if revealed[i] and not mines[i] then
            revealedSafe = revealedSafe + 1
        end
    end

    if revealedSafe == COLS * ROWS - MINE_COUNT and not gameOver then
        won = true
        gameOver = true
        elapsed = math.min(math.floor(GetTime() - startTime), 999)
        timerText:SetText(formatCounter(elapsed))
        faceButton:SetNormalTexture(3009385)
        for i = 1, COLS * ROWS do
            if mines[i] and not flagged[i] then
                flagged[i] = true
            end
        end
        updateMineCounter()
        playMineSound(888)
        recordWin(currentPresetName)
        saveHighScore()
    end
end

local function chordTile(tileIndex)
    if gameOver or not revealed[tileIndex] or flagged[tileIndex] then
        return
    end

    local row, col = rowCol(tileIndex)
    local flaggedCount = 0
    local neighbors = {}

    for r = row - 1, row + 1 do
        for c = col - 1, col + 1 do
            if r >= 1 and r <= ROWS and c >= 1 and c <= COLS then
                local neighbor = index(r, c)
                if neighbor ~= tileIndex then
                    table.insert(neighbors, neighbor)
                    if flagged[neighbor] then
                        flaggedCount = flaggedCount + 1
                    end
                end
            end
        end
    end

    if flaggedCount == adjacentMines(tileIndex) then
        for _, neighbor in ipairs(neighbors) do
            if not revealed[neighbor] and not flagged[neighbor] then
                revealTile(neighbor)
            end
        end
    end

    for _, neighbor in ipairs(neighbors) do
        if not revealed[neighbor] and not flagged[neighbor] then
            setTileRaised(tiles[neighbor])
        end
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
        tiles[tileIndex].icon:SetTexture(THEMES[currentTheme].flag)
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

    for i = 1, COLS * ROWS do
        mines[i] = false
        revealed[i] = false
        flagged[i] = false
        if tiles[i] then
            clearTileLabel(tiles[i])
            setTileRaised(tiles[i])
        end
    end
    updateMineCounter()
    if type(applyTheme) == "function" then
        applyTheme(true)
    end
end

for row = 1, MAX_ROWS do
    for col = 1, MAX_COLS do
        local tileIndex = (row - 1) * MAX_COLS + col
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
            if border.SetSnapToPixelGrid then
                border:SetSnapToPixelGrid(false)
                border:SetTexelSnappingBias(0)
            end
            border:SetTexture("Interface\\Buttons\\WHITE8X8")
            border:SetVertexColor(0.72, 0.18, 0.18, 1)
            border:Hide()
        end

        setTileRaised(tile)
        tile.tileIndex = tileIndex

        tile:SetScript("OnEnter", function(self)
            local activeIndex = self.tileIndex
            hoveredTileIndex = activeIndex
            if leftMousePressed and not gameOver and not revealed[activeIndex] and not flagged[activeIndex] then
                setTilePressed(self)
            end
        end)

        tile:SetScript("OnLeave", function(self)
            local activeIndex = self.tileIndex
            if hoveredTileIndex == activeIndex then
                hoveredTileIndex = nil
            end
            if not revealed[activeIndex] and not flagged[activeIndex] then
                setTileRaised(self)
            end
        end)

        tile:SetScript("OnMouseDown", function(self, button)
            local activeIndex = self.tileIndex
            pressedTileIndex = activeIndex
            hoveredTileIndex = activeIndex
            if button == "LeftButton" then
                leftMousePressed = true
            elseif button == "RightButton" then
                rightMousePressed = true

                -- Place/remove flag immediately on mouse down
                if not leftMousePressed and not gameOver and not revealed[activeIndex] then
                    toggleFlag(activeIndex)
                end
            end

            if revealed[activeIndex] and leftMousePressed and rightMousePressed then
                local tileRow, tileCol = rowCol(activeIndex)
                for r = tileRow - 1, tileRow + 1 do
                    for c = tileCol - 1, tileCol + 1 do
                        if r >= 1 and r <= ROWS and c >= 1 and c <= COLS then
                            local neighbor = index(r, c)
                            if not revealed[neighbor] and not flagged[neighbor] then
                                setTilePressed(tiles[neighbor])
                            end
                        end
                    end
                end
            elseif button == "LeftButton" and not gameOver and not revealed[activeIndex] and not flagged[activeIndex] then
                setTilePressed(self)
            end
        end)

        tile:SetScript("OnMouseUp", function(self, button)
            -- Find the tile currently underneath the cursor
            local activeIndex = hoveredTileIndex

            if activeIndex then
                hoveredTileIndex = activeIndex

                if button == "LeftButton" then
                    if rightMousePressed then
                        chordTile(activeIndex)
                    elseif not revealed[activeIndex] and not flagged[activeIndex] then
                        revealTile(activeIndex)
                    end
                elseif button == "RightButton" then
                    if leftMousePressed then
                        chordTile(activeIndex)
                    end
                end
            end

            leftMousePressed = false
            rightMousePressed = false
            pressedTileIndex = nil

            for i = 1, COLS * ROWS do
                if not revealed[i] and not flagged[i] then
                    setTileRaised(tiles[i])
                end
            end
        end)

        tileSlots[tileIndex] = tile
    end
end

faceButton:SetScript("OnClick", function(self, button)
    if button == "RightButton" then
        cycleTheme()
    else
        resetGame()
    end
end)

faceButton:SetScript("OnMouseDown", function(self, button)
    if button == "LeftButton" then
        faceButton:ClearAllPoints()
        faceButton:SetPoint("CENTER", header, "CENTER", 2, -2)
        playMineSound(1115)
    end
end)

faceButton:SetScript("OnMouseUp", function()
    faceButton:ClearAllPoints()
    faceButton:SetPoint("CENTER", header, "CENTER", 0, 0)
end)

faceButton:SetScript("OnLeave", function()
    faceButton:ClearAllPoints()
    faceButton:SetPoint("CENTER", header, "CENTER", 0, 0)
end)

-- Restore the original compact close-button size and position.
if minesweeper.CloseButton then
    minesweeper.CloseButton:SetSize(26, 26)
    minesweeper.CloseButton:ClearAllPoints()
    minesweeper.CloseButton:SetPoint("TOPRIGHT", minesweeper, "TOPRIGHT", -1, 0) -- close button position
end

local highScoresButton = CreateFrame("Button", nil, minesweeper, "UIPanelButtonTemplate")
highScoresButton:SetSize(26, 26)
highScoresButton:SetText("")
if minesweeper.CloseButton then
    highScoresButton:SetPoint("RIGHT", minesweeper.CloseButton, "LEFT", 2, 1) -- score button position (relative to close button)
else
    highScoresButton:SetPoint("TOPRIGHT", minesweeper, "TOPRIGHT", -26, -2)
end
highScoresButton:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up")
highScoresButton:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Down")

local function setHighScoresShown(shown)
    if shown then
        leaderboard:Show()
        highScoresButton:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up")
        highScoresButton:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Down")
    else
        leaderboard:Hide()
        highScoresButton:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up")
        highScoresButton:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Down")
    end

    if MinesweeperForeverCharacterDB then
        MinesweeperForeverCharacterDB.scoreboardOpen = shown and true or false
    end
end

highScoresButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText("High Scores")
    GameTooltip:Show()
end)
highScoresButton:SetScript("OnLeave", GameTooltip_Hide)
highScoresButton:SetScript("OnClick", function()
    setHighScoresShown(not leaderboard:IsShown())
end)

setHighScoresShown(false)


resetGame()
refreshLeaderboard()

local savedVariablesLoader = CreateFrame("Frame")
savedVariablesLoader:RegisterEvent("ADDON_LOADED")
savedVariablesLoader:RegisterEvent("PLAYER_LOGIN")
savedVariablesLoader:SetScript("OnEvent", function(self, event, loadedAddonName)
    if event == "ADDON_LOADED" then
        if loadedAddonName ~= "Minesweeper_Forever" then
            return
        end

        ensureScoreDatabase()
        updateMinimapButtonPosition(MinesweeperForeverDB.minimapAngle or 220)
        setMinimapButtonShown(not MinesweeperForeverDB.hideMinimap)

        MinesweeperForeverCharacterDB = MinesweeperForeverCharacterDB or {}

        -- 1. Load saved theme
        if type(MinesweeperForeverCharacterDB.theme) == "string"
            and THEMES[MinesweeperForeverCharacterDB.theme] then
            currentTheme = MinesweeperForeverCharacterDB.theme
        else
            currentTheme = "Horde"
            MinesweeperForeverCharacterDB.theme = currentTheme
        end

        -- 2. Load saved board size
        local savedPreset = MinesweeperForeverCharacterDB.preset
        if type(savedPreset) ~= "string" or not SIZE_PRESETS[savedPreset] then
            savedPreset = "Beginner"
            MinesweeperForeverCharacterDB.preset = savedPreset
        end
        configureBoardSizeDynamic(savedPreset)
        updateSizeButtonDirection()

        -- 3. Load saved scoreboard open/close state
        local isScoreboardOpen = MinesweeperForeverCharacterDB.scoreboardOpen == true
        setHighScoresShown(isScoreboardOpen)

        applyTheme(true)
        self:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_LOGIN" then
        applyTheme(true)

        print(highlightText("Minesweeper Forever:") .. " Type " .. highlightText("/ms") .. " or " .. highlightText("/minesweeper") .. " to play!")
        self:UnregisterEvent("PLAYER_LOGIN")
    end
end)

minesweeper:SetScript("OnMouseUp", function(self, button)
    leftMousePressed = false
    rightMousePressed = false
    pressedTileIndex = nil

    for i = 1, COLS * ROWS do
        if not revealed[i] and not flagged[i] then
            setTileRaised(tiles[i])
        end
    end
end)

function configureBoardSize(presetName)
    local preset = SIZE_PRESETS[presetName]
    if not preset then
        preset = SIZE_PRESETS.Beginner
        presetName = "Beginner"
    end

    currentPresetName = presetName
    COLS = preset.cols
    ROWS = preset.rows
    MINE_COUNT = preset.mines

    local boardWidth = (COLS * TILE_SIZE) + 6
    local boardHeight = (ROWS * TILE_SIZE) + 6

    header:SetWidth(boardWidth)
    board:SetSize(boardWidth, boardHeight)
    minesweeper:SetWidth(math.max(boardWidth + 26, 248))
    minesweeper:SetHeight(boardHeight + 106)

    for i = 1, MAX_COLS * MAX_ROWS do
        mines[i] = false
        revealed[i] = false
        flagged[i] = false
    end

    for row = 1, 9 do
        for col = 1, 9 do
            local activeIndex = (row - 1) * 9 + col
            local slot = tileSlots[(row - 1) * MAX_COLS + col]
            if slot then
                if row <= ROWS and col <= COLS then
                    local activeIndex = (row - 1) * COLS + col
                    slot.tileIndex = activeIndex
                    slot:ClearAllPoints()
                    slot:SetPoint("TOPLEFT", board, "TOPLEFT", 3 + (col - 1) * TILE_SIZE, -3 - (row - 1) * TILE_SIZE)
                    slot:Show()
                    tiles[activeIndex] = slot
                    clearTileLabel(slot)
                    setTileRaised(slot)
                else
                    slot:Hide()
                end
            end
        end
    end

    for row = 1, MAX_ROWS do
        for col = 1, MAX_COLS do
            if row > 9 or col > 9 then
                local slot = tileSlots[(row - 1) * MAX_COLS + col]
                if slot then
                    slot:Hide()
                end
            end
        end
    end

    started = false
    gameOver = false
    won = false
    elapsed = 0
    timerText:SetText("000")
    updateMineCounter()
    if type(applyTheme) == "function" then
        applyTheme(true)
    end
end

function configureBoardSizeDynamic(presetName)
    local preset = SIZE_PRESETS[presetName]
    if not preset then
        preset = SIZE_PRESETS.Beginner
        presetName = "Beginner"
    end

    currentPresetName = presetName
    COLS = preset.cols
    ROWS = preset.rows
    MINE_COUNT = preset.mines

    local boardWidth = (COLS * TILE_SIZE) + 6
    local boardHeight = (ROWS * TILE_SIZE) + 6

    header:SetWidth(boardWidth)
    board:SetSize(boardWidth, boardHeight)
    minesweeper:SetWidth(math.max(boardWidth + 26, 248))
    minesweeper:SetHeight(boardHeight + 106)

    for i = 1, MAX_COLS * MAX_ROWS do
        mines[i] = false
        revealed[i] = false
        flagged[i] = false
    end

    for row = 1, MAX_ROWS do
        for col = 1, MAX_COLS do
            local slot = tileSlots[(row - 1) * MAX_COLS + col]
            if slot then
                if row <= ROWS and col <= COLS then
                    local activeIndex = (row - 1) * COLS + col
                    slot.tileIndex = activeIndex
                    slot:ClearAllPoints()
                    slot:SetPoint("TOPLEFT", board, "TOPLEFT", 3 + (col - 1) * TILE_SIZE, -3 - (row - 1) * TILE_SIZE)
                    slot:Show()
                    tiles[activeIndex] = slot
                    clearTileLabel(slot)
                    setTileRaised(slot)
                else
                    slot:Hide()
                end
            end
        end
    end

    started = false
    gameOver = false
    won = false
    elapsed = 0
    timerText:SetText("000")
    updateMineCounter()
    if type(applyTheme) == "function" then
        applyTheme(true)
    end

    refreshLeaderboard()
end

local sizeButton = CreateFrame("Button", nil, minesweeper, "UIPanelButtonTemplate")
sizeButton:SetSize(26, 26)
sizeButton:SetText("")
sizeButton:SetPoint("TOPLEFT", minesweeper, "TOPLEFT", -2, 1) -- size button position
sizeButton:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up")
sizeButton:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Down")

function updateSizeButtonDirection()
    if currentPresetName == "Expert" then
        sizeButton:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up")
        sizeButton:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Down")
        local normalTexture = sizeButton:GetNormalTexture()
        local pushedTexture = sizeButton:GetPushedTexture()
        if normalTexture and normalTexture.SetRotation then
            normalTexture:SetRotation(-math.pi / 2)
        end
        if pushedTexture and pushedTexture.SetRotation then
            pushedTexture:SetRotation(-math.pi / 2)
        end
    else
        sizeButton:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up")
        sizeButton:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Down")
        local normalTexture = sizeButton:GetNormalTexture()
        local pushedTexture = sizeButton:GetPushedTexture()
        if normalTexture and normalTexture.SetRotation then
            normalTexture:SetRotation(math.pi / 2)
        end
        if pushedTexture and pushedTexture.SetRotation then
            pushedTexture:SetRotation(math.pi / 2)
        end
    end
end

updateSizeButtonDirection()

local sizeOrder = { "Beginner", "Intermediate", "Expert" }

sizeButton:SetScript("OnEnter", function(self)
    local preset = SIZE_PRESETS[currentPresetName] or SIZE_PRESETS.Beginner
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(string.format("Size: %s (%dx%d)", currentPresetName, preset.cols, preset.rows))
    GameTooltip:Show()
end)
sizeButton:SetScript("OnLeave", GameTooltip_Hide)
sizeButton:SetScript("OnClick", function()
    local nextPreset = "Beginner"
    for i, name in ipairs(sizeOrder) do
        if name == currentPresetName then
            nextPreset = sizeOrder[(i % #sizeOrder) + 1]
            break
        end
    end

    MinesweeperForeverCharacterDB = MinesweeperForeverCharacterDB or {}
    MinesweeperForeverCharacterDB.preset = nextPreset

    configureBoardSizeDynamic(nextPreset)
    updateSizeButtonDirection()
end)

local function hexToRGB(hex)
    hex = (hex or "#FFFFFF"):gsub("#", "")
    local r = tonumber(hex:sub(1, 2), 16) or 255
    local g = tonumber(hex:sub(3, 4), 16) or 255
    local b = tonumber(hex:sub(5, 6), 16) or 255
    return r / 255, g / 255, b / 255
end

function applyTheme(resetFace)
    local theme = THEMES[currentTheme]
    local r, g, b = hexToRGB(theme.color)
    mineCounter:SetTextColor(r, g, b)
    timerText:SetTextColor(r, g, b)

    -- Update all currently placed flags
    for i = 1, COLS * ROWS do
        if flagged[i] and tiles[i] then
            tiles[i].icon:SetTexture(theme.flag)
        end
    end

    if resetFace then
        faceButton:ClearAllPoints()
        faceButton:SetPoint("CENTER", header, "CENTER", 0, 0)
        faceButton:SetNormalTexture(theme.face)
    end
end

function cycleTheme()
    local nextTheme = "Horde"

    for i, name in ipairs(THEME_ORDER) do
        if name == currentTheme then
            nextTheme = THEME_ORDER[(i % #THEME_ORDER) + 1]
            break
        end
    end

    currentTheme = nextTheme

    -- Save the selection for this character
    MinesweeperForeverCharacterDB.theme = currentTheme

    applyTheme(true)
end

-- Minimap Button (Icon: 2065634)
local minimapButton = CreateFrame("Button", "MinesweeperForeverMinimapButton", Minimap)
minimapButton:SetSize(31, 31)
minimapButton:SetFrameStrata("MEDIUM")
minimapButton:SetFrameLevel(8)
minimapButton:EnableMouse(true)
minimapButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")
minimapButton:RegisterForDrag("LeftButton")
minimapButton:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

local minimapOverlay = minimapButton:CreateTexture(nil, "OVERLAY")
minimapOverlay:SetSize(53, 53)
minimapOverlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
minimapOverlay:SetPoint("TOPLEFT")

local minimapIcon = minimapButton:CreateTexture(nil, "BACKGROUND")
minimapIcon:SetSize(18, 18)
minimapIcon:SetTexture(2065634)
minimapIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
minimapIcon:SetPoint("CENTER", 0, 0)

if minimapButton.CreateMaskTexture then
    local mask = minimapButton:CreateMaskTexture()
    mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(minimapIcon)
    minimapIcon:AddMaskTexture(mask)
end

function updateMinimapButtonPosition(angle)
    local rad = math.rad(angle or 220)
    local radius = 105
    local x = math.cos(rad) * radius
    local y = math.sin(rad) * radius
    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

function setMinimapButtonShown(shown)
    MinesweeperForeverDB = MinesweeperForeverDB or {}
    MinesweeperForeverDB.hideMinimap = not shown
    if shown then
        minimapButton:Show()
    else
        minimapButton:Hide()
    end
end

minimapButton:SetScript("OnDragStart", function(self)
    self:SetScript("OnUpdate", function()
        local mx, my = Minimap:GetCenter()
        local cx, cy = GetCursorPosition()
        local scale = Minimap:GetEffectiveScale()
        cx, cy = cx / scale, cy / scale
        local angle = math.deg(math.atan2(cy - my, cx - mx))
        MinesweeperForeverDB = MinesweeperForeverDB or {}
        MinesweeperForeverDB.minimapAngle = angle
        updateMinimapButtonPosition(angle)
    end)
end)

minimapButton:SetScript("OnDragStop", function(self)
    self:SetScript("OnUpdate", nil)
end)

minimapButton:SetScript("OnClick", function(self, button)
    local frame = MinesweeperForever.minesweeper
    if not frame then return end
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
    end
end)

minimapButton:SetScript("OnEnter", function(self)
    local r, g, b = hexToRGB(SYSTEM_HIGHLIGHT_COLOR)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("Minesweeper Forever", r, g, b)
    GameTooltip:AddLine("Left-Click: Toggle Minesweeper", 1, 1, 1)
    GameTooltip:AddLine("Drag: Move Minimap Icon", 0.7, 0.7, 0.7)
    GameTooltip:Show()
end)

minimapButton:SetScript("OnLeave", GameTooltip_Hide)

updateMinimapButtonPosition(220)

SLASH_MINESWEEPERFOREVER1 = "/ms"
SLASH_MINESWEEPERFOREVER2 = "/minesweeper"

SlashCmdList["MINESWEEPERFOREVER"] = function(msg)
    local cmd = (msg or ""):match("^%s*(.-)%s*$"):lower()

    if cmd == "minimap" or cmd == "toggle" or cmd == "mm" or cmd == "m"then
        local shouldShow = not minimapButton:IsShown()
        setMinimapButtonShown(shouldShow)
        print(highlightText("Minesweeper Forever:") .. " Minimap icon " .. (shouldShow and "shown." or "hidden."))
        return
    end

    if cmd == "stats" or cmd == "statistics" or cmd == "s" then
        ensureScoreDatabase()
        local w = MinesweeperForeverDB.stats.wins
        local totalWins = getTotalWins()
        local deaths = MinesweeperForeverDB.stats.deaths or 0
        print(string.format("%s Wins: %d (Beginner: %d, Intermediate: %d, Expert: %d) | Deaths: %d",
            highlightText("Minesweeper Forever:"),
            totalWins,
            w.Beginner or 0,
            w.Intermediate or 0,
            w.Expert or 0,
            deaths))
        return
    end    

    local frame = MinesweeperForever.minesweeper
    if not frame then return end

    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
    end
end

applyTheme(true)

configureBoardSizeDynamic("Beginner")
