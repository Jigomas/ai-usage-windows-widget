local cache
function Initialize()
    cache = dofile(SKIN:GetVariable("CURRENTPATH") .. "ClaudeUsageCache.lua")
end

function Update()
    local mode = SELF:GetOption("Mode", "Pct5h")
    return cache.read(mode:sub(-2)) or 0
end
