local addonName, ns = ...

local Data = ns.Data
local Core = {}
ns.Core = Core

-- All calculations take explicit inputs and do not access WoW APIs or settings.
function Core.GetTotalXP(level, xp)
    if level >= Data.MAX_LEVEL then
        return Data.MAX_XP
    end
    return math.min(Data.MAX_XP, (Data.CUMULATIVE_XP[level] or 0) + math.max(0, xp))
end

function Core.GetEquivalentKills(level, xp, useForeverScaling)
    local kills = useForeverScaling and Data.FOREVER_KILLS or Data.CLASSIC_KILLS
    local total = math.floor(kills.TOTAL_KILLS + 0.5)
    if level >= Data.MAX_LEVEL then
        return total, total
    end
    -- UnitLevel can be unavailable briefly during login; show no progress then.
    if not kills.MOB_XP[level] then
        return 0, total
    end
    local current = math.floor(kills.CUMULATIVE_KILLS[level] + math.max(0, xp) / kills.MOB_XP[level] + 0.5)
    return math.min(current, total), total
end

function Core.GetEquivalentQuests(level, xp)
    local total = math.floor(Data.TOTAL_QUESTS + 0.5)
    if level >= Data.MAX_LEVEL then
        return total, total
    end
    if not Data.AVG_QUEST_XP[level] then
        return 0, total
    end
    local current = math.floor(Data.CUMULATIVE_QUESTS[level] + math.max(0, xp) / Data.AVG_QUEST_XP[level] + 0.5)
    return math.min(current, total), total
end

local function GetLevelEquivalents(currentXP, maxXP, remainingXP, averageXP)
    -- No next-level estimates exist at the level cap or before level data is ready.
    if not averageXP or averageXP <= 0 then
        return 0, 0, 0
    end
    return math.floor(currentXP / averageXP + 0.5),
        math.floor(maxXP / averageXP + 0.5),
        math.max(0, math.ceil(remainingXP / averageXP))
end

function Core.GetStats(level, xp, useForeverScaling, xpMax)
    local currentXP = Core.GetTotalXP(level, xp)
    local currentKills, totalKills = Core.GetEquivalentKills(level, xp, useForeverScaling)
    local currentQuests, totalQuests = Core.GetEquivalentQuests(level, xp)
    -- The caller supplies UnitXPMax so this helper remains independent of WoW APIs.
    local levelCurrentXP = math.max(0, xp)
    local levelMaxXP = math.max(0, xpMax or 0)
    local levelRemainingXP = math.max(0, levelMaxXP - levelCurrentXP)
    local kills = useForeverScaling and Data.FOREVER_KILLS or Data.CLASSIC_KILLS
    local levelCurrentKills, levelTotalKills, levelRemainingKills = GetLevelEquivalents(
        levelCurrentXP, levelMaxXP, levelRemainingXP, kills.MOB_XP[level])
    local levelCurrentQuests, levelTotalQuests, levelRemainingQuests = GetLevelEquivalents(
        levelCurrentXP, levelMaxXP, levelRemainingXP, Data.AVG_QUEST_XP[level])
    return {
        currentXP = currentXP,
        totalXP = Data.MAX_XP,
        remainingXP = math.max(0, Data.MAX_XP - currentXP),
        currentKills = currentKills,
        totalKills = totalKills,
        remainingKills = math.max(0, totalKills - currentKills),
        currentQuests = currentQuests,
        totalQuests = totalQuests,
        remainingQuests = math.max(0, totalQuests - currentQuests),
        levelCurrentXP = levelCurrentXP,
        levelMaxXP = levelMaxXP,
        levelRemainingXP = levelRemainingXP,
        levelCurrentKills = levelCurrentKills,
        levelTotalKills = levelTotalKills,
        levelRemainingKills = levelRemainingKills,
        levelCurrentQuests = levelCurrentQuests,
        levelTotalQuests = levelTotalQuests,
        levelRemainingQuests = levelRemainingQuests,
    }
end

function Core.FormatNumber(value)
    local formatted = string.format("%.0f", value):reverse():gsub("(%d%d%d)", "%1,")
    return (formatted:reverse():gsub("^,", ""))
end
