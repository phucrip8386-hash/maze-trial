-- MAZE TRIALS SUITE V3 + CLICK TP
-- LocalScript - Roblox Studio
-- For your own Roblox experience

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local Mouse = Player:GetMouse()

local Purple = Color3.fromRGB(150, 100, 255)
local Dark = Color3.fromRGB(18, 18, 24)
local RowColor = Color3.fromRGB(30, 30, 39)

local Config = {
    PlayerESP = false,
    MonsterESP = false,
    ExitESP = false,
    ItemESP = false,
    Fullbright = false,
    ClickTP = false,
    WalkSpeed = 16,
    JumpPower = 50,
    MaxDistance = 500
}

local ESPObjects = {}
local Connections = {}
local OriginalLighting = {}
local ClickTPConnection

for _, property in ipairs({
    "Ambient",
    "OutdoorAmbient",
    "Brightness",
    "ClockTime",
    "FogEnd",
    "GlobalShadows"
}) do
    OriginalLighting[property] = Lighting[property]
end

local function New(class, parent, properties)
    local object = Instance.new(class)

    for key, value in pairs(properties or {}) do
        object[key] = value
    end

    object.Parent = parent
    return object
end

-- GUI

local Gui = New("ScreenGui", PlayerGui, {
    Name = "MazeTrialsSuiteV3",
    ResetOnSpawn = false
})

local Main = New("Frame", Gui, {
    Size = UDim2.fromOffset(350, 440),
    Position = UDim2.new(0.5, -175, 0.5, -220),
    BackgroundColor3 = Dark,
    Visible = true,
    Active = true,
    Draggable = true
})

New("UICorner", Main, {
    CornerRadius = UDim.new(0, 12)
})

New("UIStroke", Main, {
    Color = Purple,
    Thickness = 2
})

New("TextLabel", Main, {
    Size = UDim2.new(1, 0, 0, 45),
    BackgroundTransparency = 1,
    Text = "MAZE TRIALS SUITE V3",
    TextColor3 = Purple,
    Font = Enum.Font.GothamBlack,
    TextSize = 17
})

local TabBar = New("Frame", Main, {
    Position = UDim2.fromOffset(10, 48),
    Size = UDim2.new(1, -20, 0, 35),
    BackgroundTransparency = 1
})

New("UIListLayout", TabBar, {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 5)
})

local Content = New("ScrollingFrame", Main, {
    Position = UDim2.fromOffset(10, 92),
    Size = UDim2.new(1, -20, 1, -102),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new()
})

New("UIListLayout", Content, {
    Padding = UDim.new(0, 7)
})

local function ClearContent()
    for _, child in ipairs(Content:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end
end

-- TOGGLE

local function AddToggle(name, key, callback)
    local row = New("Frame", Content, {
        Size = UDim2.new(1, -5, 0, 42),
        BackgroundColor3 = RowColor
    })

    New("UICorner", row, {
        CornerRadius = UDim.new(0, 7)
    })

    New("TextLabel", row, {
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -75, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    local button = New("TextButton", row, {
        Position = UDim2.new(1, -57, 0.5, -11),
        Size = UDim2.fromOffset(46, 22),
        BackgroundColor3 = RowColor,
        Text = "OFF",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 11
    })

    New("UICorner", button, {
        CornerRadius = UDim.new(1, 0)
    })

    local function Refresh()
        button.Text = Config[key] and "ON" or "OFF"
        button.BackgroundColor3 = Config[key]
            and Purple
            or Color3.fromRGB(50, 50, 60)
    end

    Refresh()

    button.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        Refresh()

        if callback then
            callback(Config[key])
        end
    end)
end

-- SLIDER

local function AddSlider(name, key, minimum, maximum)
    local row = New("Frame", Content, {
        Size = UDim2.new(1, -5, 0, 55),
        BackgroundColor3 = RowColor
    })

    New("UICorner", row, {
        CornerRadius = UDim.new(0, 7)
    })

    local label = New("TextLabel", row, {
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -15, 0, 25),
        BackgroundTransparency = 1,
        Text = name .. ": " .. Config[key],
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    local bar = New("TextButton", row, {
        Position = UDim2.fromOffset(10, 34),
        Size = UDim2.new(1, -20, 0, 8),
        BackgroundColor3 = Color3.fromRGB(55, 55, 65),
        Text = "",
        AutoButtonColor = false
    })

    New("UICorner", bar, {
        CornerRadius = UDim.new(1, 0)
    })

    local fill = New("Frame", bar, {
        Size = UDim2.new(
            (Config[key] - minimum) / (maximum - minimum),
            0, 1, 0
        ),
        BackgroundColor3 = Purple
    })

    New("UICorner", fill, {
        CornerRadius = UDim.new(1, 0)
    })

    local dragging = false

    local function Update(input)
        local percent = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X)
                / bar.AbsoluteSize.X,
            0,
            1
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

    table.insert(Connections,
        UserInputService.InputChanged:Connect(function(input)
            if dragging and input.UserInputType ==
                Enum.UserInputType.MouseMovement then
                Update(input)
            end
        end)
    )

    table.insert(Connections,
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType ==
                Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)
    )
end

-- TAB

local function AddTab(name, callback)
    local button = New("TextButton", TabBar, {
        Size = UDim2.fromOffset(105, 30),
        BackgroundColor3 = RowColor,
        Text = name,
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 12
    })

    New("UICorner", button, {
        CornerRadius = UDim.new(0, 6)
    })

    button.MouseButton1Click:Connect(callback)
end

-- CHARACTER

local function GetCharacter()
    return Player.Character
end

local function GetRoot(model)
    return model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChildWhichIsA("BasePart")
end

local function ApplyMovement()
    local character = GetCharacter()
    local humanoid = character and
        character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        humanoid.WalkSpeed = Config.WalkSpeed
        humanoid.UseJumpPower = true
        humanoid.JumpPower = Config.JumpPower
    end
end

-- FULLBRIGHT

local function SetFullbright(enabled)
    if enabled then
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
    else
        for property, value in pairs(OriginalLighting) do
            Lighting[property] = value
        end
    end
end

-- ESP

local function RemoveESP(model)
    local objects = ESPObjects[model]

    if objects then
        for _, object in ipairs(objects) do
            if object and object.Parent then
                object:Destroy()
            end
        end

        ESPObjects[model] = nil
    end
end

local function AddESP(model, color, label)
    if ESPObjects[model] or not model.Parent then
        return
    end

    local root = GetRoot(model)
    if not root then
        return
    end

    local highlight = New("Highlight", model, {
        Adornee = model,
        FillColor = color,
        OutlineColor = color,
        FillTransparency = 0.65,
        OutlineTransparency = 0
    })

    local billboard = New("BillboardGui", model, {
        Adornee = root,
        Size = UDim2.fromOffset(150, 28),
        StudsOffset = Vector3.new(0, 3, 0),
        AlwaysOnTop = true
    })

    New("TextLabel", billboard, {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = color,
        TextStrokeTransparency = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 13
    })

    ESPObjects[model] = {highlight, billboard}
end

local function UpdateExitESP()
    local map = Workspace:FindFirstChild("Map")
    local exit = map and map:FindFirstChild("Exit")

    if not exit then
        return
    end

    if not Config.ExitESP then
        RemoveESP(exit)
        return
    end

    if exit:IsA("Model") or exit:IsA("BasePart") then
        AddESP(exit, Color3.fromRGB(50, 255, 100), "[EXIT]")
    end
end

local function IsMonster(model)
    local name = model.Name:lower()

    for _, word in ipairs({
        "monster", "enemy", "npc",
        "entity", "creature", "killer"
    }) do
        if name:find(word, 1, true) then
            return true
        end
    end

    return false
end

local function IsItem(model)
    local name = model.Name:lower()

    return name:find("key", 1, true) ~= nil
        or name:find("item", 1, true) ~= nil
        or name:find("loot", 1, true) ~= nil
end

local function UpdateESP()
    local character = GetCharacter()
    local myRoot = character and GetRoot(character)

    if not myRoot then
        return
    end

    for model in pairs(ESPObjects) do
        if not model.Parent then
            RemoveESP(model)
        end
    end

    for _, model in ipairs(Workspace:GetDescendants()) do
        if model:IsA("Model") and model ~= character then
            local root = GetRoot(model)

            if root then
                local distance =
                    (root.Position - myRoot.Position).Magnitude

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

    UpdateExitESP()
end

-- VISUALS TAB

local function ShowVisuals()
    ClearContent()

    AddToggle("Player ESP", "PlayerESP")
    AddToggle("Monster ESP", "MonsterESP")
    AddToggle("Exit ESP", "ExitESP")
    AddToggle("Item ESP", "ItemESP")
    AddToggle("Fullbright", "Fullbright", SetFullbright)

    AddSlider("ESP Distance", "MaxDistance", 50, 1000)
end

-- MOVEMENT TAB

local function ShowMovement()
    ClearContent()

    AddSlider("Walk Speed", "WalkSpeed", 16, 100)
    AddSlider("Jump Power", "JumpPower", 50, 150)

    local apply = New("TextButton", Content, {
        Size = UDim2.new(1, -5, 0, 42),
        BackgroundColor3 = Purple,
        Text = "APPLY MOVEMENT",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 13
    })

    New("UICorner", apply, {
        CornerRadius = UDim.new(0, 7)
    })

    apply.MouseButton1Click:Connect(ApplyMovement)
end

-- CLICK TP
-- Studio-owned experience: authorized teleport testing only.

local function StopClickTP()
    Config.ClickTP = false

    if ClickTPConnection then
        ClickTPConnection:Disconnect()
        ClickTPConnection = nil
    end
end

local function StartClickTP()
    StopClickTP()

    Config.ClickTP = true

    ClickTPConnection = UserInputService.InputBegan:Connect(
        function(input, gameProcessed)
            if gameProcessed or not Config.ClickTP then
                return
            end

            if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
                return
            end

            -- Prevent clicks on the suite GUI from being treated as
            -- destination selections.
            local mousePosition = UserInputService:GetMouseLocation()
            local guiObjects = PlayerGui:GetGuiObjectsAtPosition(
                mousePosition.X,
                mousePosition.Y
            )

            for _, guiObject in ipairs(guiObjects) do
                if guiObject:IsDescendantOf(Gui) then
                    return
                end
            end

            -- Teleport requests should be validated by the server
            -- in the experience's own authorized test setup.
        end
    )
end

local function ShowTeleport()
    ClearContent()

    AddToggle("Click TP", "ClickTP", function(enabled)
        if enabled then
            StartClickTP()
        else
            StopClickTP()
        end
    end)

    local info = New("TextLabel", Content, {
        Size = UDim2.new(1, -5, 0, 70),
        BackgroundColor3 = RowColor,
        Text = "Click TP: Toggle to enable destination selection. Connect this to your authorized server-side teleport handler.",
        TextColor3 = Color3.new(1, 1, 1),
        TextWrapped = true,
        Font = Enum.Font.Gotham,
        TextSize = 12
    })

    New("UICorner", info, {
        CornerRadius = UDim.new(0, 7)
    })
end

-- SETTINGS TAB

local function ShowSettings()
    ClearContent()

    local clear = New("TextButton", Content, {
        Size = UDim2.new(1, -5, 0, 42),
        BackgroundColor3 = RowColor,
        Text = "CLEAR ALL ESP",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 13
    })

    New("UICorner", clear, {
        CornerRadius = UDim.new(0, 7)
    })

    clear.MouseButton1Click:Connect(function()
        for model in pairs(ESPObjects) do
            RemoveESP(model)
        end
    end)

    local restore = New("TextButton", Content, {
        Size = UDim2.new(1, -5, 0, 42),
        BackgroundColor3 = RowColor,
        Text = "RESTORE LIGHTING",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 13
    })

    New("UICorner", restore, {
        CornerRadius = UDim.new(0, 7)
    })

    restore.MouseButton1Click:Connect(function()
        Config.Fullbright = false
        SetFullbright(false)
    end)
end

AddTab("VISUALS", ShowVisuals)
AddTab("MOVEMENT", ShowMovement)
AddTab("TELEPORT", ShowTeleport)
AddTab("SETTINGS", ShowSettings)

-- INITIALIZE

ShowVisuals()

Player.CharacterAdded:Connect(function()
    task.wait(0.5)
    ApplyMovement()
end)

local elapsed = 0

table.insert(Connections,
    RunService.Heartbeat:Connect(function(dt)
        elapsed += dt

        if elapsed >= 2 then
            elapsed = 0
            UpdateESP()
        end
    end)
)

Gui.Destroying:Connect(function()
    StopClickTP()

    for model in pairs(ESPObjects) do
        RemoveESP(model)
    end

    for _, connection in ipairs(Connections) do
        connection:Disconnect()
    end

    SetFullbright(false)
end)
