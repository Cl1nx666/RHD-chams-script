local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

local chamsEnabled = false
local activeChams = {}
local currentColor = Color3.fromRGB(255, 50, 50)

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ChamsGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 2147483647 

local guiParent = LocalPlayer:WaitForChild("PlayerGui")
if gethui then
    guiParent = gethui()
elseif syn and syn.protect_gui then
    syn.protect_gui(screenGui)
    guiParent = game:GetService("CoreGui")
else
    pcall(function() guiParent = game:GetService("CoreGui") end)
end
screenGui.Parent = guiParent

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 460, 0, 300)
mainFrame.Position = UDim2.new(0.5, -230, 0.5, -150)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(45, 45, 55)
mainStroke.Thickness = 1
mainStroke.Parent = mainFrame

local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 40)
titleBar.BackgroundTransparency = 1
titleBar.Parent = mainFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -60, 1, 0)
titleLabel.Position = UDim2.new(0, 16, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "CHAMS SYSTEM"
titleLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.AutoLocalize = false
titleLabel.Parent = titleBar

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 24, 0, 24)
closeButton.Position = UDim2.new(1, -36, 0.5, -12)
closeButton.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
closeButton.Text = "×"
closeButton.TextColor3 = Color3.fromRGB(160, 160, 170)
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 18
closeButton.BorderSizePixel = 0
closeButton.AutoLocalize = false
closeButton.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(1, 0)
closeCorner.Parent = closeButton

closeButton.MouseEnter:Connect(function()
    TweenService:Create(closeButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(255, 60, 60), TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
end)
closeButton.MouseLeave:Connect(function()
    TweenService:Create(closeButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(30, 30, 36), TextColor3 = Color3.fromRGB(160, 160, 170)}):Play()
end)

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(0, 120, 1, -60)
tabBar.Position = UDim2.new(0, 16, 0, 50)
tabBar.BackgroundTransparency = 1
tabBar.Parent = mainFrame

local tabLayout = Instance.new("UIListLayout")
tabLayout.Padding = UDim.new(0, 8)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = tabBar

local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, -152, 1, -66)
contentFrame.Position = UDim2.new(0, 136, 0, 50)
contentFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
contentFrame.BorderSizePixel = 0
contentFrame.Parent = mainFrame

local contentCorner = Instance.new("UICorner")
contentCorner.CornerRadius = UDim.new(0, 10)
contentCorner.Parent = contentFrame

local function makeTabButton(text, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(140, 140, 150)
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 14
    btn.BorderSizePixel = 0
    btn.AutoLocalize = false
    btn.LayoutOrder = order
    btn.Parent = tabBar

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = btn
    
    local indicator = Instance.new("Frame")
    indicator.Name = "Indicator"
    indicator.Size = UDim2.new(0, 3, 0.5, 0)
    indicator.Position = UDim2.new(0, 0, 0.25, 0)
    indicator.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    indicator.BorderSizePixel = 0
    indicator.Visible = false
    indicator.Parent = btn
    
    local indCorner = Instance.new("UICorner")
    indCorner.CornerRadius = UDim.new(1, 0)
    indCorner.Parent = indicator

    btn.MouseEnter:Connect(function()
        if btn.TextColor3 ~= Color3.fromRGB(255, 255, 255) then
            TweenService:Create(btn, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(200, 200, 210)}):Play()
        end
    end)
    btn.MouseLeave:Connect(function()
        if btn.TextColor3 ~= Color3.fromRGB(255, 255, 255) then
            TweenService:Create(btn, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(140, 140, 150)}):Play()
        end
    end)

    return btn
end

local functionsTab = makeTabButton("Functions", 1)
local creditsTab = makeTabButton("Credits", 2)

local functionsPage = Instance.new("Frame")
functionsPage.Size = UDim2.new(1, -24, 1, -24)
functionsPage.Position = UDim2.new(0, 12, 0, 12)
functionsPage.BackgroundTransparency = 1
functionsPage.Visible = true
functionsPage.Parent = contentFrame

local creditsPage = Instance.new("Frame")
creditsPage.Size = UDim2.new(1, -24, 1, -24)
creditsPage.Position = UDim2.new(0, 12, 0, 12)
creditsPage.BackgroundTransparency = 1
creditsPage.Visible = false
creditsPage.Parent = contentFrame

local toggleChamsBtn = Instance.new("TextButton")
toggleChamsBtn.Size = UDim2.new(1, 0, 0, 42)
toggleChamsBtn.Position = UDim2.new(0, 0, 0, 0)
toggleChamsBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
toggleChamsBtn.Text = "Enable Chams"
toggleChamsBtn.TextColor3 = Color3.fromRGB(220, 220, 230)
toggleChamsBtn.Font = Enum.Font.GothamMedium
toggleChamsBtn.TextSize = 15
toggleChamsBtn.BorderSizePixel = 0
toggleChamsBtn.AutoLocalize = false
toggleChamsBtn.Parent = functionsPage

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 8)
toggleCorner.Parent = toggleChamsBtn

local toggleStroke = Instance.new("UIStroke")
toggleStroke.Color = Color3.fromRGB(45, 45, 55)
toggleStroke.Thickness = 1
toggleStroke.Parent = toggleChamsBtn

local colorLabel = Instance.new("TextLabel")
colorLabel.Size = UDim2.new(1, 0, 0, 20)
colorLabel.Position = UDim2.new(0, 0, 0, 56)
colorLabel.BackgroundTransparency = 1
colorLabel.Text = "COLOR PALETTE"
colorLabel.TextColor3 = Color3.fromRGB(120, 120, 130)
colorLabel.Font = Enum.Font.GothamBold
colorLabel.TextSize = 12
colorLabel.TextXAlignment = Enum.TextXAlignment.Left
colorLabel.AutoLocalize = false
colorLabel.Parent = functionsPage

local colorContainer = Instance.new("Frame")
colorContainer.Size = UDim2.new(1, 0, 0, 80)
colorContainer.Position = UDim2.new(0, 0, 0, 84)
colorContainer.BackgroundTransparency = 1
colorContainer.Parent = functionsPage

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.new(0, 34, 0, 34)
grid.CellPadding = UDim2.new(0, 12, 0, 12)
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = colorContainer

local colors = {
    Color3.fromRGB(255, 50, 50), Color3.fromRGB(50, 255, 50), Color3.fromRGB(0, 150, 255),
    Color3.fromRGB(255, 255, 50), Color3.fromRGB(255, 50, 255), Color3.fromRGB(50, 255, 255),
    Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 150, 150), Color3.fromRGB(10, 10, 10),
    Color3.fromRGB(255, 165, 0)
}

for i, col in ipairs(colors) do
    local cBtn = Instance.new("TextButton")
    cBtn.BackgroundColor3 = col
    cBtn.Text = ""
    cBtn.BorderSizePixel = 0
    cBtn.LayoutOrder = i
    cBtn.Parent = colorContainer
    
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(1, 0)
    cc.Parent = cBtn
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0, 0, 0)
    stroke.Thickness = 1
    stroke.Transparency = 0.5
    stroke.Parent = cBtn
    
    cBtn.MouseEnter:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.2), {Color = Color3.fromRGB(255, 255, 255), Transparency = 0}):Play()
    end)
    cBtn.MouseLeave:Connect(function()
        TweenService:Create(stroke, TweenInfo.new(0.2), {Color = Color3.fromRGB(0, 0, 0), Transparency = 0.5}):Play()
    end)
    
    cBtn.MouseButton1Click:Connect(function()
        currentColor = col
        for character, list in pairs(activeChams) do
            for _, h in ipairs(list) do
                if h and h.Parent then 
                    h.OutlineColor = currentColor
                    h.FillColor = currentColor
                end
            end
        end
    end)
end

local creditsTitle = Instance.new("TextLabel")
creditsTitle.Size = UDim2.new(1, 0, 0, 30)
creditsTitle.Position = UDim2.new(0, 0, 0, 20)
creditsTitle.BackgroundTransparency = 1
creditsTitle.Text = "Designed by ykue"
creditsTitle.TextColor3 = Color3.fromRGB(240, 240, 245)
creditsTitle.Font = Enum.Font.GothamBold
creditsTitle.TextSize = 16
creditsTitle.AutoLocalize = false
creditsTitle.Parent = creditsPage

local creditsSub = Instance.new("TextLabel")
creditsSub.Size = UDim2.new(1, 0, 0, 24)
creditsSub.Position = UDim2.new(0, 0, 0, 55)
creditsSub.BackgroundTransparency = 1
creditsSub.Text = "Made by ykue and his team"
creditsSub.TextColor3 = Color3.fromRGB(140, 140, 150)
creditsSub.Font = Enum.Font.Gotham
creditsSub.TextSize = 13
creditsSub.AutoLocalize = false
creditsSub.Parent = creditsPage

local function switchTab(page)
    functionsPage.Visible = (page == "functions")
    creditsPage.Visible = (page == "credits")
    
    if page == "functions" then
        functionsTab.TextColor3 = Color3.fromRGB(255, 255, 255)
        functionsTab.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
        functionsTab.Indicator.Visible = true
        creditsTab.TextColor3 = Color3.fromRGB(140, 140, 150)
        creditsTab.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
        creditsTab.Indicator.Visible = false
    else
        creditsTab.TextColor3 = Color3.fromRGB(255, 255, 255)
        creditsTab.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
        creditsTab.Indicator.Visible = true
        functionsTab.TextColor3 = Color3.fromRGB(140, 140, 150)
        functionsTab.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
        functionsTab.Indicator.Visible = false
    end
end

functionsTab.MouseButton1Click:Connect(function() switchTab("functions") end)
creditsTab.MouseButton1Click:Connect(function() switchTab("credits") end)
switchTab("functions")

local function isEnemy(player)
    if not LocalPlayer.Team or not player.Team then
        return true 
    end
    return player.Team ~= LocalPlayer.Team
end

local function clearChams(character)
    local list = activeChams[character]
    if list then
        for _, h in ipairs(list) do
            if h and h.Parent then h:Destroy() end
        end
        activeChams[character] = nil
    end
end

local function applyChams(character)
    if not character or not character.Parent then return end
    if activeChams[character] then return end
    
    local player = Players:GetPlayerFromCharacter(character)
    if player and not isEnemy(player) then 
        return 
    end

    local highlight = Instance.new("Highlight")
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = currentColor
    highlight.FillTransparency = 0.85
    highlight.OutlineColor = currentColor
    highlight.OutlineTransparency = 0
    highlight.Adornee = character
    highlight.Parent = character

    activeChams[character] = { highlight }
end

local function refreshAll()
    if chamsEnabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and isEnemy(player) then
                applyChams(player.Character)
            end
        end
        for character in pairs(activeChams) do
            local player = Players:GetPlayerFromCharacter(character)
            if player and not isEnemy(player) then
                clearChams(character)
            end
        end
    else
        for character in pairs(activeChams) do
            clearChams(character)
        end
    end
end

local function onCharacterAdded(player, character)
    if player == LocalPlayer then return end
    if activeChams[character] then clearChams(character) end
    character:WaitForChild("Humanoid", 5)
    task.wait(0.3)
    if chamsEnabled and isEnemy(player) then 
        applyChams(character) 
    end
end

local function onPlayerAdded(player)
    if player == LocalPlayer then return end
    player.CharacterAdded:Connect(function(char) onCharacterAdded(player, char) end)
    if player.Character and chamsEnabled and isEnemy(player) then 
        applyChams(player.Character) 
    end
end

for _, player in ipairs(Players:GetPlayers()) do onPlayerAdded(player) end
Players.PlayerAdded:Connect(onPlayerAdded)

Players.PlayerRemoving:Connect(function(player)
    if player.Character then clearChams(player.Character) end
end)

toggleChamsBtn.MouseButton1Click:Connect(function()
    chamsEnabled = not chamsEnabled
    if chamsEnabled then
        toggleChamsBtn.Text = "Chams Enabled"
        toggleChamsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        TweenService:Create(toggleChamsBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(0, 150, 255)}):Play()
        TweenService:Create(toggleStroke, TweenInfo.new(0.2), {Color = Color3.fromRGB(0, 150, 255)}):Play()
    else
        toggleChamsBtn.Text = "Enable Chams"
        toggleChamsBtn.TextColor3 = Color3.fromRGB(220, 220, 230)
        TweenService:Create(toggleChamsBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(30, 30, 36)}):Play()
        TweenService:Create(toggleStroke, TweenInfo.new(0.2), {Color = Color3.fromRGB(45, 45, 55)}):Play()
    end
    refreshAll()
end)

toggleChamsBtn.MouseEnter:Connect(function()
    if not chamsEnabled then
        TweenService:Create(toggleChamsBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(40, 40, 48)}):Play()
    end
end)
toggleChamsBtn.MouseLeave:Connect(function()
    if not chamsEnabled then
        TweenService:Create(toggleChamsBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(30, 30, 36)}):Play()
    end
end)

local draggingWindow = false
local dragStart = nil
local startPos = nil

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingWindow = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        if draggingWindow and dragStart and startPos then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingWindow = false
    end
end)

closeButton.MouseButton1Click:Connect(function() mainFrame.Visible = false end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.KeyCode == Enum.KeyCode.RightShift then
        mainFrame.Visible = not mainFrame.Visible
    end
end)
