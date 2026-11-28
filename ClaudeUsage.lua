-- Claude usage bar, styled to match the VS Code "Claude Token View" status bar item.
-- Rainmeter's bundled Lua/GetStringValue() pipeline decodes returned strings as the
-- system codepage, not UTF-8 -- multi-byte UTF-8 sequences (block glyphs,
-- emoji) come out as mojibake. Keep every returned string plain ASCII; use a native
-- Meter=Bar for the progress indicator instead of text blocks.

local COLOR_GREEN  = "137,209,133,255"
local COLOR_YELLOW = "204,167,0,255"
local COLOR_RED    = "241,76,76,255"

local function colorFor(percent, limitStatus)
    if limitStatus and limitStatus ~= "allowed" then return COLOR_RED end
    if percent >= 90 then return COLOR_RED
    elseif percent >= 50 then return COLOR_YELLOW
    else return COLOR_GREEN end
end

local function formatDuration(resetEpoch)
    if not resetEpoch then return "?" end
    local diff = math.max(0, resetEpoch - os.time())
    if diff == 0 then return "now" end
    local days = math.floor(diff / 86400); diff = diff - days * 86400
    local hours = math.floor(diff / 3600); diff = diff - hours * 3600
    local minutes = math.floor(diff / 60)
    local parts = {}
    if days > 0 then table.insert(parts, days .. "d") end
    if hours > 0 or days > 0 then table.insert(parts, hours .. "h") end
    table.insert(parts, minutes .. "m")
    return table.concat(parts, " ")
end

local function trailingFor(percent, resetEpoch)
    if percent >= 100 then
        return "reset " .. formatDuration(resetEpoch)
    end
    return string.format("%d%%", percent)
end

local cache
function Initialize()
    cache = dofile(SKIN:GetVariable("CURRENTPATH") .. "ClaudeUsageCache.lua")
end

function Update()
    local mode = SELF:GetOption("Mode", "")
    local period = mode:sub(-2)
    local pct, problem, reset, status = cache.read(period)
    if mode:match("^Label") then return period end
    if mode:match("^Color") then
        return problem and "159,166,178,255" or colorFor(pct, status)
    end
    if mode:match("^Trailing") then
        return problem or trailingFor(pct, reset)
    end
    return pct or 0
end
