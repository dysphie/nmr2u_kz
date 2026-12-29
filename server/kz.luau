-- KZ: the timer, checkpoints and teleports of every player. This script decides everything; the players' own scripts
-- ask and show. Source Maps leaves the map's zones in map.zones: "start x y z x y z" and "end x y z x y z", two corners
-- in the map's units.
local runs, zones, map = {}, {}, nil
local MOST = 200

local function Corner(o, k, x, y, z)
    return Vector(o.x + x * k, o.y - y * k, o.z + z * k)
end -- Source's y axis is the other way
local function Point(text)
    local v = string.split(text, " ")
    return Vector(tonumber(v[1]), tonumber(v[2]), tonumber(v[3]))
end
local function LoadZones()
    zones = {}
    map = GetShared("map.name")
    if not map then
        return
    end
    local o, k = Point(GetShared("map.origin")), tonumber(GetShared("map.scale"))
    for line in string.gmatch(GetShared("map.zones") or "", "[^\r\n]+") do
        local w = string.split(line, " ")
        local n = {}
        for i = 2, 7 do
            n[i - 1] = tonumber(w[i])
        end
        if #n == 6 then
            local a, b = Corner(o, k, n[1], n[2], n[3]), Corner(o, k, n[4], n[5], n[6])
            zones[w[1]] = { math.min(a.x, b.x), math.min(a.y, b.y), a.z, math.max(a.x, b.x), math.max(a.y, b.y), b.z }
        end
    end
end
local FEET, HALF = 88, 30 -- from the middle of a player down to their feet, and out to their side
local function Inside(z, p)
    return z
        and p.x > z[1] - HALF
        and p.x < z[4] + HALF
        and p.y > z[2] - HALF
        and p.y < z[5] + HALF
        and p.z - FEET > z[3] - 10
        and p.z - FEET < z[6]
end

local function Run(p)
    local r = runs[p.id]
    if not r then
        r = { points = {}, at = 0, tps = 0, zone = false }
        runs[p.id] = r
    end
    return r
end
local function Tell(p, r)
    p:Send(string.format("kz %d %d %d", r.at, #r.points, r.tps))
end
local function Reset(p, r)
    r.points = {}
    r.at = 0
    r.tps = 0
    r.since = nil
    p:Send("kz_time off")
    Tell(p, r)
end
local function Clock(t)
    return string.format("%d:%06.3f", t // 60, t % 60)
end

local function Go(p, r)
    local c = r.points[r.at]
    if not c then
        return
    end
    p:SetOrigin(c.origin)
    p:SetVelocity(Vector())
    p:SetAngles(c.angles.x, c.angles.y)
    r.tps += 1
    Tell(p, r)
end
local function Command(name, fn)
    AddCommand(name, function(p)
        if GetShared("map.name") and p:IsAlive() then
            fn(p, Run(p))
        end
    end)
end
Command("cp", function(p, r)
    if not p:IsOnGround() then
        return
    end
    if #r.points >= MOST then
        table.remove(r.points, 1)
    end
    table.insert(r.points, { origin = p:GetOrigin() + Vector(0, 0, 2), angles = p:GetAngles() })
    r.at = #r.points
    Tell(p, r)
end)
Command("tp", Go)
Command("prev", function(p, r)
    if r.at > 1 then
        r.at -= 1
        Go(p, r)
    end
end)
Command("next", function(p, r)
    if r.at < #r.points then
        r.at += 1
        Go(p, r)
    end
end)
Command("r", function(p, r)
    local z = zones.start
    if not z then
        return
    end
    p:SetOrigin(Vector((z[1] + z[4]) / 2, (z[2] + z[5]) / 2, z[3] + FEET + 6))
    p:SetVelocity(Vector())
    Reset(p, r)
end)

On("frame", function()
    local now = GetTime()
    if GetShared("map.name") ~= map then
        LoadZones()
        runs = {}
    end
    if not zones.start then
        return
    end
    for _, p in GetPlayers() do
        local r, at = Run(p), p:GetOrigin()
        if not at or (p.host and GetShared("player.replay")) or GetShared("replay." .. p.id) then
            continue
        end
        if Inside(zones.start, at) then
            if not r.zone then
                Reset(p, r)
            end
            r.zone = true
        elseif r.zone then
            r.zone = false
            r.since = now
            r.points = {}
            r.at = 0
            r.tps = 0
            p:Send("kz_time on")
            Tell(p, r)
        elseif r.since and Inside(zones["end"], at) then
            local t = now - r.since
            r.since = nil
            p:Send(string.format("kz_time %.3f", t))
            PrintToAll(string.format("%s  %s  %d TP", p.name, Clock(t), r.tps))
        end
    end
end)
Every(0.5, function()
    if map then
        for _, p in GetPlayers() do
            if p:IsAlive() then
                p:SetStamina(p:GetMaxStamina())
                p:SetPlayerCollision(false)
            end
        end
    end
end)
On("player_hurt", function()
    return map ~= nil
end)
On("player_disconnect", function(e)
    if e.player then
        runs[e.player.id] = nil
    end
end)
On("player_spawn", function(e)
    if e.player and runs[e.player.id] then
        Tell(e.player, runs[e.player.id])
    end
end)
