local repo = 'https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/'
local Library = loadstring(game:HttpGet(repo .. 'Library.lua'))()
local ThemeManager = loadstring(game:HttpGet(repo .. 'addons/ThemeManager.lua'))()
local SaveManager = loadstring(game:HttpGet(repo .. 'addons/SaveManager.lua'))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ==================== CONFIG ====================
local Config = {
    Hitbox = {
        Enabled = false,
        Size = 15,
        Freeze = false,
    },
    ESP = {
        Enabled = false,
        Lines = false,
        Skeleton = false,
        Box2D = false,
        Box3D = false,
        Corner = false,
        Full = false,
        Color = Color3.fromRGB(0, 255, 255),
    },
    Misc = {
        Fly = false,
        FlySpeed = 50,
        Speed = false,
        WalkSpeed = 16,
    }
}

-- ==================== HITBOX ====================
local function ApplyHitbox()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local head = player.Character:FindFirstChild("Head")
            if head and head:IsA("BasePart") then
                if Config.Hitbox.Enabled then
                    head.Size = Vector3.new(Config.Hitbox.Size, Config.Hitbox.Size, Config.Hitbox.Size)
                    head.Transparency = 0.7
                    head.CanCollide = false
                    head.Massless = true

                    if Config.Hitbox.Freeze then
                        local hum = player.Character:FindFirstChildOfClass("Humanoid")
                        if hum then
                            hum.WalkSpeed = 0
                            hum.JumpPower = 0
                        end
                        local root = player.Character:FindFirstChild("HumanoidRootPart")
                        if root then
                            root.Anchored = true
                        end
                    end
                else
                    head.Size = Vector3.new(2, 1, 1)
                    head.Transparency = 0
                    head.CanCollide = true
                    head.Massless = false

                    if Config.Hitbox.Freeze then
                        local root = player.Character:FindFirstChild("HumanoidRootPart")
                        if root then root.Anchored = false end
                        local hum = player.Character:FindFirstChildOfClass("Humanoid")
                        if hum then
                            hum.WalkSpeed = 16
                            hum.JumpPower = 50
                        end
                    end
                end
            end
        end
    end
end

-- ==================== ESP ====================
local ESPObjects = {}

local function ClearESP()
    for _, obj in pairs(ESPObjects) do
        if typeof(obj) == "table" then
            for _, v in pairs(obj) do
                pcall(function() if v.Remove then v:Remove() end end)
            end
        end
    end
    table.clear(ESPObjects)
end

local function CreateESP(player)
    if player == LocalPlayer then return end
    if not player.Character then return end

    local char = player.Character
    local root = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not head or not hum or hum.Health <= 0 then return end

    local drawings = {}

    if Config.ESP.Lines then
        local line = Drawing.new("Line")
        line.Visible = true
        line.Color = Config.ESP.Color
        line.Thickness = 1
        line.Transparency = 1
        drawings.Line = line
    end

    if Config.ESP.Box2D then
        local box = Drawing.new("Square")
        box.Visible = true
        box.Color = Config.ESP.Color
        box.Thickness = 1
        box.Filled = Config.ESP.Full
        box.Transparency = 1
        drawings.Box2D = box
    end

    if Config.ESP.Corner then
        for i = 1, 8 do
            local corner = Drawing.new("Line")
            corner.Visible = true
            corner.Color = Config.ESP.Color
            corner.Thickness = 1.5
            drawings["Corner"..i] = corner
        end
    end

    if Config.ESP.Skeleton then
        local parts = {"Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg"}
        for _, partName in ipairs(parts) do
            local line = Drawing.new("Line")
            line.Visible = true
            line.Color = Config.ESP.Color
            line.Thickness = 1
            drawings["Skel_"..partName] = line
        end
    end

    ESPObjects[player] = drawings
end

local function UpdateESP()
    if not Config.ESP.Enabled then
        ClearESP()
        return
    end

    for player, drawings in pairs(ESPObjects) do
        if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
            for _, d in pairs(drawings) do
                pcall(function() if d.Remove then d:Remove() end end)
            end
            ESPObjects[player] = nil
            continue
        end

        local char = player.Character
        local root = char.HumanoidRootPart
        local head = char:FindFirstChild("Head")
        local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
        local headPos = Camera:WorldToViewportPoint(head and head.Position or root.Position + Vector3.new(0, 2, 0))

        if drawings.Line then
            drawings.Line.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
            drawings.Line.To = Vector2.new(pos.X, pos.Y)
            drawings.Line.Visible = onScreen
        end

        if drawings.Box2D then
            local size = math.abs(headPos.Y - pos.Y)
            drawings.Box2D.Size = Vector2.new(size * 1.4, size * 2.2)
            drawings.Box2D.Position = Vector2.new(pos.X - (size * 0.7), pos.Y - size)
            drawings.Box2D.Visible = onScreen
            drawings.Box2D.Filled = Config.ESP.Full
        end

        if drawings.Corner1 then
            local size = math.abs(headPos.Y - pos.Y) * 1.1
            local x, y = pos.X, pos.Y - size
            local w, h = size * 1.3, size * 2.1

            local function setCorner(line, from, to)
                line.From = from
                line.To = to
                line.Visible = onScreen
            end

            setCorner(drawings.Corner1, Vector2.new(x, y), Vector2.new(x + w*0.25, y))
            setCorner(drawings.Corner2, Vector2.new(x, y), Vector2.new(x, y + h*0.25))
            setCorner(drawings.Corner3, Vector2.new(x + w, y), Vector2.new(x + w - w*0.25, y))
            setCorner(drawings.Corner4, Vector2.new(x + w, y), Vector2.new(x + w, y + h*0.25))
            setCorner(drawings.Corner5, Vector2.new(x, y + h), Vector2.new(x + w*0.25, y + h))
            setCorner(drawings.Corner6, Vector2.new(x, y + h), Vector2.new(x, y + h - h*0.25))
            setCorner(drawings.Corner7, Vector2.new(x + w, y + h), Vector2.new(x + w - w*0.25, y + h))
            setCorner(drawings.Corner8, Vector2.new(x + w, y + h), Vector2.new(x + w, y + h - h*0.25))
        end
    end
end

-- ==================== FLY & SPEED ====================
local FlyBV = nil

local function ToggleFly(state)
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end

    if state then
        FlyBV = Instance.new("BodyVelocity")
        FlyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        FlyBV.Velocity = Vector3.zero
        FlyBV.Parent = root
        hum.PlatformStand = true

        RunService:BindToRenderStep("SierraFly", Enum.RenderPriority.Camera.Value, function()
            if not Config.Misc.Fly or not FlyBV or not FlyBV.Parent then return end
            local cam = Camera.CFrame
            local dir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
            FlyBV.Velocity = dir.Magnitude > 0 and dir.Unit * Config.Misc.FlySpeed or Vector3.zero
        end)
    else
        RunService:UnbindFromRenderStep("SierraFly")
        if FlyBV then FlyBV:Destroy() FlyBV = nil end
        if hum then hum.PlatformStand = false end
    end
end

local function ApplySpeed()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = Config.Misc.Speed and Config.Misc.WalkSpeed or 16
    end
end

-- ==================== LOOPS ====================
RunService.RenderStepped:Connect(function()
    if Config.Hitbox.Enabled then
        ApplyHitbox()
    end
    UpdateESP()
end)

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(1)
        if Config.ESP.Enabled then
            CreateESP(player)
        end
    end)
end)

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        player.CharacterAdded:Connect(function()
            task.wait(1)
            if Config.ESP.Enabled then CreateESP(player) end
        end)
        if player.Character and Config.ESP.Enabled then
            CreateESP(player)
        end
    end
end

-- ==================== UI ====================
local Window = Library:CreateWindow({
    Title = 'SIERRA HUB EL CHIRICUAZO',
    Center = true,
    AutoShow = true,
    TabPadding = 8,
    MenuFadeTime = 0.2
})

local Tabs = {
    Combat = Window:AddTab('Combat'),
    ESP = Window:AddTab('ESP'),
    Misc = Window:AddTab('Misc'),
}

-- ===== COMBAT / HITBOX =====
local HitboxGroup = Tabs.Combat:AddLeftGroupbox('Hitbox')

HitboxGroup:AddToggle('HitboxEnabled', {
    Text = 'Enable Hitbox',
    Default = false,
    Callback = function(v)
        Config.Hitbox.Enabled = v
        if not v then ApplyHitbox() end
    end
})

HitboxGroup:AddSlider('HitboxSize', {
    Text = 'Head Size',
    Default = 15,
    Min = 1,
    Max = 100,
    Rounding = 0,
    Callback = function(v)
        Config.Hitbox.Size = v
    end
})

HitboxGroup:AddToggle('HitboxFreeze', {
    Text = 'Freeze Players',
    Default = false,
    Callback = function(v)
        Config.Hitbox.Freeze = v
    end
})

-- ===== ESP =====
local ESPGroup = Tabs.ESP:AddLeftGroupbox('ESP')

ESPGroup:AddToggle('ESPEnabled', {
    Text = 'Enable ESP',
    Default = false,
    Callback = function(v)
        Config.ESP.Enabled = v
        if v then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then CreateESP(p) end
            end
        else
            ClearESP()
        end
    end
})

ESPGroup:AddToggle('ESPLines', {
    Text = 'Lines (Tracers)',
    Default = false,
    Callback = function(v) Config.ESP.Lines = v end
})

ESPGroup:AddToggle('ESPSkeleton', {
    Text = 'Skeleton',
    Default = false,
    Callback = function(v) Config.ESP.Skeleton = v end
})

ESPGroup:AddToggle('ESPBox2D', {
    Text = 'Box 2D',
    Default = false,
    Callback = function(v) Config.ESP.Box2D = v end
})

ESPGroup:AddToggle('ESPBox3D', {
    Text = 'Box 3D',
    Default = false,
    Callback = function(v) Config.ESP.Box3D = v end
})

ESPGroup:AddToggle('ESPCorner', {
    Text = 'Corner Box',
    Default = false,
    Callback = function(v) Config.ESP.Corner = v end
})

ESPGroup:AddToggle('ESPFull', {
    Text = 'Full Box (Filled)',
    Default = false,
    Callback = function(v) Config.ESP.Full = v end
})

-- ===== MISC =====
local FlyGroup = Tabs.Misc:AddLeftGroupbox('Fly')

FlyGroup:AddToggle('FlyEnabled', {
    Text = 'Enable Fly',
    Default = false,
    Callback = function(v)
        Config.Misc.Fly = v
        ToggleFly(v)
    end
})

FlyGroup:AddSlider('FlySpeed', {
    Text = 'Fly Velocity',
    Default = 50,
    Min = 1,
    Max = 400,
    Rounding = 0,
    Callback = function(v)
        Config.Misc.FlySpeed = v
    end
})

local SpeedGroup = Tabs.Misc:AddRightGroupbox('Speed')

SpeedGroup:AddToggle('SpeedEnabled', {
    Text = 'Enable Speed',
    Default = false,
    Callback = function(v)
        Config.Misc.Speed = v
        ApplySpeed()
    end
})

SpeedGroup:AddSlider('WalkSpeed', {
    Text = 'Walk Speed',
    Default = 16,
    Min = 1,
    Max = 400,
    Rounding = 0,
    Callback = function(v)
        Config.Misc.WalkSpeed = v
        if Config.Misc.Speed then ApplySpeed() end
    end
})

-- Settings
local SettingsTab = Window:AddTab('Settings')
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
ThemeManager:SetFolder('SierraHub')
SaveManager:SetFolder('SierraHub')
SaveManager:BuildConfigSection(SettingsTab)
ThemeManager:ApplyToTab(SettingsTab)

Library:Notify('SIERRA HUB EL CHIRICUAZO loaded!', 4)
