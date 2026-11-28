local addonName, ns = ...

-- Level requirements and normal, equal-level solo mob XP:
-- https://www.wowhead.com/forever/classicplus-experience-calculator-outro
-- Checked 2026-11-28. Mob XP excludes rested XP and other bonuses.
local Data = {
    MAX_LEVEL = 60,
    MOB_XP_PER_LEVEL = 5,
    MOB_XP_BASE = 45,
    QUEST_MULTIPLIER_BASE = 8,
    QUEST_MULTIPLIER_PER_LEVEL = 0.19,
    -- Indexed by current level: entry 59 is the XP required from 59 to 60.
    XP_TO_NEXT_LEVEL = {
        400, 900, 1400, 2100, 2800, 3600, 4500, 5400, 6500, 7600,
        8800, 10100, 11400, 12900, 14400, 16000, 17700, 19400, 21300, 23200,
        25200, 27300, 29400, 31700, 34000, 36400, 38900, 41400, 44300, 47400,
        50800, 54500, 58600, 62800, 67100, 71600, 76100, 80800, 85700, 90700,
        95800, 101000, 106300, 111800, 117500, 123200, 129100, 135100, 141200, 147500,
        153900, 160400, 167100, 173900, 180800, 187900, 195000, 202300, 209800,
    },
}
Data.CUMULATIVE_XP = { 0 }
for level = 1, Data.MAX_LEVEL - 1 do
    Data.CUMULATIVE_XP[level + 1] = Data.CUMULATIVE_XP[level] + Data.XP_TO_NEXT_LEVEL[level]
end
Data.MAX_XP = Data.CUMULATIVE_XP[Data.MAX_LEVEL]

local function BuildKillTable()
    local result = {
        MOB_XP = {},
        CUMULATIVE_KILLS = { 0 },
    }
    for level = 1, Data.MAX_LEVEL - 1 do
        local mobXP = Data.MOB_XP_PER_LEVEL * level + Data.MOB_XP_BASE
        local levelXP = Data.XP_TO_NEXT_LEVEL[level]
        result.MOB_XP[level] = mobXP
        -- Keep fractional kills throughout the sum; round only for display.
        result.CUMULATIVE_KILLS[level + 1] = result.CUMULATIVE_KILLS[level] + levelXP / mobXP
    end
    result.TOTAL_KILLS = result.CUMULATIVE_KILLS[Data.MAX_LEVEL]
    return result
end

Data.FOREVER_KILLS = BuildKillTable()

-- Quest rewards remain a configured estimate, not sourced per-quest XP values.
Data.AVG_QUEST_XP = {}
Data.CUMULATIVE_QUESTS = { 0 }
for level = 1, Data.MAX_LEVEL - 1 do
    local questXP = math.floor((Data.MOB_XP_PER_LEVEL * level + Data.MOB_XP_BASE)
        * (Data.QUEST_MULTIPLIER_BASE + Data.QUEST_MULTIPLIER_PER_LEVEL * level) + 0.5)
    local levelXP = Data.XP_TO_NEXT_LEVEL[level]
    Data.AVG_QUEST_XP[level] = questXP
    -- Preserve fractional equivalents until the final display rounding.
    Data.CUMULATIVE_QUESTS[level + 1] = Data.CUMULATIVE_QUESTS[level] + levelXP / questXP
end
Data.TOTAL_QUESTS = Data.CUMULATIVE_QUESTS[Data.MAX_LEVEL]
ns.Data = Data
