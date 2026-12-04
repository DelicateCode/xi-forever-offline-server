-- (2026-12-03) "No overrides declared in module" was logged as an error at every server start, once for each custom
-- file that made a Module (Module:new) and never added an override to it. The server's loader (moduleutils.cpp
-- registerModule) treats such a module as malformed. This test loads the real module_utils.lua, runs every Lua file
-- that modules/init.txt loads from custom/lua and custom/late with stand-ins for the game, and counts the modules
-- the loader would report, as it does after each file. era_exp.lua is also run in its 3 cases.
--   luajit test_modules_declare_overrides.lua <server root>
local ROOT = assert(arg[1], 'usage: test_modules_declare_overrides.lua <server root>')
local passed, failed = 0, 0
local function check(c, l) if c then passed = passed + 1 else failed = failed + 1; io.write('FAIL: ', l, '\n') end end
local function readAll(p) local f = io.open(p, 'rb'); if not f then return nil end; local s = f:read('*a'); f:close(); return s end

-- a stand-in for anything of the game the files touch while they load: indexable, callable, comparable
local dummy
local dmeta = {}
dmeta.__index = function() return dummy end
dmeta.__newindex = function() end
dmeta.__call = function() return dummy end
dmeta.__concat = function() return '' end
dmeta.__tostring = function() return 'dummy' end
dmeta.__unm = function() return 0 end
for _, op in ipairs({ '__add', '__sub', '__mul', '__div', '__mod', '__pow' }) do dmeta[op] = function() return 0 end end
dmeta.__lt = function() return false end
dmeta.__le = function() return false end
dmeta.__len = function() return 0 end
dummy = setmetatable({}, dmeta)

-- the real Module helpers, with the real xi table they fill in
local realG = _G
xi = setmetatable({}, { __index = function(t, k) return dummy end })
xi.module = {}
utils = setmetatable({ splitStr = function(s, sep) local r = {} for p in s:gmatch('[^' .. sep .. ']+') do r[#r + 1] = p end return r end }, { __index = function() return dummy end })
assert(loadfile(ROOT .. '/modules/module_utils.lua'))()
check(type(Module) == 'table' and type(Module.new) == 'function', '1. module_utils.lua loads: Module:new is there')

-- runs one file as the map server does and returns what the loader would log for it
local function runFile(rel, extraEnv)
    xi.module.registry = {}
    xi.module.commandRegistry = {}
    xi.module.registerCommand = function(name, cmd) table.insert(xi.module.commandRegistry, { name = name, command = cmd }) end
    local chunk, err = loadfile(ROOT .. '/modules/' .. rel)
    if not chunk then return nil, err end
    local env = setmetatable(extraEnv or {}, { __index = function(_, k)
        local v = rawget(realG, k)
        if v ~= nil then return v end
        return dummy
    end })
    env.xi = xi
    env.Module = Module
    env.require = function(name)
        if name == 'modules/module_utils' then return true end
        if extraEnv and extraEnv.__require then return extraEnv.__require(name) end
        return dummy
    end
    env.print = function() end
    env._G = env
    setfenv(chunk, env)
    local ok, e = pcall(chunk)
    if not ok then return nil, e end
    local empty = {}
    for _, mod in ipairs(xi.module.registry) do
        if #(mod.overrides or {}) == 0 then empty[#empty + 1] = mod.name end
    end
    return { modules = #xi.module.registry, empty = empty }
end

-- every Lua file init.txt loads from custom/lua and the custom/late folder
local init = assert(readAll(ROOT .. '/modules/init.txt'), 'no modules/init.txt')
local files = {}
for line in init:gmatch('[^\r\n]+') do
    line = line:gsub('#.*', ''):gsub('^%s+', ''):gsub('%s+$', '')
    if line:match('^custom/lua/.+%.lua$') then files[#files + 1] = line end
end
local late = io.popen((package.config:sub(1, 1) == '\\' and 'dir /b "' .. (ROOT .. '/modules/custom/late'):gsub('/', '\\') .. '"' or 'ls "' .. ROOT .. '/modules/custom/late"'))
for n in late:lines() do if n:match('%.lua$') then files[#files + 1] = 'custom/late/' .. n end end
late:close()

local ran, notRun, reported = 0, {}, {}
for _, rel in ipairs(files) do
    local r, e = runFile(rel)
    if r then
        ran = ran + 1
        for _, name in ipairs(r.empty) do reported[#reported + 1] = name .. ' (' .. rel .. ')' end
    else
        notRun[#notRun + 1] = rel .. ': ' .. tostring(e):sub(1, 120)
    end
end
io.write(string.format('   %d files listed, %d run with stand-ins, %d could not run with stand-ins\n', #files, ran, #notRun))
for _, n in ipairs(notRun) do io.write('   (not run: ', n, ')\n') end
check(#files >= 100, '2. init.txt lists the custom files (' .. #files .. ')')

-- the 8 files of the fix must run, so their result is known
local FIXED = {
    'custom/lua/delivery_take.lua', 'custom/lua/squad_space.lua', 'custom/lua/squad_chain.lua', 'custom/lua/gambit_status.lua',
    'custom/lua/era_exp.lua', 'custom/lua/rse.lua', 'custom/lua/skateboard.lua', 'custom/late/squad_gear_score.lua',
}
for i, rel in ipairs(FIXED) do
    local r, e = runFile(rel)
    check(r ~= nil, string.format('3.%d %s runs with stand-ins (%s)', i, rel, tostring(e)))
    check(r and #r.empty == 0, string.format('4.%d %s: no module without overrides (%s)', i, rel, r and table.concat(r.empty, ', ') or '-'))
end
check(#reported == 0, '5. no file the server loads makes a module without overrides: ' .. table.concat(reported, '; '))

-- the command files still register their command
local r = runFile('custom/lua/delivery_take.lua')
check(r and #xi.module.commandRegistry == 1 and xi.module.commandRegistry[1].name == 'deliverybox', '6. delivery_take still registers !deliverybox')

-- era_exp: its login override exists only when the experience tables were not there when it loaded
local function eraExp(configEnabled, tablesThere)
    local meta = getmetatable(xi)
    setmetatable(xi, nil) -- (a missing table must read as nil here, not as a stand-in)
    xi.data = tablesThere and { experiencePoints = { baseTable = {} } } or nil
    xi.experiencePoints = tablesThere and {} or nil
    local out = runFile('custom/lua/era_exp.lua', {
        ReloadExperienceData = function() end,
        __require = function(name)
            if name:find('era_exp_config') then return { enabled = configEnabled } end
            return dummy
        end,
    })
    xi.data, xi.experiencePoints = nil, nil
    setmetatable(xi, meta)
    return out
end
local off = eraExp(false, true)
check(off and off.modules == 0, '7. era_exp switched off: no module, nothing logged')
local on = eraExp(true, true)
check(on and on.modules == 0, '8. era_exp on, tables loaded: tables applied at once, no module')
local late2 = eraExp(true, false)
check(late2 and late2.modules == 1 and #late2.empty == 0, '9. era_exp on, tables not loaded yet: one module with its onGameIn override')
local o = late2 and xi.module.registry[1] and xi.module.registry[1].overrides[1]
check(o and o.name == 'xi.player.onGameIn' and type(o.func) == 'function', '10. ... the override is xi.player.onGameIn')

io.write(string.format('%d passed, %d failed\n', passed, failed))
os.exit(failed == 0 and 0 or 1)
