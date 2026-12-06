
--[[
    MAZE TRIALS SUITE V2
    BestoUI Inspired
    LocalScript
    For your own Roblox experience
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Purple = Color3.fromRGB(150, 100, 255)
local Dark = Color3.fromRGB(18, 18, 24)
local RowColor = Color3.fromRGB(30, 30, 39)

local Config = {
    PlayerESP = false,
    MonsterESP = false,
    ExitESP = false,
    ItemESP = false,
    Fullbright = false,
    Tracers = false,
    MaxDistance = 500,
    WalkSpeed = 16,
    JumpPower = 50
}

local Objects = {}
local Connections = {}
local OriginalLighting = {}

for _, property in ipairs({
    "Ambient",
    "OutdoorAmbient",
    "Brightness",
    "ClockTime",
    "FogEnd",
    "GlobalShadows",
    "ColorShift_Top",
    "ColorShift_Bottom"
}) do
    OriginalLighting[property] = Lighting[property]
end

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
    Name = "MazeTrialsSuiteV2",
    ResetOnSpawn = false
})

local Toggle = Create("TextButton", Gui, {
    Size = UDim2.fromOffset(115, 38),
    Position = UDim2.new(0, 20, 0.3, 0),
    BackgroundColor3 = Dark,
    Text = "MAZE SUITE",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    Draggable = true
})

Create("UICorner", Toggle, {
    CornerRadius = UDim.new(0, 9)
})

Create("UIStroke", Toggle, {
    Color = Purple,
    Thickness = 2
})

local Main = Create("Frame", Gui, {
    Size = UDim2.fromOffset(350, 430),
    Position = UDim2.new(0.5, -175, 0.5, -215),
    BackgroundColor3 = Dark,
    Visible = false,
    Active = true,
    Draggable = true
})

Create("UICorner", Main, {
    CornerRadius = UDim.new(0, 12)
})

Create("UIStroke", Main, {
    Color = Purple,
    Thickness = 2
})

Create("TextLabel", Main, {
    Size = UDim2.new(1, 0, 0, 45),
    BackgroundTransparency = 1,
    Text = "MAZE TRIALS SUITE V2",
    TextColor3 = Purple,
    Font = Enum.Font.GothamBlack,
    TextSize = 18
})

local Tabs = Create("Frame", Main, {
    Position = UDim2.fromOffset(10, 48),
    Size = UDim2.new(1, -20, 0, 35),
    BackgroundTransparency = 1
})

local TabLayout = Create("UIListLayout", Tabs, {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 5)
})

local Content = Create("ScrollingFrame", Main, {
    Position = UDim2.fromOffset(10, 92),
    Size = UDim2.new(1, -20, 1, -102),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new()
})

Create("UIListLayout", Content, {
    Padding = UDim.new(0, 7)
})

local function ClearContent()
    for _, obj in ipairs(Content:GetChildren()) do
        if obj:IsA("Frame") or obj:IsA("TextButton") then
            obj:Destroy()
        end
    end
end

-- TOGGLE

local function AddToggle(name, key, callback)
    local row = Create("Frame", Content, {
        Size = UDim2.new(1, -5, 0, 42),
        BackgroundColor3 = RowColor
    })

    Create("UICorner", row, {
        CornerRadius = UDim.new(0, 7)
    })

    Create("TextLabel", row, {
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -75, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    local button = Create("TextButton", row, {
        Position = UDim2.new(1, -57, 0.5, -11),
        Size = UDim2.fromOffset(46, 22),
        BackgroundColor3 = Config[key] and Purple or Color3.fromRGB(50,50,60),
        Text = Config[key] and "ON" or "OFF",
        TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold,
        TextSize = 11
    })

    Create("UICorner", button, {
        CornerRadius = UDim.new(1,0)
    })

    button.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]

        button.Text = Config[key] and "ON" or "OFF"
        button.BackgroundColor3 = Config[key]
            and Purple
            or Color3.fromRGB(50,50,60)

        if callback then
            callback(Config[key])
        end
    end)
end

-- SLIDER

local function AddSlider(name, key, minimum, maximum)
    local row = Create("Frame", Content, {
        Size = UDim2.new(1, -5, 0, 55),
        BackgroundColor3 = RowColor
    })

    Create("UICorner", row, {
        CornerRadius = UDim.new(0, 7)
    })

    local label = Create("TextLabel", row, {
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -15, 0, 25),
        BackgroundTransparency = 1,
        Text = name .. ": " .. Config[key],
        TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    local bar = Create("TextButton", row, {
        Position = UDim2.fromOffset(10, 34),
        Size = UDim2.new(1, -20, 0, 8),
        BackgroundColor3 = Color3.fromRGB(55,55,65),
        Text = "",
        AutoButtonColor = false
    })

    Create("UICorner", bar, {
        CornerRadius = UDim.new(1,0)
    })

    local fill = Create("Frame", bar, {
        Size = UDim2.new(
            (Config[key] - minimum) / (maximum - minimum),
            0, 1, 0
        ),
        BackgroundColor3 = Purple
    })

    Create("UICorner", fill, {
        CornerRadius = UDim.new(1,0)
    })

    local dragging = false

    local function Update(input)
        local percent = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X)
            / bar.AbsoluteSize.X,
            0, 1
        )

        Config[key] = math.floor(
            minimum + percent * (maximum - minimum)
        )

        label.Text = name .. ": " .. Config[key]

        fill.Size = UDim2.new(
            (Config[key] - minimum) / (maximum - minimum),
            0, 1, 0
        )
    end

    bar.MouseButton1Down:Connect(function()
        dragging = true
    end)

    Connections[#Connections + 1] =
        UserInputService.InputChanged:Connect(function(input)
            if dragging and input.UserInputType ==
                Enum.UserInputType.MouseMovement then
                Update(input)
            end
        end)

    Connections[#Connections + 1] =
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType ==
                Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)
end

-- TABS

local function AddTab(name, callback)
    local button = Create("TextButton", Tabs, {
        Size = UDim2.fromOffset(105, 30),
        BackgroundColor3 = RowColor,
        Text = name,
        TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold,
        TextSize = 12
    })

    Create("UICorner", button, {
        CornerRadius = UDim.new(0,6)
    })

    button.MouseButton1Click:Connect(callback)
end

-- MOVEMENT

local function ApplyMovement()
    local character = Player.Character
    local humanoid = character and
        character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        humanoid.WalkSpeed = Config.WalkSpeed
        humanoid.UseJumpPower = true
        humanoid.JumpPower = Config.JumpPower
    end
end

-- LIGHTING

local function SetFullbright(enabled)
    if enabled then
        Lighting.Ambient = Color3.new(1,1,1)
        Lighting.OutdoorAmbient = Color3.new(1,1,1)
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.ColorShift_Top = Color3.new(1,1,1)
        Lighting.ColorShift_Bottom = Color3.new(1,1,1)

        for _, effect in ipairs(Lighting:GetChildren()) do
            if effect:IsA("ColorCorrectionEffect") then
                effect.Enabled = false
            end
        end
    else
        for property, value in pairs(OriginalLighting) do
            Lighting[property] = value
        end
    end
end

-- VISUALS

local function GetRoot(model)
    return model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChildWhichIsA("BasePart")
end

local function RemoveESP(model)
    local data = Objects[model]

    if data then
        for _, object in ipairs(data) do
            if object and object.Parent then
                object:Destroy()
            end
        end

        Objects[model] = nil
    end
end

local function AddESP(model, color, label)
    if Objects[model] or not model.Parent then
        return
    end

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
        Size = UDim2.fromOffset(150,28),
        StudsOffset = Vector3.new(0,3,0),
        AlwaysOnTop = true
    })

    Create("TextLabel", billboard, {
        Size = UDim2.fromScale(1,1),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = color,
        TextStrokeTransparency = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 13
    })

    Objects[model] = {highlight, billboard}
end

local function IsMonster(model)
    local name = model.Name:lower()

    for _, word in ipairs({
        "monster", "enemy", "npc",
        "entity", "creature", "killer", "beast"
    }) do
        if name:find(word, 1, true) then
            return true
        end
    end

    return false
end

local function IsExit(model)
    local name = model.Name:lower()

    return name:find("exit",1,true) ~= nil
        or name:find("escape",1,true) ~= nil
end

local function IsItem(model)
    local name = model.Name:lower()

    return name:find("key",1,true) ~= nil
        or name:find("item",1,true) ~= nil
        or name:find("loot",1,true) ~= nil
end

local function UpdateESP()
    local character = Player.Character
    local myRoot = character and GetRoot(character)

    if not myRoot then return end

    for model in pairs(Objects) do
        if not model.Parent then
            RemoveESP(model)
        end
    end

    for _, model in ipairs(Workspace:GetChildren()) do
        if model:IsA("Model") and model ~= character then
            local root = GetRoot(model)

            if root then
                local distance =
                    (root.Position - myRoot.Position).Magnitude

                local enabled = false
                local color = Color3.new(1,1,1)
                local label = model.Name

                if Players:GetPlayerFromCharacter(model) then
                    enabled = Config.PlayerESP
                    color = Color3.fromRGB(100,200,255)
                    label = "[PLAYER] " .. model.Name

                elseif IsMonster(model) then
                    enabled = Config.MonsterESP
                    color = Color3.fromRGB(255,65,65)
                    label = "[MONSTER] " .. model.Name

                elseif IsExit(model) then
                    enabled = Config.ExitESP
                    color = Color3.fromRGB(50,255,100)
                    label = "[EXIT] " .. model.Name

                elseif IsItem(model) then
                    enabled = Config.ItemESP
                    color = Color3.fromRGB(255,180,50)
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
end

-- VISUAL TAB

local function ShowVisuals()
    ClearContent()

    AddToggle("Player ESP", "PlayerESP")
    AddToggle("Monster ESP", "MonsterESP")
    AddToggle("Exit ESP", "ExitESP")
    AddToggle("Item ESP", "ItemESP")
    AddToggle("Fullbright", "Fullbright", SetFullbright)
    AddToggle("Tracers", "Tracers")

    AddSlider("ESP Distance", "MaxDistance", 50, 1000)
end

-- MOVEMENT TAB

local function ShowMovement()
    ClearContent()

    AddSlider("Walk Speed", "WalkSpeed", 16, 100)
    AddSlider("Jump Power", "JumpPower", 50, 150)

    local apply = Create("TextButton", Content, {
        Size = UDim2.new(1,-5,0,42),
        BackgroundColor3 = Purple,
        Text = "APPLY MOVEMENT",
        TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold,
        TextSize = 13
    })

    Create("UICorner", apply, {
        CornerRadius = UDim.new(0,7)
    })

    apply.MouseButton1Click:Connect(ApplyMovement)
end

-- SETTINGS TAB

local function ShowSettings()
    ClearContent()

    local clear = Create("TextButton", Content, {
        Size = UDim2.new(1,-5,0,42),
        BackgroundColor3 = RowColor,
        Text = "CLEAR ALL ESP",
        TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold,
        TextSize = 13
    })

    Create("UICorner", clear, {
        CornerRadius = UDim.new(0,7)
    })

    clear.MouseButton1Click:Connect(function()
        for model in pairs(Objects) do
            RemoveESP(model)
        end
    end)

    local restore = Create("TextButton", Content, {
        Size = UDim2.new(1,-5,0,42),
        BackgroundColor3 = RowColor,
        Text = "RESTORE LIGHTING",
        TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold,
        TextSize = 13
    })

    Create("UICorner", restore, {
        CornerRadius = UDim.new(0,7)
    })

    restore.MouseButton1Click:Connect(function()
        Config.Fullbright = false
        SetFullbright(false)
    end)
end

AddTab("VISUALS", ShowVisuals)
AddTab("MOVEMENT", ShowMovement)
AddTab("SETTINGS", ShowSettings)

Toggle.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

-- INITIALIZE

ShowVisuals()

Player.CharacterAdded:Connect(function()
    task.wait(0.5)
    ApplyMovement()
end)

-- PERFORMANCE UPDATE

local elapsed = 0

Connections[#Connections + 1] =
    RunService.Heartbeat:Connect(function(dt)
        elapsed += dt

        if elapsed >= 1.5 then
            elapsed = 0
            UpdateESP()
        end
    end)

-- CLEANUP

Gui.Destroying:Connect(function()
    for model in pairs(Objects) do
        RemoveESP(model)
    end

    for _, connection in ipairs(Connections) do
        connection:Disconnect()
    end

    SetFullbright(false)
end)
