local addonName, ns = ...

local Data = {
    MAX_LEVEL = 60,
    MOB_XP_PER_LEVEL = 5,
    MOB_XP_BASE = 45,
    FOREVER_SCALING = 0.89,
    CLASSIC_SCALING = 1.0,
    QUEST_MULTIPLIER_BASE = 8,
    QUEST_MULTIPLIER_PER_LEVEL = 0.19,
    CUMULATIVE_XP = {
        0, 400, 1300, 2700, 4800, 7600, 11200, 15700, 21100, 27600,
        35200, 44000, 54100, 65500, 78400, 92800, 108800, 126500, 145900, 167200,
        190400, 215600, 242900, 272300, 304000, 338000, 374400, 413300, 454700, 499000,
        546400, 597200, 651700, 710300, 773100, 840200, 911800, 987900, 1068700, 1154400,
        1245100, 1341000, 1442300, 1549100, 1661600, 1779900, 1904200, 2034700, 2171500, 2314800,
        2464700, 2621400, 2785100, 2955900, 3134000, 3319600, 3512900, 3714000, 3923200, 4084700,
    },
}
Data.MAX_XP = Data.CUMULATIVE_XP[Data.MAX_LEVEL]

local function BuildKillTable(scale)
    local result = {
        MOB_XP = {},
        CUMULATIVE_KILLS = { 0 },
    }
    for level = 1, Data.MAX_LEVEL - 1 do
        local mobXP = math.floor((Data.MOB_XP_PER_LEVEL * level + Data.MOB_XP_BASE) * scale + 0.5)
        local levelXP = Data.CUMULATIVE_XP[level + 1] - Data.CUMULATIVE_XP[level]
        result.MOB_XP[level] = mobXP
        -- Keep fractional kills throughout the sum; round only for display.
        result.CUMULATIVE_KILLS[level + 1] = result.CUMULATIVE_KILLS[level] + levelXP / mobXP
    end
    result.TOTAL_KILLS = result.CUMULATIVE_KILLS[Data.MAX_LEVEL]
    return result
end

-- Precompute both modes once, so changing scaling needs no table rebuild.
Data.FOREVER_KILLS = BuildKillTable(Data.FOREVER_SCALING)
Data.CLASSIC_KILLS = BuildKillTable(Data.CLASSIC_SCALING)

-- Quest XP uses its own curve, independent of the selected mob XP scaling.
Data.AVG_QUEST_XP = {}
Data.CUMULATIVE_QUESTS = { 0 }
for level = 1, Data.MAX_LEVEL - 1 do
    local questXP = math.floor((Data.MOB_XP_PER_LEVEL * level + Data.MOB_XP_BASE)
        * (Data.QUEST_MULTIPLIER_BASE + Data.QUEST_MULTIPLIER_PER_LEVEL * level) + 0.5)
    local levelXP = Data.CUMULATIVE_XP[level + 1] - Data.CUMULATIVE_XP[level]
    Data.AVG_QUEST_XP[level] = questXP
    -- Preserve fractional equivalents until the final display rounding.
    Data.CUMULATIVE_QUESTS[level + 1] = Data.CUMULATIVE_QUESTS[level] + levelXP / questXP
end
Data.TOTAL_QUESTS = Data.CUMULATIVE_QUESTS[Data.MAX_LEVEL]
ns.Data = Data
