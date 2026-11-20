local addonName = ...

local xpTable = {
    0, 400, 1300, 2700, 4800, 7600, 11200, 15700, 21100, 27600,
    35200, 44000, 54100, 65500, 78400, 92800, 108800, 126500, 145900, 167200,
    190400, 215600, 242900, 272300, 304000, 338000, 374400, 413300, 454700, 499000,
    546400, 597200, 651700, 710300, 773100, 840200, 911800, 987900, 1068700, 1154400,
    1245100, 1341000, 1442300, 1549100, 1661600, 1779900, 1904200, 2034700, 2171500, 2314800,
    2464700, 2621400, 2785100, 2955900, 3134000, 3319600, 3512900, 3714000, 3923200, 4084700,
}
local maxXP = xpTable[60]
local db

-- These globals are required by WoW: the named frame, SavedVariables, and slash bindings.
local frame = CreateFrame("Frame", "TotalXP60Frame", UIParent)
frame:SetSize(280, 24)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
frame:SetMovable(true)
frame:SetClampedToScreen(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:Hide()

local text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
text:SetPoint("CENTER", frame, "CENTER", 0, 0)
text:SetTextColor(1, 1, 1)
text:SetShadowColor(0, 0, 0, 1)
text:SetShadowOffset(1, -1)

local function FormatNumber(value)
    local formatted = string.format("%.0f", value):reverse():gsub("(%d%d%d)", "%1,")
    return (formatted:reverse():gsub("^,", ""))
end

local function UpdateText()
    if not db then
        return
    end

    local level = UnitLevel("player")
    local totalXP
    if level >= 60 then
        totalXP = maxXP
    else
        totalXP = math.min(maxXP, (xpTable[level] or 0) + UnitXP("player"))
    end

    local display = FormatNumber(totalXP) .. " / " .. FormatNumber(maxXP)
    if db.showPercent then
        display = display .. string.format(" (%.1f%%)", totalXP / maxXP * 100)
    end
    text:SetText(display)
    frame:SetSize(text:GetStringWidth() + 16, text:GetStringHeight() + 12)
end

local function SavePosition()
    local point, _, relativePoint, x, y = frame:GetPoint(1)
    db.point = point
    db.relativePoint = relativePoint
    db.x = x
    db.y = y
end

local function StopDragging()
    frame:StopMovingOrSizing()
    if db then
        SavePosition()
    end
end

local function ApplyLock()
    StopDragging()
    frame:SetMovable(not db.locked)
    -- Locked text is click-through, so it does not intercept gameplay clicks.
    frame:EnableMouse(not db.locked)
end

local function ResetPosition()
    frame:StopMovingOrSizing()
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    SavePosition()
end

local validPoints = {
    TOPLEFT = true, TOP = true, TOPRIGHT = true,
    LEFT = true, CENTER = true, RIGHT = true,
    BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true,
}

local function Initialize()
    if type(TotalXP60DB) ~= "table" then
        TotalXP60DB = {}
    end
    db = TotalXP60DB
    if type(db.locked) ~= "boolean" then
        db.locked = false
    end
    if type(db.showPercent) ~= "boolean" then
        db.showPercent = true
    end

    if validPoints[db.point] and validPoints[db.relativePoint]
        and type(db.x) == "number" and type(db.y) == "number" then
        frame:ClearAllPoints()
        frame:SetPoint(db.point, UIParent, db.relativePoint, db.x, db.y)
    else
        ResetPosition()
    end
    ApplyLock()
    UpdateText()
    frame:Show()
end

frame:SetScript("OnDragStart", function(self)
    if db and not db.locked then
        self:StartMoving()
    end
end)
frame:SetScript("OnDragStop", StopDragging)

local function RefreshNextFrame(self)
    self:SetScript("OnUpdate", nil)
    UpdateText()
end

frame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == addonName then
            Initialize()
            self:UnregisterEvent("ADDON_LOADED")
        end
        return
    end
    if event == "PLAYER_XP_UPDATE" and arg1 ~= "player" then
        return
    end
    -- Coalesce events and let UnitLevel/UnitXP settle after a level-up.
    -- OnUpdate removes itself after one refresh; there is no continuous polling.
    self:SetScript("OnUpdate", RefreshNextFrame)
end)

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_XP_UPDATE")
frame:RegisterEvent("PLAYER_LEVEL_UP")

local function Message(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cffffd100TotalXP60:|r " .. message)
end

SLASH_TOTALXP601 = "/txp"
SLASH_TOTALXP602 = "/totalxp"
SlashCmdList["TOTALXP60"] = function(message)
    if not db then
        return
    end
    local command = message:match("^%s*(.-)%s*$"):lower()
    if command == "reset" then
        ResetPosition()
        Message("Position reset to screen center.")
    elseif command == "lock" or command == "unlock" then
        db.locked = command == "lock"
        ApplyLock()
        Message(db.locked and "Frame locked." or "Frame unlocked; left-drag to move.")
    elseif command == "percent" then
        db.showPercent = not db.showPercent
        UpdateText()
        Message(db.showPercent and "Percentage shown." or "Percentage hidden.")
    else
        Message("/txp or /totalxp: reset, lock, unlock, percent. Left-drag to move when unlocked.")
    end
end
