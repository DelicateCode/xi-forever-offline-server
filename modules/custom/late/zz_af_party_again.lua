-----------------------------------
-- XI: Forever Offline (2026-12-08, mir1000: RNG AF1 and RDM AF2 would not start with a RNG / RDM squad mate)
-- custom/lua/af_party.lua lets a called squad mate's job count for the artifact quests. It does that at server start,
-- but the late modules load after it, and one that loads a fresh copy of a quest (quest_waits.lua with Short quest
-- waits: Enveloped in Darkness, Yomi Okuri, A Thief in Norg) and drops the older copies left a copy without it.
-- This runs the same step again after them (named zz_ so it is the last of the late folder). Nothing is wrapped twice.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('af_party_again')

m:addOverride('xi.server.onServerStart', function()
    super()

    if xi.afParty and type(xi.afParty.wrapAll) == 'function' then
        xi.afParty.wrapAll('(again, after the late modules) ')
    end
end)

return m
