local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- Rename Rayfield watermark
task.spawn(function()
    while true do
        for _,v in pairs(game.CoreGui:GetDescendants()) do
            if v:IsA("TextLabel") and v.Text == "Rayfield" then
                v.Text = "Venom"
            end
        end
        task.wait(1)
    end
end)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- SETTINGS
local AimbotEnabled = false
local TeamCheck = true
local ShowFOV = true
local FOV = 150
local TargetPart = "Head"

local ESPEnabled = false
local DistanceESPEnabled = true
local TracerESPEnabled = false
local HeadDotESPEnabled = false
local RainbowESP = false

local WalkSpeed = 16
local JumpPower = 50

local ESPColor = Color3.fromRGB(255,0,100)

-- FOV
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 2
FOVCircle.NumSides = 80
FOVCircle.Radius = FOV
FOVCircle.Filled = false
FOVCircle.Transparency = 0.8

-- RAINBOW
local hue = 0
local function Rainbow()
    hue = (hue + 0.004) % 1
    return Color3.fromHSV(hue,1,1)
end

-- VISIBILITY CHECK (ANTI WALL AIMBOT)
local function IsVisible(part)

    local origin = Camera.CFrame.Position
    local direction = (part.Position - origin)

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character}

    local result = workspace:Raycast(origin,direction,params)

    if result and result.Instance then
        return result.Instance:IsDescendantOf(part.Parent)
    end

    return false

end

-- AIMBOT TARGET
local function GetClosest()

    local closest
    local dist = FOV

    local mousePos = Vector2.new(Mouse.X,Mouse.Y+36)

    for _,p in pairs(Players:GetPlayers()) do

        if p==LocalPlayer then continue end
        if not p.Character then continue end

        local hum = p.Character:FindFirstChild("Humanoid")
        if not hum or hum.Health<=0 then continue end

        if TeamCheck and p.Team==LocalPlayer.Team then continue end

        local part = p.Character:FindFirstChild(TargetPart)
        if not part then continue end

        if not IsVisible(part) then continue end

        local pos,onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then continue end

        local mag = (Vector2.new(pos.X,pos.Y)-mousePos).Magnitude

        if mag < dist then
            closest = part
            dist = mag
        end

    end

    return closest

end

-- AIMBOT LOOP
RunService.RenderStepped:Connect(function()

    FOVCircle.Position = Vector2.new(Mouse.X,Mouse.Y+36)
    FOVCircle.Radius = FOV
    FOVCircle.Visible = ShowFOV

    if AimbotEnabled then
        local t = GetClosest()
        if t then
            Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position,t.Position)
        end
    end

end)

-- PLAYER MODS LOOP
RunService.Heartbeat:Connect(function()

    local char = LocalPlayer.Character
    if not char then return end

    local hum = char:FindFirstChild("Humanoid")

    if hum then
        hum.WalkSpeed = WalkSpeed
        hum.JumpPower = JumpPower
    end

end)

-- ESP STORAGE
local ESP = {}

local function CreateESP(player)

    if ESP[player] then return end

    local box = Drawing.new("Square")
    box.Thickness = 2
    box.Filled = false

    local name = Drawing.new("Text")
    name.Size = 13
    name.Center = true
    name.Outline = true

    local tracer = Drawing.new("Line")
    tracer.Thickness = 2

    local headDot = Drawing.new("Circle")
    headDot.Radius = 4
    headDot.Filled = true

    ESP[player] = {
        box = box,
        name = name,
        tracer = tracer,
        headDot = headDot
    }

end

for _,p in pairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then
        CreateESP(p)
    end
end

Players.PlayerAdded:Connect(function(p)
    if p ~= LocalPlayer then
        CreateESP(p)
    end
end)

Players.PlayerRemoving:Connect(function(p)

    if ESP[p] then
        for _,obj in pairs(ESP[p]) do
            obj:Remove()
        end
        ESP[p] = nil
    end

end)

-- ESP LOOP
RunService.RenderStepped:Connect(function()

    local color = RainbowESP and Rainbow() or ESPColor

    for player,data in pairs(ESP) do

        local box = data.box
        local name = data.name
        local tracer = data.tracer
        local headDot = data.headDot

        local char = player.Character
        local hum = char and char:FindFirstChild("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")

        if not char or not hum or hum.Health <= 0 or not root or not head then
            box.Visible = false
            name.Visible = false
            tracer.Visible = false
            headDot.Visible = false
            continue
        end

        if TeamCheck and player.Team == LocalPlayer.Team then
            box.Visible = false
            name.Visible = false
            tracer.Visible = false
            headDot.Visible = false
            continue
        end

        local rootPos, visible = Camera:WorldToViewportPoint(root.Position)
        local headPos,_ = Camera:WorldToViewportPoint(head.Position)

        if not visible then
            box.Visible = false
            name.Visible = false
            tracer.Visible = false
            headDot.Visible = false
            continue
        end

        local height = math.abs(rootPos.Y - headPos.Y) * 1.5
        local width = height / 2

        -- BOX
        box.Size = Vector2.new(width,height)
        box.Position = Vector2.new(rootPos.X - width/2, headPos.Y)
        box.Color = color
        box.Visible = ESPEnabled

        -- NAME + DISTANCE
        if DistanceESPEnabled then
            local dist = math.floor((LocalPlayer.Character.HumanoidRootPart.Position - root.Position).Magnitude)
            name.Text = player.Name.." ["..dist.."m]"
        else
            name.Text = player.Name
        end

        name.Position = Vector2.new(rootPos.X, headPos.Y - 15)
        name.Color = color
        name.Visible = ESPEnabled

        -- TRACER
        tracer.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
        tracer.To = Vector2.new(rootPos.X, rootPos.Y)
        tracer.Color = color
        tracer.Visible = TracerESPEnabled

        -- HEAD DOT
        headDot.Position = Vector2.new(headPos.X, headPos.Y)
        headDot.Color = color
        headDot.Visible = HeadDotESPEnabled

    end

end)

-- UI
local Window = Rayfield:CreateWindow({
Name = "Venom",
LoadingTitle = "Venom",
LoadingSubtitle = "",
ConfigurationSaving = {Enabled = false}
})

local combat = Window:CreateTab("Combat")

combat:CreateToggle({
Name="Aimbot Lock",
CurrentValue=false,
Callback=function(v)
AimbotEnabled=v
end
})

combat:CreateSlider({
Name="FOV",
Range={50,500},
Increment=10,
CurrentValue=150,
Callback=function(v)
FOV=v
end
})

combat:CreateDropdown({
Name="Target",
Options={"Head","HumanoidRootPart"},
CurrentOption="Head",
Callback=function(v)
TargetPart=v
end
})

combat:CreateToggle({
Name="Show FOV",
CurrentValue=true,
Callback=function(v)
ShowFOV=v
end
})

combat:CreateToggle({
Name="Team Check",
CurrentValue=true,
Callback=function(v)
TeamCheck=v
end
})

local playerTab = Window:CreateTab("Player")

playerTab:CreateSlider({
Name="Speed",
Range={16,200},
Increment=2,
CurrentValue=16,
Callback=function(v)
WalkSpeed = v
end
})

playerTab:CreateSlider({
Name="Jump Power",
Range={50,200},
Increment=5,
CurrentValue=50,
Callback=function(v)
JumpPower = v
end
})

local espTab = Window:CreateTab("ESP")

espTab:CreateToggle({
Name="Box ESP",
CurrentValue=false,
Callback=function(v)
ESPEnabled=v
end
})

espTab:CreateToggle({
Name="Distance ESP",
CurrentValue=true,
Callback=function(v)
DistanceESPEnabled=v
end
})

espTab:CreateToggle({
Name="Tracer ESP",
CurrentValue=false,
Callback=function(v)
TracerESPEnabled=v
end
})

espTab:CreateToggle({
Name="Head Dot ESP",
CurrentValue=false,
Callback=function(v)
HeadDotESPEnabled=v
end
})

espTab:CreateToggle({
Name="Rainbow ESP",
CurrentValue=false,
Callback=function(v)
RainbowESP=v
end
})

espTab:CreateColorPicker({
Name="ESP Color",
Color=Color3.fromRGB(255,0,100),
Callback=function(v)
ESPColor=v
end
})

Rayfield:Notify({
Title="Venom Loaded",
Content="Wall check aimbot + speed & jump sliders added",
Duration=6
})
