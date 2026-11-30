local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Spectate = {}
Spectate.__index = Spectate

local function humanoid(player)
    local character = player and player.Character
    local h = character and character:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0 and h or nil
end

function Spectate.new(canWatch)
    return setmetatable({LocalPlayer = Players.LocalPlayer, CanWatch = canWatch or function() return true end,
        Target = nil, Targets = {}, Index = 0}, Spectate)
end

function Spectate:Refresh()
    local targets = {}
    for _, player in Players:GetPlayers() do
        if player ~= self.LocalPlayer and humanoid(player) and self.CanWatch(player) then table.insert(targets, player) end
    end
    table.sort(targets, function(a,b) return a.UserId < b.UserId end)
    local found = self.Target and table.find(targets, self.Target)
    self.Targets = targets
    self.Index = found or math.clamp(self.Index, #targets > 0 and 1 or 0, #targets)
    return targets
end

function Spectate:Apply()
    local camera = workspace.CurrentCamera
    local target = self.Targets[self.Index]
    local subject = humanoid(target)
    if not camera or not subject then self:Stop(); return false end
    self.Target = target
    camera.CameraType = Enum.CameraType.Custom
    camera.CameraSubject = subject
    return true
end

function Spectate:Start()
    if self.Connection then return true end
    self:Refresh()
    if not self:Apply() then return false end
    local elapsed = 0
    self.Connection = RunService.Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < 0.2 then return end
        elapsed = 0
        self:Refresh()
        self:Apply()
    end)
    return true
end

function Spectate:Advance(direction)
    if not self.Connection or (direction ~= 1 and direction ~= -1) then return false end
    self:Refresh()
    if #self.Targets == 0 then self:Stop(); return false end
    if table.find(self.Targets, self.Target) then
        self.Index = ((self.Index - 1 + direction) % #self.Targets) + 1
    end
    return self:Apply()
end

function Spectate:Stop()
    if self.Connection then self.Connection:Disconnect(); self.Connection = nil end
    self.Target, self.Index = nil, 0
    local camera = workspace.CurrentCamera
    if not camera then return end
    local subject = humanoid(self.LocalPlayer)
    if subject then
        camera.CameraType = Enum.CameraType.Custom
        camera.CameraSubject = subject
    else
        camera.CameraType = Enum.CameraType.Scriptable
    end
end

function Spectate:Destroy() self:Stop() end
return Spectate
