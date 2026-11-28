local json = dofile(SKIN:GetVariable("CURRENTPATH") .. "json.lua")
local cache = {}

function cache.read(period)
    local path = SKIN:GetVariable("CachePath")
    if not path or path == "" then return nil, "no data" end
    local f = io.open(path, "rb")
    if not f then return nil, "no data" end
    local text = f:read(65537)
    f:close()
    if not text or #text > 65536 then return nil, "no data" end
    local ok, root = pcall(json.decode, text)
    if not ok or type(root) ~= "table" or type(root.usageData) ~= "table" then
        return nil, "no data"
    end
    local data = root.usageData
    local value = data["utilization" .. period]
    if type(value) ~= "number" or value ~= value or value < 0 or value > 1 then
        return nil, "no data"
    end
    local reset = data["reset" .. period .. "At"]
    if type(reset) ~= "number" or reset <= 0 or reset >= math.huge then reset = nil end
    if reset and reset <= os.time() then return nil, "stale" end
    return math.floor(value * 100 + 0.5), nil, reset, data.limitStatus
end

return cache
