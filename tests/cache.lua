-- Run from the skin directory with: lua tests/cache.lua
local file = os.tmpname()
SKIN = {GetVariable = function(_, name) return name == "CURRENTPATH" and "./" or file end}
local cache = dofile("ClaudeUsageCache.lua")
local function input(text)
    local f = assert(io.open(file, "wb"))
    f:write(text)
    f:close()
end
local function expect(period, value, reason)
    local actual, problem = cache.read(period)
    assert(actual == value and problem == reason, period .. ": " .. tostring(actual) .. ", " .. tostring(problem))
end
local ok, problem = pcall(function()
    os.remove(file)
    expect("5h", nil, "no data")
    input('{"usageData":{"utilization5h":')
    expect("5h", nil, "no data")
    input('{"usageData":{"utilization5h":0,"utilization7d":1e-2}}')
    expect("5h", 0)
    expect("7d", 1)
    input('{"usageData":{"utilization5h":1,"reset5hAt":1,"utilization7d":1.1}}')
    expect("5h", nil, "stale")
    expect("7d", nil, "no data")
    input('{"usageData":{"utilization5h":"0.5","utilization7d":0.67}}')
    expect("5h", nil, "no data")
    expect("7d", 67)
    local mode = "Trailing5h"
    SELF = {GetOption = function() return mode end}
    dofile("ClaudeUsage.lua")
    Initialize()
    assert(Update() == "no data")
    mode = "Trailing7d"
    assert(Update() == "67%")
    dofile("ClaudeUsagePct.lua")
    Initialize()
    mode = "Pct7d"
    assert(Update() == 67)
end)
os.remove(file)
assert(ok, problem)
print("Cache and measure tests passed")
