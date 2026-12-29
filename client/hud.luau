-- What KZ shows, and its keys. The server does the work: a key only sends it a command.
local at, points, tps, since, done = 0, 0, 0, nil, nil
local drawn = false
local KEYS = { { "F1", "cp" }, { "F2", "tp" }, { "F3", "prev" }, { "F4", "next" }, { "F5", "r" } }
for _, k in KEYS do
    BindKey(k[1], function(down)
        if down and GetShared("map.name") then
            Say("/" .. k[2])
        end
    end)
end

On("message", function(e)
    local w = string.split(e.text, " ")
    if w[1] == "kz" then
        at, points, tps = tonumber(w[2]) or 0, tonumber(w[3]) or 0, tonumber(w[4]) or 0
    elseif w[1] == "kz_time" then
        done = tonumber(w[2])
        since = if w[2] == "on" then GetTime() else nil
    end
end)

local function Clock(t)
    return string.format("%d:%06.3f", t // 60, t % 60)
end
local function Key(name, text, x, y, down)
    SetHudText(name, text, x, y, 0.95, if down then "ffffff" else "5a5450")
end
local function Clear()
    for _, n in { "time", "speed", "w", "a", "s", "d", "duck", "jump", "f1", "f2", "f3", "f4", "f5" } do
        SetHudText(n, nil)
    end
    RemoveHud("back")
    Share("kz.hud", nil)
    drawn = false
end
Every(0.5, function()
    local me = GetPlayers()[1]
    if me and GetShared("map.name") then
        me:SetPlayerCollision(false)
    end
end)
Every(0.03, function()
    local me = GetPlayers()[1]
    local v = me and me:GetVelocity()
    if not GetShared("map.name") or GetShared("player.replay") or not v then
        if drawn then
            Clear()
        end
        return
    end
    if not drawn then
        drawn = true
        Share("kz.hud", "1")
        SetHudBox("back", 0.915, 0.5, 250, 190, "0a0303", 0.7)
    end
    local now = if since then GetTime() - since else done or 0
    SetHudText("time", Clock(now), 0.5, 0.76, 1.6, if since then "ffffff" elseif done then "8fe39a" else "b4aca4")
    SetHudText(
        "speed",
        string.format("%.0f", v:Length2D() / (tonumber(GetShared("map.scale")) or 1.905)),
        0.5,
        0.81,
        1.9,
        "ffffff"
    )
    Key("w", "W", 0.5, 0.855, IsKeyDown("W"))
    Key("a", "A", 0.482, 0.882, IsKeyDown("A"))
    Key("s", "S", 0.5, 0.882, IsKeyDown("S"))
    Key("d", "D", 0.518, 0.882, IsKeyDown("D"))
    Key("duck", "DUCK", 0.445, 0.882, IsKeyDown("LeftControl"))
    Key("jump", "JUMP", 0.555, 0.882, IsKeyDown("SpaceBar"))
    SetHudText("f1", string.format("F1  CHECKPOINT  %d/%d", at, points), 0.915, 0.436, 0.9, "ffffff")
    SetHudText("f2", string.format("F2  TELEPORT  %d", tps), 0.915, 0.468, 0.9, if at > 0 then "ffffff" else "5a5450")
    SetHudText("f3", "F3  PREVIOUS", 0.915, 0.5, 0.9, if at > 1 then "ffffff" else "5a5450")
    SetHudText("f4", "F4  NEXT", 0.915, 0.532, 0.9, if at < points then "ffffff" else "5a5450")
    SetHudText("f5", "F5  RESTART", 0.915, 0.564, 0.9, "ffffff")
end)
