-----------------------------------
-- Outpost warp in Jeuno (XI: Forever Offline, 2026-12-08; Akiraheaven's suggestion, as on HorizonXI)
--
-- The launcher's RULES page, "Outpost warp NPC in Jeuno" (main.JEUNO_OP_WARP, off by default: the era has none).
-- On, an Outpost Warper stands by Home Point #1 in Lower Jeuno. Talk to her and pick an outpost: she sends you there for
-- the same fee and by the same rules as your nation's own outpost teleporters (xi.conquest.canTeleportToOutpost and
-- xi.conquest.outpostFee in scripts/globals/conquest.lua): only outposts whose supplies you delivered, only at the
-- outpost's level, triple the fee where another nation holds the region. Gil only (the teleporters also take conquest
-- points; she does not). The list is the game's own GM-prompt menu (player:customMenu), three outposts a page.
-- The switch is read when the server starts: the launcher restarts it at PLAY.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('op_warp_jeuno')

local ZONE  = 245 -- Lower Jeuno
local AT    = { x = -96.6, y = 0.0, z = -183.4, rot = 64 } -- two yalms from Home Point #1 (-98.588 0.001 -183.416)
local NAME  = 'Outpost Warper'
local PER_PAGE = 3

local REGION_NAMES =
{
    [0] = 'Ronfaure', 'Zulkheim', 'Norvallen', 'Gustaberg', 'Derfland', 'Sarutabaruta', 'Kolshushu', 'Aragoneu',
    'Fauregandi', 'Valdeaunia', 'Qufim Island', "Li'Telor", 'Kuzotz', 'Vollbow', 'Elshimo Lowlands', 'Elshimo Uplands',
    'Tu\'Lia', 'Movalpolos', 'Tavnazian Archipelago',
}

local function enabled()
    local v = xi.settings and xi.settings.main and xi.settings.main.JEUNO_OP_WARP
    return v == true or (tonumber(v) or 0) ~= 0
end

local function say(player, text)
    player:printToPlayer(text, xi.msg.channel.NS_SAY, NAME)
end

-- the outposts this character may warp to now: { { region, name, fee }, ... }
local function choices(player)
    local list = {}
    for region = 0, 18 do
        local ok, can = pcall(xi.conquest.canTeleportToOutpost, player, region)
        if ok and can then
            local okFee, fee = pcall(xi.conquest.outpostFee, player, region)
            list[#list + 1] = { region = region, name = REGION_NAMES[region] or ('Region ' .. region), fee = okFee and fee or 0 }
        end
    end

    return list
end

local showPage -- (forward)

local function warp(player, c)
    if not xi.conquest.canTeleportToOutpost(player, c.region) then
        say(player, 'That outpost is not open to you.')
        return
    end

    local fee = xi.conquest.outpostFee(player, c.region)
    if player:getGil() < fee then
        say(player, string.format('The warp to %s is %d gil. Come back when you have it, kupo!', c.name, fee))
        return
    end

    player:delGil(fee)
    say(player, string.format('Off to %s! (%d gil)', c.name, fee))
    player:addStatusEffect(xi.effect.TELEPORT, { power = xi.teleport.id.OUTPOST, duration = 1, origin = player, icon = 0, subPower = c.region })
end

showPage = function(player, list, page)
    local pages = math.max(1, math.ceil(#list / PER_PAGE))
    page = math.max(1, math.min(pages, page))
    local options = {}
    for i = (page - 1) * PER_PAGE + 1, math.min(#list, page * PER_PAGE) do
        local c = list[i]
        options[#options + 1] = { string.format('%s (%d gil)', c.name, c.fee), function(p)
            warp(p, c)
        end }
    end

    if pages > 1 then
        options[#options + 1] = { page < pages and 'Next page' or 'First page', function(p)
            p:timer(50, function(pp)
                showPage(pp, list, page < pages and page + 1 or 1)
            end)
        end }
    end

    player:customMenu({ title = string.format('Outpost warp (%d/%d)', page, pages), options = options })
end

local function onTrigger(player, npc)
    if not enabled() then
        return
    end

    local list = choices(player)
    if #list == 0 then
        say(player, 'I can send you to any outpost whose supplies you delivered for your nation, kupo. You have none yet!')
        return
    end

    showPage(player, list, 1)
end

m:addOverride('xi.server.onServerStart', function()
    super()

    if not enabled() then
        return
    end

    local zone = GetZone(ZONE)
    if zone == nil then
        return
    end

    local look = 2368 -- (a plain Hume look when the crowds module is not there)
    if xi.crowds and type(xi.crowds.makeLook) == 'function' then
        local ok, l = pcall(xi.crowds.makeLook, 6, 4, 'WHM', 3)
        if ok and l then
            look = l
        end
    end

    local npc = zone:insertDynamicEntity({
        objtype     = xi.objType.NPC,
        name        = 'OutpostWarper',
        packetName  = NAME,
        look        = look,
        x           = AT.x,
        y           = AT.y,
        z           = AT.z,
        rotation    = AT.rot,
        widescan    = 1,
        onTrigger   = onTrigger,
    })
    print(string.format('[op_warp_jeuno] %s', npc and 'the Outpost Warper is in Lower Jeuno' or 'could not place the Outpost Warper'))
end)

return m
