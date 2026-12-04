-- (2026-12-03) About 160 "luautils::GetMobByID Mob doesn't exist" warnings at every server start: the Voidwalker NMs
-- of the 13 classic zones are content: wotg in the zones' mobs.yaml, so with ENABLE_WOTG = 0 they are never loaded,
-- yet each zone's onInitialize looked all of them up (xi.voidwalker.zoneOnInit). custom/late/voidwalker_off.lua
-- places a zone's Voidwalker NMs only when they are loaded (a silent GetEntityByID first).
-- This test reads the real zone data (scripts/zones/*/IDs.lua, data/zones/*/mobs.yaml), then runs every Voidwalker
-- zone's start through the real module_utils.lua (Module, applyOverride and its `super`), before and after the
-- override, with Wings of the Goddess off and on.
--   luajit test_voidwalker_off.lua <server root>
local ROOT = assert(arg[1], 'usage: test_voidwalker_off.lua <server root>')
local passed, failed = 0, 0
local function check(c, l) if c then passed = passed + 1 else failed = failed + 1; io.write('FAIL: ', l, '\n') end end
local function readAll(p) local f = io.open(p, 'rb'); if not f then return nil end; local s = f:read('*a'); f:close(); return s end
local WIN = package.config:sub(1, 1) == '\\'
local function list(dir)
    local out = {}
    local p = io.popen(WIN and ('dir /b "' .. dir:gsub('/', '\\') .. '"') or ('ls "' .. dir .. '"'))
    for n in p:lines() do out[#out + 1] = n end
    p:close()
    return out
end

-----------------------------------
-- 1. the data
-----------------------------------
-- id -> content tag of the mob or of its template ('' when none); nil when the id is not in the file
local function readMobs(path)
    local text = readAll(path)
    if not text then return {} end
    local content, ids, idTemplate, cur, lastId = {}, {}, {}, nil, nil
    for line in (text .. '\n'):gmatch('([^\n]*)\n') do
        line = line:gsub('\r$', '')
        local name = line:match('^  ([%w_]+):%s*$')
        if name then
            cur = name
            lastId = name:match('^%d+$') and tonumber(name) or nil
            if lastId then ids[lastId] = true end
        end
        local c = line:match('^    content:%s*(%S+)')
        if c and cur then content[cur] = c end
        local t = line:match('^    template:%s*(%S+)')
        if t and lastId then idTemplate[lastId] = t end
    end
    local tagOf = {}
    for id in pairs(ids) do
        tagOf[id] = content[tostring(id)] or (idTemplate[id] and content[idTemplate[id]]) or ''
    end
    return tagOf
end

local Z = {}            -- the Voidwalker zones: { name, ids = { {id, tag} } }
local total, noData = 0, {}
for _, dir in ipairs(list(ROOT .. '/scripts/zones')) do
    local zoneLua = readAll(ROOT .. '/scripts/zones/' .. dir .. '/Zone.lua')
    if zoneLua and zoneLua:find('xi%.voidwalker%.zoneOnInit') then
        local ids = readAll(ROOT .. '/scripts/zones/' .. dir .. '/IDs.lua') or ''
        local block = ids:match('VOIDWALKER%s*=%s*(%b{})') or ''
        local tags = readMobs(ROOT .. '/data/zones/' .. dir:lower():gsub('_%[s%]$', '_s') .. '/mobs.yaml')
        local z = { name = dir, ids = {}, list = {} }
        for num in block:gsub('%-%-[^\n]*', ''):gmatch('%d%d%d%d%d%d%d%d') do
            local id = tonumber(num)
            total = total + 1
            if tags[id] == nil then noData[#noData + 1] = dir .. ' ' .. num end
            z.ids[#z.ids + 1] = { id = id, tag = tags[id] or '?' }
            z.list[#z.list + 1] = id
        end
        Z[#Z + 1] = z
    end
end
local wotgZones, sZones, mixed = 0, 0, {}
for _, z in ipairs(Z) do
    local w, u = 0, 0
    for _, e in ipairs(z.ids) do if e.tag == 'wotg' then w = w + 1 elseif e.tag == '' then u = u + 1 end end
    if w == #z.ids then wotgZones = wotgZones + 1
    elseif u == #z.ids and z.name:find('%[S%]$') then sZones = sZones + 1
    else mixed[#mixed + 1] = z.name end
end
io.write(string.format('   %d Voidwalker zones, %d NM ids: %d zones with every NM content wotg, %d [S] zones with untagged NMs\n',
    #Z, total, wotgZones, sZones))
check(#Z == 24 and total == 288, '1. 24 Voidwalker zones, 288 NM ids (' .. #Z .. ', ' .. total .. ')')
check(#noData == 0, '2. every NM id is in its zone\'s mobs.yaml: ' .. table.concat(noData, ', '))
check(wotgZones == 13 and sZones == 11 and #mixed == 0, '3. 13 classic zones all wotg, 11 [S] zones all untagged, none mixed: ' .. table.concat(mixed, ', '))

-----------------------------------
-- 2. the override, through the real module helpers
-----------------------------------
xi = { module = {}, settings = { main = { ENABLE_WOTG = 0 } } }
utils = { splitStr = function(s, sep) local r = {} for p in s:gmatch('[^' .. sep .. ']+') do r[#r + 1] = p end return r end }
assert(loadfile(ROOT .. '/modules/module_utils.lua'))()
xi.module.registry = {}

-- the game world: an NM is loaded unless it is wotg content and WotG is off ([S] zones counted as loaded)
local warnings, placed, silentLooks = 0, 0, 0
local function loaded(id)
    for _, z in ipairs(Z) do
        for _, e in ipairs(z.ids) do
            if e.id == id then return e.tag ~= 'wotg' or xi.settings.main.ENABLE_WOTG == 1 end
        end
    end
    return false
end
GetMobByID = function(id) if loaded(id) then return { id = id } end warnings = warnings + 1 return nil end
GetEntityByID = function(id, instance, silent)
    if silent then silentLooks = silentLooks + 1 end
    if loaded(id) then return { id = id } end
    if not silent then warnings = warnings + 1 end
    return nil
end
zones = {}
for i, z in ipairs(Z) do zones[i] = { mob = { VOIDWALKER = { [1] = z.list } } } end

-- the original, as scripts/globals/voidwalker.lua does it: one GetMobByID per NM, placed when it exists
local original = function(zone)
    for _, mobs in pairs(zones[zone:getID()].mob.VOIDWALKER) do
        for _, id in pairs(mobs) do
            if GetMobByID(id) then placed = placed + 1 end
        end
    end
end
xi.voidwalker = { zoneOnInit = original }
local function startAll()
    warnings, placed, silentLooks = 0, 0, 0
    for i = 1, #Z do xi.voidwalker.zoneOnInit({ getID = function() return i end }) end
    return warnings, placed
end

-- before: the unchanged start
local w0, p0 = startAll()
xi.settings.main.ENABLE_WOTG = 1
local w1, p1 = startAll()
xi.settings.main.ENABLE_WOTG = 0
io.write(string.format('   before: WotG off %d warnings, %d placed; WotG on %d warnings, %d placed\n', w0, p0, w1, p1))
check(w0 == 156, '4. before the fix, WotG off: 156 warnings at a start, as in the logs (' .. w0 .. ')')

local chunk = loadfile(ROOT .. '/modules/custom/late/voidwalker_off.lua')
check(chunk ~= nil, '5. custom/late/voidwalker_off.lua is there')
if chunk then
    local realRequire = require
    require = function() return true end
    local ok, e = pcall(chunk)
    require = realRequire
    check(ok, '6. it loads (' .. tostring(e) .. ')')
end
local mod = xi.module.registry[1]
check(mod and mod.name == 'voidwalker_off' and #mod.overrides == 1, '7. one module, one override (nothing logged as malformed)')
local o = mod and mod.overrides[1]
check(o and o.name == 'xi.voidwalker.zoneOnInit' and o.enabled, '8. it overrides xi.voidwalker.zoneOnInit, always applied')
if o then applyOverride(xi.voidwalker, 'zoneOnInit', o.func, o.name, 'voidwalker_off.lua') end

local w2, p2 = startAll()
local looks = silentLooks
xi.settings.main.ENABLE_WOTG = 1
local w3, p3 = startAll()
xi.settings.main.ENABLE_WOTG = 0
io.write(string.format('   after:  WotG off %d warnings, %d placed (%d silent looks); WotG on %d warnings, %d placed\n', w2, p2, looks, w3, p3))
check(w2 == 0, '9. WotG off: no warnings at a start (' .. w2 .. ')')
check(p2 == p0, '10. WotG off: the same NMs placed as before ([S] zones) (' .. p2 .. ' / ' .. p0 .. ')')
check(w3 == w1 and p3 == p1 and p3 == 288, '11. WotG on: as before, all 288 placed, no warnings')

io.write(string.format('%d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
