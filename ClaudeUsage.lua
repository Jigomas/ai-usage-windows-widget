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

function Update()
    local selfName = "?"
    if SELF and SELF.GetOption then selfName = SELF:GetOption("Mode", "?") end

    local pct5h, pct7d, reset5h, reset7d, status = 0, 0, nil, nil, "no data"

    local f = io.open(SKIN:GetVariable("CachePath"), "r")
    if f then
        local content = f:read("*a")
        f:close()
        local u5h = tonumber(content:match('"utilization5h"%s*:%s*([%d%.]+)')) or 0
        local u7d = tonumber(content:match('"utilization7d"%s*:%s*([%d%.]+)')) or 0
        reset5h = tonumber(content:match('"reset5hAt"%s*:%s*(%d+)'))
        reset7d = tonumber(content:match('"reset7dAt"%s*:%s*(%d+)'))
        status = content:match('"limitStatus"%s*:%s*"([%a]+)"') or "unknown"
        pct5h = math.floor(u5h * 100 + 0.5)
        pct7d = math.floor(u7d * 100 + 0.5)

    end

    _G.gStatus = status
    _G.gPct5h, _G.gPct7d = pct5h, pct7d
    _G.gColor5h = colorFor(pct5h, status)
    _G.gColor7d = colorFor(pct7d, status)
    _G.gTrailing5h = trailingFor(pct5h, reset5h)
    _G.gTrailing7d = trailingFor(pct7d, reset7d)

    local result
    if selfName == "Pct7d" then result = pct7d
    elseif selfName == "Pct5h" then result = pct5h
    elseif selfName == "Color5h" then result = gColor5h
    elseif selfName == "Color7d" then result = gColor7d
    elseif selfName == "Trailing5h" then result = gTrailing5h
    elseif selfName == "Trailing7d" then result = gTrailing7d
    elseif selfName == "Label5h" then
        result = (status == "no data") and "no cache" or "5h"
    elseif selfName == "Label7d" then
        result = (status == "no data") and "" or "7d"
    else
        result = pct5h
    end


    return result
end
