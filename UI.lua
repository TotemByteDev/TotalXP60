local addonName, ns = ...

local Core = ns.Core
local UI = {}
ns.UI = UI

-- The named frame is a WoW global; all other UI references stay local.
local frame = CreateFrame("Frame", "TotalXP60Frame", UIParent)
frame:SetSize(280, 24)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
frame:SetMovable(true)
frame:SetClampedToScreen(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:Hide()

local function CreateText()
    local text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    text:SetTextColor(1, 1, 1)
    text:SetShadowColor(0, 0, 0, 1)
    text:SetShadowOffset(1, -1)
    return text
end

local xpText = CreateText()
xpText:SetPoint("TOP", frame, "TOP", 0, -6)
local killsText = CreateText()
killsText:SetPoint("TOP", xpText, "BOTTOM", 0, -3)
local questsText = CreateText()

-- Shared explanation content for the hover tooltip and /txp info.
function UI.GetInfo()
    local db = ns.db
    if not db then
        return
    end
    local level = UnitLevel("player")
    local kills = db.useForeverScaling and ns.Data.FOREVER_KILLS or ns.Data.CLASSIC_KILLS
    local info = {
        level = level,
        scope = db.currentLevelOnly and "Current Level" or "Levels 1-60",
        mode = db.showRemaining and "Remaining" or "Progress",
        scaling = db.useForeverScaling and "Forever (0.89x)" or "Classic (1.0x)",
        equivalents = "Kills and quests are separate XP equivalents, not actual completed counts. Each estimates the same XP through that activity alone.",
        questModel = "Quest XP uses a configured average curve, not measured rewards. Mob scaling affects kills only.",
        caveat = "Actual rewards vary with mob/quest level, rested XP, groups, elites, and bonuses.",
    }
    if level >= ns.Data.MAX_LEVEL then
        info.status = "Level " .. ns.Data.MAX_LEVEL .. " reached"
        info.explanation = "No next-level XP, kills, or quests remain. Total scope shows the completed journey to level 60."
    elseif kills.MOB_XP[level] and ns.Data.AVG_QUEST_XP[level] then
        info.status = "Estimates at level " .. level
        info.mobXP = Core.FormatNumber(kills.MOB_XP[level]) .. " XP"
        info.questXP = Core.FormatNumber(ns.Data.AVG_QUEST_XP[level]) .. " XP"
        if db.currentLevelOnly then
            info.scope = info.scope .. " -> " .. (level + 1)
            info.explanation = "Current-level progress uses the game's actual XP requirement. Remaining kills and quests round up; progress and totals round to the nearest whole number."
        else
            info.explanation = "Total-scope estimates add up each level using that level's rewards, rather than dividing all XP by today's reward. Counts round to the nearest whole number."
        end
    else
        info.status = "Waiting for player level data"
    end
    return info
end

local function HideInfoTooltip()
    if GameTooltip:IsOwned(frame) then
        GameTooltip:Hide()
    end
end

local function ShowInfoTooltip()
    if not ns.db or ns.db.locked then
        HideInfoTooltip()
        return
    end
    local info = UI.GetInfo()
    GameTooltip:SetOwner(frame, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    GameTooltip:AddLine("TotalXP60 - Estimate details", 1, 0.82, 0)
    GameTooltip:AddDoubleLine("Scope", info.scope, 1, 1, 1, 1, 1, 1)
    GameTooltip:AddDoubleLine("Display", info.mode, 1, 1, 1, 1, 1, 1)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(info.status, 1, 0.82, 0)
    if info.mobXP then
        GameTooltip:AddDoubleLine("Normal, equal-level mob", info.mobXP, 1, 1, 1, 1, 1, 1)
        GameTooltip:AddDoubleLine("Average open-world quest", info.questXP, 1, 1, 1, 1, 1, 1)
    end
    GameTooltip:AddDoubleLine("Mob scaling", info.scaling, 1, 1, 1, 1, 1, 1)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("How to read these counters", 1, 0.82, 0)
    GameTooltip:AddLine(info.equivalents, 1, 1, 1, true)
    if info.explanation then
        GameTooltip:AddLine(info.explanation, 1, 1, 1, true)
    end
    GameTooltip:AddLine(info.questModel, 1, 1, 1, true)
    GameTooltip:AddLine(info.caveat, 0.7, 0.7, 0.7, true)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("Controls (when unlocked)", 1, 0.82, 0)
    GameTooltip:AddDoubleLine("Right-click", "Progress / Remaining", 1, 1, 1, 1, 1, 1)
    GameTooltip:AddDoubleLine("Shift + right-click", "Current Level / Total", 1, 1, 1, 1, 1, 1)
    GameTooltip:AddDoubleLine("Left-drag", "Move frame", 1, 1, 1, 1, 1, 1)
    GameTooltip:AddLine("/txp info: details in chat, even when locked.", 0.7, 0.7, 0.7, true)
    GameTooltip:Show()
end

function UI.UpdateText()
    local db = ns.db
    if not db then
        return
    end

    local level, xp = UnitLevel("player"), UnitXP("player")
    local stats = Core.GetStats(level, xp, db.useForeverScaling, UnitXPMax("player"))
    local currentXP, totalXP, remainingXP = stats.currentXP, stats.totalXP, stats.remainingXP
    local currentKills, totalKills, remainingKills = stats.currentKills, stats.totalKills, stats.remainingKills
    local currentQuests, totalQuests, remainingQuests = stats.currentQuests, stats.totalQuests, stats.remainingQuests
    if db.currentLevelOnly then
        currentXP, totalXP, remainingXP = stats.levelCurrentXP, stats.levelMaxXP, stats.levelRemainingXP
        currentKills, totalKills, remainingKills = stats.levelCurrentKills, stats.levelTotalKills, stats.levelRemainingKills
        currentQuests, totalQuests, remainingQuests = stats.levelCurrentQuests, stats.levelTotalQuests, stats.levelRemainingQuests
    end
    local display
    local displayedXP = db.showRemaining and remainingXP or currentXP
    local atLevelCap = db.currentLevelOnly and level >= ns.Data.MAX_LEVEL
    if atLevelCap then
        display = "Level " .. ns.Data.MAX_LEVEL .. " complete"
    elseif db.showRemaining then
        local suffix = db.currentLevelOnly and (" XP to " .. (level + 1)) or " XP left"
        display = Core.FormatNumber(displayedXP) .. suffix
    else
        display = Core.FormatNumber(displayedXP) .. " / " .. Core.FormatNumber(totalXP)
        if db.currentLevelOnly then
            display = display .. " (Lvl " .. level .. ")"
        end
    end
    if db.showPercent and totalXP > 0 and not atLevelCap then
        display = display .. string.format(" (%.1f%%)", displayedXP / totalXP * 100)
    end
    xpText:SetText(display)

    local width, height = xpText:GetStringWidth(), xpText:GetStringHeight()
    if db.showKills then
        if db.showRemaining then
            killsText:SetText(Core.FormatNumber(remainingKills) .. " kills left")
        else
            killsText:SetText(Core.FormatNumber(currentKills) .. " / " .. Core.FormatNumber(totalKills) .. " kills")
        end
        killsText:Show()
        width = math.max(width, killsText:GetStringWidth())
        height = height + 3 + killsText:GetStringHeight()
    else
        killsText:Hide()
    end
    if db.showQuests then
        if db.showRemaining then
            questsText:SetText(Core.FormatNumber(remainingQuests) .. " quests left")
        else
            questsText:SetText(Core.FormatNumber(currentQuests) .. " / " .. Core.FormatNumber(totalQuests) .. " quests")
        end
        questsText:ClearAllPoints()
        questsText:SetPoint("TOP", db.showKills and killsText or xpText, "BOTTOM", 0, -3)
        questsText:Show()
        width = math.max(width, questsText:GetStringWidth())
        height = height + 3 + questsText:GetStringHeight()
    else
        questsText:Hide()
    end
    frame:SetSize(width + 16, height + 12)
    if GameTooltip:IsShown() and GameTooltip:IsOwned(frame) then
        ShowInfoTooltip()
    end
end

local function SavePosition()
    local point, _, relativePoint, x, y = frame:GetPoint(1)
    local db = ns.db
    db.point = point
    db.relativePoint = relativePoint
    db.x = x
    db.y = y
end

local function StopDragging()
    frame:StopMovingOrSizing()
    if ns.db then
        SavePosition()
    end
end

function UI.ApplyLock()
    StopDragging()
    HideInfoTooltip()
    frame:SetMovable(not ns.db.locked)
    -- Locked text is click-through, so it does not intercept gameplay clicks.
    frame:EnableMouse(not ns.db.locked)
end

function UI.ResetPosition()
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
    -- ADDON_LOADED fires after Commands.lua has loaded and SavedVariables exist.
    ns.InitializeDatabase()
    local db = ns.db
    if validPoints[db.point] and validPoints[db.relativePoint]
        and type(db.x) == "number" and type(db.y) == "number" then
        frame:ClearAllPoints()
        frame:SetPoint(db.point, UIParent, db.relativePoint, db.x, db.y)
    else
        UI.ResetPosition()
    end
    UI.ApplyLock()
    UI.UpdateText()
    frame:Show()
end

frame:SetScript("OnDragStart", function(self)
    if ns.db and not ns.db.locked then
        HideInfoTooltip()
        self:StartMoving()
    end
end)
frame:SetScript("OnDragStop", StopDragging)
frame:SetScript("OnEnter", ShowInfoTooltip)
frame:SetScript("OnLeave", HideInfoTooltip)
frame:SetScript("OnHide", HideInfoTooltip)

frame:SetScript("OnMouseUp", function(self, button)
    if button == "RightButton" and ns.db and not ns.db.locked then
        if IsShiftKeyDown() then
            ns.ToggleLevelScope()
        else
            ns.ToggleRemaining()
        end
    end
end)

local function RefreshNextFrame(self)
    self:SetScript("OnUpdate", nil)
    UI.UpdateText()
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
