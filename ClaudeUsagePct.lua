function Update()
    local mode = SELF:GetOption("Mode", "Pct5h")
    local pct5h, pct7d = 0, 0
    local f = io.open(SKIN:GetVariable("CachePath"), "r")
    if f then
        local content = f:read("*a")
        f:close()
        local u5h = tonumber(content:match('"utilization5h"%s*:%s*([%d%.]+)')) or 0
        local u7d = tonumber(content:match('"utilization7d"%s*:%s*([%d%.]+)')) or 0
        pct5h = math.floor(u5h * 100 + 0.5)
        pct7d = math.floor(u7d * 100 + 0.5)
    end
    if mode == "Pct7d" then return pct7d end
    return pct5h
end
