if game:GetService("CoreGui"):FindFirstChild("TsumCleanGui") then
    game:GetService("CoreGui").TsumCleanGui:Destroy()
end

local Gui = Instance.new("ScreenGui", game:GetService("CoreGui"))
Gui.Name = "TsumCleanGui"
Gui.ResetOnSpawn = false

-- Главная панель
local Frame = Instance.new("Frame", Gui)
Frame.Size = UDim2.new(0, 230, 0, 265)
Frame.Position = UDim2.new(0, 15, 0, 15)
Frame.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
Frame.BackgroundTransparency = 0.25
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Frame.ClipsDescendants = true

local Corner = Instance.new("UICorner", Frame)
Corner.CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke", Frame)
Stroke.Color = Color3.fromRGB(70, 60, 105)
Stroke.Thickness = 1.5
Stroke.Transparency = 0.4

local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.new(1, -40, 0, 35)
Title.BackgroundTransparency = 1
Title.Text = "   PHANTOM ESP"
Title.TextColor3 = Color3.fromRGB(190, 180, 230)
Title.Font = Enum.Font.Code
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left

local ESP_Cache = {}
local Config = { Master = true, Legendary = true, Epic = true, Rare = true, Common = true, Outlines = true }

-- Проверка редкости шмотки
local function getRarityInfo(obj)
    local content = string.lower(obj.Name)
    local displayName = obj.Name

    local attrs = obj:GetAttributes()
    for key, value in pairs(attrs) do
        if type(value) == "string" then
            content = content .. " " .. string.lower(value)
            if string.find(key:lower(), "name") or string.find(key:lower(), "title") then displayName = value end
        end
    end

    for _, child in pairs(obj:GetDescendants()) do
        if child:IsA("ProximityPrompt") then
            content = content .. " " .. string.lower(child.ObjectText) .. " " .. string.lower(child.ActionText)
            if child.ObjectText ~= "" then displayName = child.ObjectText end
        elseif child:IsA("TextLabel") then
            content = content .. " " .. string.lower(child.Text)
        elseif child:IsA("StringValue") or child:IsA("ValueBase") then
            content = content .. " " .. string.lower(tostring(child.Value))
            if child.Name:lower():find("name") then displayName = tostring(child.Value) end
        end
    end
    
    if obj.Parent then content = content .. " " .. string.lower(obj.Parent.Name) end

    if string.find(content, "legend") or string.find(content, "легенд") then return "Legendary", Color3.fromRGB(255, 180, 0), "[LEGENDARY]", displayName end
    if string.find(content, "epic") or string.find(content, "эпик") then return "Epic", Color3.fromRGB(160, 50, 255), "[EPIC]", displayName end
    if string.find(content, "rare") or string.find(content, "редк") then return "Rare", Color3.fromRGB(0, 160, 255), "[RARE]", displayName end
    if string.find(content, "common") or string.find(content, "обыч") then return "Common", Color3.fromRGB(180, 190, 200), "[COMMON]", displayName end
    
    return nil
end

local function applyESP(obj)
    if ESP_Cache[obj] then return end
    
    local rarity, color, prefix, cleanName = getRarityInfo(obj)
    if not rarity then return end
    
    local targetPart = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
    if not targetPart and obj.Parent and obj.Parent:IsA("BasePart") then targetPart = obj.Parent end
    if not targetPart then return end

    local bGui = Instance.new("BillboardGui", targetPart)
    bGui.AlwaysOnTop = true
    bGui.Size = UDim2.new(0, 200, 0, 50)
    bGui.StudsOffset = Vector3.new(0, 3, 0)
    bGui.MaxDistance = math.huge
    
    local txt = Instance.new("TextLabel", bGui)
    txt.Size = UDim2.new(1, 0, 1, 0)
    txt.BackgroundTransparency = 1
    txt.Text = prefix .. "\n" .. cleanName 
    txt.TextColor3 = color
    txt.TextStrokeTransparency = 0.3
    txt.TextStrokeColor3 = Color3.fromRGB(5, 5, 10)
    txt.Font = Enum.Font.Code
    txt.TextSize = 14
    
    local modelToHighlight = obj:IsA("Model") and obj or obj.Parent
    local hl = Instance.new("Highlight", modelToHighlight)
    hl.FillColor = color
    hl.OutlineColor = color
    hl.FillTransparency = 0.75
    hl.OutlineTransparency = 0.2
    
    ESP_Cache[obj] = {Gui = bGui, Hl = hl, Rarity = rarity}
    
    bGui.Enabled = (Config.Master and Config[rarity])
    hl.Enabled = (Config.Master and Config[rarity] and Config.Outlines)
end

-- Интерфейс кнопок
local ButtonContainer = Instance.new("Frame", Frame)
ButtonContainer.Size = UDim2.new(1, 0, 1, -35)
ButtonContainer.Position = UDim2.new(0, 0, 0, 35)
ButtonContainer.BackgroundTransparency = 1
ButtonContainer.ClipsDescendants = true

local buttonY = 8
local function createToggle(name, configKey, activeGlowColor)
    local btn = Instance.new("TextButton", ButtonContainer)
    btn.Size = UDim2.new(0, 210, 0, 30)
    btn.Position = UDim2.new(0, 10, 0, buttonY)
    btn.BackgroundColor3 = activeGlowColor
    btn.BackgroundTransparency = 0.5
    btn.Text = name .. " [ON]"
    
    local btnCorner = Instance.new("UICorner", btn)
    btnCorner.CornerRadius = UDim.new(0, 8)
    local bStroke = Instance.new("UIStroke", btn)
    bStroke.Color = activeGlowColor
    bStroke.Thickness = 1.2
    btn.TextColor3 = Color3.fromRGB(240, 240, 250)
    btn.Font = Enum.Font.Code
    btn.TextSize = 12

    btn.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        if Config[configKey] then
            btn.BackgroundColor3 = activeGlowColor
            btn.BackgroundTransparency = 0.5
            btn.Text = name .. " [ON]"
            bStroke.Color = activeGlowColor
        else
            btn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
            btn.BackgroundTransparency = 0.3
            btn.Text = name .. " [OFF]"
            bStroke.Color = Color3.fromRGB(60, 55, 85)
        end
        
        for _, v in pairs(ESP_Cache) do
            if v.Gui then v.Gui.Enabled = (Config.Master and Config[v.Rarity]) end
            if v.Hl then v.Hl.Enabled = (Config.Master and Config[v.Rarity] and Config.Outlines) end
        end
    end)
    buttonY = buttonY + 34
end

createToggle("MASTER MATRIX", "Master", Color3.fromRGB(0, 220, 140))
createToggle("LEGENDARY ITEMS", "Legendary", Color3.fromRGB(255, 180, 0))
createToggle("EPIC ITEMS", "Epic", Color3.fromRGB(160, 50, 255))
createToggle("RARE ITEMS", "Rare", Color3.fromRGB(0, 160, 255))
createToggle("COMMON ITEMS", "Common", Color3.fromRGB(180, 190, 200))
createToggle("SHOW OUTLINES", "Outlines", Color3.fromRGB(255, 70, 120))

local MinBtn = Instance.new("TextButton", Frame)
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -35, 0, 2)
MinBtn.BackgroundTransparency = 1
MinBtn.Text = "^"
MinBtn.TextColor3 = Color3.fromRGB(160, 150, 200)
MinBtn.Font = Enum.Font.Code
MinBtn.TextSize = 16

local collapsed = false
MinBtn.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    if collapsed then
        ButtonContainer.Visible = false 
        Frame:TweenSize(UDim2.new(0, 230, 0, 35), "Out", "Quad", 0.2, true)
        MinBtn.Text = "v"
    else
        Frame:TweenSize(UDim2.new(0, 230, 0, 265), "Out", "Quad", 0.2, true)
        task.wait(0.2)
        ButtonContainer.Visible = true 
        MinBtn.Text = "^"
    end
end)

-- Сканируем то, что УЖЕ загружено
for _, obj in pairs(workspace:GetDescendants()) do
    if obj:IsA("Model") or obj:IsA("ProximityPrompt") or obj:IsA("Folder") then
        applyESP(obj)
    end
end

-- Автоматически ловим абсолютно все новые шмотки при стриминге ТЦ
workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("Model") or obj:IsA("ProximityPrompt") or obj:IsA("Folder") then
        task.wait(0.6) -- Ждем полсекунды, чтобы прогрузились Атрибуты и Тексты
        applyESP(obj)
    end
end)
