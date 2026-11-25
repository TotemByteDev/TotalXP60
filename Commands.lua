local addonName, ns = ...

local defaults = {
    locked = false,
    showPercent = true,
    showRemaining = false,
    currentLevelOnly = false,
    showKills = true,
    showQuests = true,
    useForeverScaling = true,
}

function ns.InitializeDatabase()
    if type(TotalXP60DB) ~= "table" then
        TotalXP60DB = {}
    end
    -- Extend existing settings in place, preserving position and boolean choices.
    for key, value in pairs(defaults) do
        if type(TotalXP60DB[key]) ~= type(value) then
            TotalXP60DB[key] = value
        end
    end
    ns.db = TotalXP60DB
end

local function Message(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cffffd100TotalXP60:|r " .. message)
end

function ns.ToggleRemaining()
    if not ns.db then
        return
    end
    ns.db.showRemaining = not ns.db.showRemaining
    ns.UI.UpdateText()
    local scope = ns.db.currentLevelOnly and "Current Level" or "60"
    Message((ns.db.showRemaining and "Display mode: remaining." or "Display mode: cumulative progress.") .. " Scope: " .. scope .. ".")
end

function ns.ToggleLevelScope()
    if not ns.db then
        return
    end
    ns.db.currentLevelOnly = not ns.db.currentLevelOnly
    ns.UI.UpdateText()
    Message(ns.db.currentLevelOnly and "Scope: Current Level." or "Scope: 60.")
end

local function PrintInfo()
    local info = ns.UI.GetInfo()
    if not info then
        return
    end
    Message("Scope: " .. info.scope .. ". Display: " .. info.mode .. ".")
    if info.mobXP then
        Message(info.status .. ": normal equal-level mob " .. info.mobXP .. "; average open-world quest " .. info.questXP .. ".")
    else
        Message(info.status .. ".")
    end
    Message("Mob scaling: " .. info.scaling .. ". " .. info.questModel)
    Message(info.equivalents)
    if info.explanation then
        Message(info.explanation)
    end
    Message(info.caveat)
    Message("For the hover tooltip, use /txp unlock and point at the counter.")
end

-- SavedVariables and slash bindings are the only globals defined by this file.
SLASH_TOTALXP601 = "/txp"
SLASH_TOTALXP602 = "/totalxp"
SlashCmdList["TOTALXP60"] = function(message)
    local db = ns.db
    if not db then
        return
    end
    local command = message:match("^%s*(.-)%s*$"):lower()
    if command == "info" then
        PrintInfo()
    elseif command == "reset" then
        ns.UI.ResetPosition()
        Message("Position reset to screen center.")
    elseif command == "lock" or command == "unlock" then
        db.locked = command == "lock"
        ns.UI.ApplyLock()
        Message(db.locked and "Frame locked." or "Frame unlocked; left-drag to move.")
    elseif command == "percent" then
        db.showPercent = not db.showPercent
        ns.UI.UpdateText()
        Message(db.showPercent and "Percentage shown." or "Percentage hidden.")
    elseif command == "remaining" or command == "rem" then
        ns.ToggleRemaining()
    elseif command == "level" or command == "lvl" then
        ns.ToggleLevelScope()
    elseif command == "kills" then
        db.showKills = not db.showKills
        ns.UI.UpdateText()
        Message(db.showKills and "Estimated equivalent kills shown." or "Estimated equivalent kills hidden.")
    elseif command == "quests" then
        db.showQuests = not db.showQuests
        ns.UI.UpdateText()
        Message(db.showQuests and "Estimated equivalent quests shown." or "Estimated equivalent quests hidden.")
    elseif command == "scaling" then
        db.useForeverScaling = not db.useForeverScaling
        ns.UI.UpdateText()
        Message(db.useForeverScaling and "Mob XP scaling: WoW Forever (0.89x)." or "Mob XP scaling: Classic (1.0x).")
    else
        Message("/txp or /totalxp: info, reset, lock, unlock, percent, kills, quests, scaling, remaining (rem), level (lvl). When unlocked: hover for details, left-drag to move, right-click to toggle remaining, Shift+right-click to toggle level scope.")
    end
end
