_G.Delay = 0.5 -- Change if it bans you.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Network = require(game:GetService("ReplicatedStorage").Modules.Network)

local stats = require(game:GetService("ReplicatedStorage").Characters.Stats.Chazz)
stats.MinDistance = 0
stats.MaxDistance = 99999
stats.DropPercentage = 0

for _, v in getgc(true) do
    if type(v) == "table" and rawget(v, "Damage") ~= nil and rawget(v, "FireRate") ~= nil then
        v.MinDistance = 0
        v.MaxDistance = 99999
        v.DropPercentage = 0
    end
end

for _, v in getgc(true) do
    if type(v) == "function" and islclosure(v) then
        local source = debug.info(v, "s")
        if source and source:find("Framework") then
            local name = debug.info(v, "n")
            if name == "antiCheat" then
                hookfunction(v, newcclosure(function() end))
                break
            end
        end
    end
end

local oldSend = Network.send
Network.send = newcclosure(function(self, key, ...)
    if key == "applyDamage" then return end
    return oldSend(self, key, ...)
end)

Network.registered["receiveDamage"] = function() end

local LocalPlayer = Players.LocalPlayer

local function isEnemy(plr)
    if plr == LocalPlayer then return false end
    if not LocalPlayer.Team or not plr.Team then return true end
    return plr.Team ~= LocalPlayer.Team
end

local lastHit = {}

RunService.Heartbeat:Connect(function()
    local now = tick()
    local delay = type(_G.Delay) == "number" and _G.Delay or math.random(30, 60) / 100
    for _, plr in ipairs(Players:GetPlayers()) do
        if not isEnemy(plr) then continue end
        if now - (lastHit[plr.Name] or 0) < delay then continue end
        local char = plr.Character
        if not char then continue end
        local head = char:FindFirstChild("Head")
        if not head then continue end
        Network:send("hit", head, nil, nil)
        lastHit[plr.Name] = now
    end
end)
