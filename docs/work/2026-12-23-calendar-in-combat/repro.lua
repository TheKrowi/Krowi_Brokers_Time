-- Run from the repo root with the kit's Lua: lua51\lua.exe docs\work\2026-12-23-calendar-in-combat\repro.lua
-- Loads the real file on small stand-ins for the game. Exits 1 on a failure.
local root = arg[1] or "."
local failed = 0
local function Check(name, got, want)
    local ok = got == want
    if not ok then failed = failed + 1 end
    print((ok and "PASS " or "FAIL ") .. name .. ": got " .. tostring(got) .. ", want " .. tostring(want))
end
local function Env()
    local e = {}
    e._G = e
    return setmetatable(e, { __index = _G })
end
local function Load(path, env, addon)
    local f = assert(io.open(root .. "/" .. path, "rb"))
    local s = f:read("*a"):gsub("^\239\187\191", "")
    f:close()
    local chunk = assert(loadstring(s, "@" .. path))
    setfenv(chunk, env)
    chunk("x", addon)
end
local function Nothing() end
local L = setmetatable({}, { __index = function(_, k) return k end })
-- Clicks the clock and returns what opened
local function Click(inCombat, shift, hasCalendar, button)
    local e = Env()
    local did, onClick = {}, nil
    e.KrowiBTI_Options, e.KrowiBTI_SavedData = {}, {}
    e.InCombatLockdown = function() return inCombat end
    e.IsShiftKeyDown = function() return shift end
    e.Calendar_LoadUI = hasCalendar and Nothing or nil
    e.ToggleCalendar = function() did[#did + 1] = "calendar" end
    e.ToggleTimeManager = function() did[#did + 1] = "time manager" end
    e.ERR_NOT_IN_COMBAT = "combat message"
    e.UIErrorsFrame = { AddMessage = function(_, text) did[#did + 1] = text end }
    Load("Krowi_Brokers_Time.lua", e, { Util = { IsMainline = true }, Menu = { ShowPopup = function() did[#did + 1] = "menu" end },
        Broker = { InitBroker = function(_, _, _, _, _, click) onClick = click end, RegisterEvents = Nothing } })
    onClick({}, button or "LeftButton")
    return table.concat(did, ", ")
end
Check("click in combat", Click(true, false, true), "combat message")
Check("click out of combat", Click(false, false, true), "calendar")
Check("Shift-click in combat", Click(true, true, true), "time manager")
Check("click in combat on a client without a calendar", Click(true, false, false), "time manager")
Check("right-click in combat", Click(true, false, true, "RightButton"), "menu")
os.exit(failed == 0 and 0 or 1)