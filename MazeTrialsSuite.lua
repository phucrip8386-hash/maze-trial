
--[[
    MAZE TRIALS SUITE
    BestoUI-inspired interface
    LocalScript - Roblox Studio
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Config = {
    PlayerESP = false,
    MonsterESP = false,
    ExitESP = false,
    ItemESP = false,
    Fullbright = false,
    Tracers = false,
    MaxDistance = 500
}

local Purple = Color3.fromRGB(150, 100, 255)
local Objects = {}
local OriginalLighting = {
    Ambient = Lighting.Ambient,
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd
}

local function Create(class, parent, props)
    local obj = Instance.new(class)
    for key, value in pairs(props or {}) do
        obj[key] = value
    end
    obj.Parent = parent
    return obj
end

-- GUI
local Gui = Create("ScreenGui", PlayerGui, {
    Name = "MazeTrialsSuite",
    ResetOnSpawn = false
})

local Toggle = Create("TextButton", Gui, {
    Size = UDim2.fromOffset(110, 38),
    Position = UDim2.new(0, 20, 0.3, 0),
    BackgroundColor3 = Color3.fromRGB(25, 25, 32),
    Text = "MAZE SUITE",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    Draggable = true
})
Create("UICorner", Toggle, {CornerRadius = UDim.new(0, 9)})
Create("UIStroke", Toggle, {Color = Purple, Thickness = 2})

local Main = Create("Frame", Gui, {
    Size = UDim2.fromOffset(340, 390),
    Position = UDim2.new(0.5, -170, 0.5, -195),
    BackgroundColor3 = Color3.fromRGB(18, 18, 24),
    Visible = false,
    Active = true,
    Draggable = true
})
Create("UICorner", Main, {CornerRadius = UDim.new(0, 12)})
Create("UIStroke", Main, {Color = Purple, Thickness = 2})

Create("TextLabel", Main, {
    Size = UDim2.new(1, 0, 0, 45),
    BackgroundTransparency = 1,
    Text = "MAZE TRIALS SUITE",
    TextColor3 = Purple,
    Font = Enum.Font.GothamBlack,
    TextSize = 18
})

local Tabs = Create("Frame", Main, {
    Position = UDim2.fromOffset(10, 48),
    Size = UDim2.new(1, -20, 0, 35),
    BackgroundTransparency = 1
})

local Content = Create("ScrollingFrame", Main, {
    Position = UDim2.fromOffset(10, 92),
    Size = UDim2.new(1, -20, 1, -102),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    AutomaticCanvasSize = Enum.AutomaticSize.Y
})

local Layout = Create("UIListLayout", Content, {
    Padding = UDim.new(0, 7)
})

local function ClearContent()
    for _, v in ipairs(Content:GetChildren()) do
        if v:IsA("Frame") or v:IsA("TextButton") then
            v:Destroy()
        end
    end
end

local function AddToggle(name, key)
    local row = Create("Frame", Content, {
        Size = UDim2.new(1, -5, 0, 42),
        BackgroundColor3 = Color3.fromRGB(30, 30, 39)
    })
    Create("UICorner", row, {CornerRadius = UDim.new(0, 7)})

    Create("TextLabel", row, {
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -75, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    local button = Create("TextButton", row, {
        Position = UDim2.new(1, -57, 0.5, -11),
        Size = UDim2.fromOffset(46, 22),
        BackgroundColor3 = Color3.fromRGB(50, 50, 60),
        Text = Config[key] and "ON" or "OFF",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 11
    })
    Create("UICorner", button, {CornerRadius = UDim.new(1, 0)})

    button.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        button.Text = Config[key] and "ON" or "OFF"
        button.BackgroundColor3 = Config[key]
            and Purple
            or Color3.fromRGB(50, 50, 60)
    end)
end

local function AddSlider(name, key, minimum, maximum)
    local row = Create("Frame", Content, {
        Size = UDim2.new(1, -5, 0, 48),
        BackgroundColor3 = Color3.fromRGB(30, 30, 39)
    })
    Create("UICorner", row, {CornerRadius = UDim.new(0, 7)})

    local label = Create("TextLabel", row, {
        Size = UDim2.new(1, -15, 0, 23),
        Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1,
        Text = name .. ": " .. Config[key],
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    local bar = Create("Frame", row, {
        Position = UDim2.fromOffset(10, 29),
        Size = UDim2.new(1, -20, 0, 7),
        BackgroundColor3 = Color3.fromRGB(55, 55, 65)
    })
    Create("UICorner", bar, {CornerRadius = UDim.new(1, 0)})

    local fill = Create("Frame", bar, {
        Size = UDim2.new(Config[key] / maximum, 0, 1, 0),
        BackgroundColor3 = Purple
    })
    Create("UICorner", fill, {CornerRadius = UDim.new(1, 0)})

    local dragging = false

    local function Update(input)
        local percent = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,
            0, 1
        )
        Config[key] = math.floor(minimum + percent * (maximum - minimum))
        label.Text = name .. ": " .. Config[key]
        fill.Size = UDim2.new(
            (Config[key] - minimum) / (maximum - minimum), 0, 1, 0
        )
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            Update(input)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            Update(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

local function AddTab(name, callback)
    local button = Create("TextButton", Tabs, {
        Size = UDim2.fromOffset(100, 30),
        BackgroundColor3 = Color3.fromRGB(35, 35, 45),
        Text = name,
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 12
    })
    Create("UICorner", button, {CornerRadius = UDim.new(0, 6)})
    button.MouseButton1Click:Connect(callback)
end

local function ShowVisuals()
    ClearContent()
    AddToggle("Player ESP", "PlayerESP")
    AddToggle("Monster / NPC ESP", "MonsterESP")
    AddToggle("Exit ESP", "ExitESP")
    AddToggle("Item ESP", "ItemESP")
    AddToggle("Fullbright", "Fullbright")
    AddToggle("Tracers", "Tracers")
    AddSlider("ESP Distance", "MaxDistance", 50, 1000)
end

local function ShowSettings()
    ClearContent()

    local row = Create("TextButton", Content, {
        Size = UDim2.new(1, -5, 0, 42),
        BackgroundColor3 = Color3.fromRGB(40, 40, 50),
        Text = "Clear All ESP",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 13
    })
    Create("UICorner", row, {CornerRadius = UDim.new(0, 7)})

    row.MouseButton1Click:Connect(function()
        for _, object in pairs(Objects) do
            if object then object:Destroy() end
        end
        table.clear(Objects)
    end)
end

AddTab("VISUALS", ShowVisuals)
AddTab("SETTINGS", ShowSettings)

Toggle.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

ShowVisuals()

-- ESP
local function GetRoot(model)
    return model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChildWhichIsA("BasePart")
end

local function AddESP(model, color, label)
    if not model or not model.Parent then return end
    if Objects[model] then return end

    local root = GetRoot(model)
    if not root then return end

    local highlight = Create("Highlight", model, {
        FillColor = color,
        OutlineColor = color,
        FillTransparency = 0.65,
        OutlineTransparency = 0
    })

    local billboard = Create("BillboardGui", model, {
        Adornee = root,
        Size = UDim2.fromOffset(150, 28),
        StudsOffset = Vector3.new(0, 3, 0),
        AlwaysOnTop = true
    })

    Create("TextLabel", billboard, {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = color,
        TextStrokeTransparency = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 13
    })

    Objects[model] = {highlight, billboard}
end

local function RemoveESP(model)
    local objects = Objects[model]
    if objects then
        for _, object in ipairs(objects) do
            object:Destroy()
        end
        Objects[model] = nil
    end
end

local function IsMonster(model)
    local name = model.Name:lower()
    local keywords = {
        "monster", "enemy", "npc", "entity",
        "creature", "killer", "beast"
    }

    for _, word in ipairs(keywords) do
        if name:find(word) then
            return true
        end
    end

    return false
end

local function IsExit(model)
    local name = model.Name:lower()
    return name:find("exit") ~= nil
        or name:find("escape") ~= nil
end

local function IsItem(model)
    local name = model.Name:lower()
    return name:find("key") ~= nil
        or name:find("item") ~= nil
        or name:find("loot") ~= nil
end

local function UpdateESP()
    local character = Player.Character
    local myRoot = character and GetRoot(character)
    if not myRoot then return end

    for _, model in ipairs(Workspace:GetDescendants()) do
        if model:IsA("Model") and model ~= character then
            local root = GetRoot(model)
            if root then
                local distance = (root.Position - myRoot.Position).Magnitude
                local enabled = false
                local color = Color3.new(1, 1, 1)
                local label = model.Name

                if Players:GetPlayerFromCharacter(model) then
                    enabled = Config.PlayerESP
                    color = Color3.fromRGB(100, 200, 255)
                    label = "[PLAYER] " .. model.Name
                elseif IsMonster(model) then
                    enabled = Config.MonsterESP
                    color = Color3.fromRGB(255, 65, 65)
                    label = "[MONSTER] " .. model.Name
                elseif IsExit(model) then
                    enabled = Config.ExitESP
                    color = Color3.fromRGB(50, 255, 100)
                    label = "[EXIT] " .. model.Name
                elseif IsItem(model) then
                    enabled = Config.ItemESP
                    color = Color3.fromRGB(255, 180, 50)
                    label = "[ITEM] " .. model.Name
                end

                if enabled and distance <= Config.MaxDistance then
                    AddESP(model, color, label)
                else
                    RemoveESP(model)
                end
            end
        end
    end

    for model in pairs(Objects) do
        if not model.Parent then
            RemoveESP(model)
        end
    end
end

local elapsed = 0

RunService.Heartbeat:Connect(function(dt)
    elapsed += dt

    if elapsed >= 1 then
        elapsed = 0
        UpdateESP()
    end

    if Config.Fullbright then
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
    else
        Lighting.Ambient = OriginalLighting.Ambient
        Lighting.Brightness = OriginalLighting.Brightness
        Lighting.ClockTime = OriginalLighting.ClockTime
        Lighting.FogEnd = OriginalLighting.FogEnd
    end
end)

Gui.Destroying:Connect(function()
    for _, objects in pairs(Objects) do
        for _, object in ipairs(objects) do
            object:Destroy()
        end
    end

    Lighting.Ambient = OriginalLighting.Ambient
    Lighting.Brightness = OriginalLighting.Brightness
    Lighting.ClockTime = OriginalLighting.ClockTime
    Lighting.FogEnd = OriginalLighting.FogEnd
end)
