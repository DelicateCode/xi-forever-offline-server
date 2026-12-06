-----------------------------------
-- Area: Tavnazian Safehold
--  NPC: Quelveuiat
-- !pos -3.177 -22.750 -25.970 26
-----------------------------------
---@type TNpcEntity
local entity = {}

local pathNodes =
{
    { x = -3.177, y = -22.750, z = -25.970, rotation = 132, wait = 35000 },
    { x = 3.177, y = -22.750, z = -25.970, rotation = 0, wait = 35000 },
}

entity.onSpawn = function(npc)
    npc:initNpcAi()
    npc:setPos(xi.path.first(pathNodes))
    npc:pathThrough(pathNodes, xi.path.flag.PATROL)
end

-- (XI: Forever Offline, 2026-12-05, Magnum and kentutan85: trading both crest keys after A Hard Day's Knight did
-- nothing at all, not even the scene) the quest's own trade (A_Hard_Days_Knight.lua) did not answer for them. This
-- runs when nothing else took the trade: both keys, the quest done and no Temple Knight Key yet = the key.
entity.onTrade = function(player, npc, trade)
    if
        player:hasCompletedQuest(xi.questLog.OTHER_AREAS, xi.quest.id.otherAreas.A_HARD_DAYS_KNIGHT) and
        not player:hasKeyItem(xi.keyItem.TEMPLE_KNIGHT_KEY) and
        npcUtil.tradeHasExactly(trade, { xi.item.SEALION_CREST_KEY, xi.item.CORAL_CREST_KEY })
    then
        player:confirmTrade()
        npcUtil.giveKeyItem(player, xi.keyItem.TEMPLE_KNIGHT_KEY)
    end
end

return entity
