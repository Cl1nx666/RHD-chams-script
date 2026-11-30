local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

local chamsEnabled = false
local showEnemiesOnly = true
local activeChams = {}
local currentColor = Color3.fromRGB(255, 50, 50)

local Theme = {
    MainBgStart = Color3.fromRGB(12, 16, 26),
    MainBgEnd = Color3.fromRGB(22, 28, 45),
    PanelBg = Color3.fromRGB(18, 22, 35),
    TabBg = Color3.fromRGB(28, 35, 55),
    TabActive = Color3.fromRGB(40, 55, 85),
    Accent = Color3.fromRGB(0, 170, 255),
    TextMain = Color3.fromRGB(255, 255, 255),
    TextSub = Color3.fromRGB(140, 150, 170),
    Stroke = Color3.fromRGB(40, 50, 75)
}

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HomeDefenseGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 2147483647 

local guiParent = LocalPlayer:WaitForChild("PlayerGui")
if gethui then
    guiParent = gethui()
elseif syn and syn.protect_gui then
    syn.protect_gui(screenGui)
    guiParent = game:GetService("CoreGui")
end
screenGui.Parent = guiParent

local shadow = Instance.new("Frame")
shadow.Size = UDim2.new(0, 540, 0, 360)
shadow.Position = UDim2.new(0.5, -270, 0.5, -180)
shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
shadow.BackgroundTransparency = 0.5
shadow.BorderSizePixel = 0
shadow.Parent = screenGui
local shadowCorner = Instance.new("UICorner")
shadowCorner.CornerRadius = UDim.new(0, 14)
shadowCorner.Parent = shadow

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 530, 0, 350)
mainFrame.Position = UDim2.new(0.5, -265, 0.5, -175)
mainFrame.BackgroundColor3 = Theme.MainBgStart
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.ZIndex = 1
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local mainGradient = Instance.new("UIGradient")
mainGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Theme.MainBgStart),
    ColorSequenceKeypoint.new(1, Theme.MainBgEnd)
})
mainGradient.Rotation = 45
mainGradient.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Theme.Stroke
mainStroke.Thickness = 2
mainStroke.LineJoinMode = Enum.LineJoinMode.Round
mainStroke.Parent = mainFrame

local trainGradient = Instance.new("UIGradient")
trainGradient.Color = ColorSequence.new(Theme.Accent, Theme.Accent)
trainGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1),
    NumberSequenceKeypoint.new(0.3, 1),
    NumberSequenceKeypoint.new(0.4, 0),
    NumberSequenceKeypoint.new(0.5, 0),
    NumberSequenceKeypoint.new(0.6, 1),
    NumberSequenceKeypoint.new(1, 1)
})
trainGradient.Offset = Vector2.new(-1, 0)
trainGradient.Parent = mainStroke

TweenService:Create(trainGradient, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {Offset = Vector2.new(1, 0)}):Play()

local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, -60, 0, 50)
titleBar.Position = UDim2.new(0, 0, 0, 0)
titleBar.BackgroundTransparency = 1
titleBar.ZIndex = 2
titleBar.Parent = mainFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 1, 0)
titleLabel.Position = UDim2.new(0, 20, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "HOME DEFENSE <font size='12' color='#00AAFF'>| v1.2</font>"
titleLabel.RichText = true
titleLabel.TextColor3 = Theme.TextMain
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 16
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.AutoLocalize = false
titleLabel.ZIndex = 2
titleLabel.Parent = titleBar

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 30, 0, 30)
closeButton.Position = UDim2.new(1, -42, 0, 10)
closeButton.BackgroundColor3 = Theme.TabBg
closeButton.Text = "×"
closeButton.TextColor3 = Theme.TextSub
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 22
closeButton.BorderSizePixel = 0
closeButton.AutoLocalize = false
closeButton.ZIndex = 11
closeButton.Parent = mainFrame

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeButton

closeButton.MouseEnter:Connect(function()
    TweenService:Create(closeButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(255, 60, 60), TextColor3 = Theme.TextMain}):Play()
end)
closeButton.MouseLeave:Connect(function()
    TweenService:Create(closeButton, TweenInfo.new(0.2), {BackgroundColor3 = Theme.TabBg, TextColor3 = Theme.TextSub}):Play()
end)

local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -30, 0, 1)
divider.Position = UDim2.new(0, 15, 0, 50)
divider.BackgroundColor3 = Theme.Stroke
divider.BorderSizePixel = 0
divider.ZIndex = 2
divider.Parent = mainFrame

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(0, 140, 1, -110)
tabBar.Position = UDim2.new(0, 15, 0, 65)
tabBar.BackgroundTransparency = 1
tabBar.ZIndex = 2
tabBar.Parent = mainFrame

local tabLayout = Instance.new("UIListLayout")
tabLayout.Padding = UDim.new(0, 6)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = tabBar

local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, -180, 1, -110)
contentFrame.Position = UDim2.new(0, 165, 0, 65)
contentFrame.BackgroundColor3 = Theme.PanelBg
contentFrame.BorderSizePixel = 0
contentFrame.ZIndex = 2
contentFrame.Parent = mainFrame

local contentCorner = Instance.new("UICorner")
contentCorner.CornerRadius = UDim.new(0, 10)
contentCorner.Parent = contentFrame

local contentStroke = Instance.new("UIStroke")
contentStroke.Color = Theme.Stroke
contentStroke.Thickness = 1
contentStroke.Parent = contentFrame

local function makeTabButton(text, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.BackgroundColor3 = Theme.TabBg
    btn.Text = text
    btn.TextColor3 = Theme.TextSub
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.BorderSizePixel = 0
    btn.AutoLocalize = false
    btn.LayoutOrder = order
    btn.ZIndex = 3
    btn.Parent = tabBar

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = btn
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = Theme.Stroke
    stroke.Thickness = 1
    stroke.Parent = btn

    btn.MouseEnter:Connect(function()
        if btn.TextColor3 ~= Theme.TextMain then
            TweenService:Create(btn, TweenInfo.new(0.2), {TextColor3 = Theme.TextMain, BackgroundColor3 = Theme.TabActive}):Play()
        end
    end)
    btn.MouseLeave:Connect(function()
        if btn.TextColor3 ~= Theme.TextMain then
            TweenService:Create(btn, TweenInfo.new(0.2), {TextColor3 = Theme.TextSub, BackgroundColor3 = Theme.TabBg}):Play()
        end
    end)

    return btn
end

local visualsTab = makeTabButton("Visuals", 1)
local settingsTab = makeTabButton("Settings", 2)
local creditsTab = makeTabButton("Credits", 3)
local changeLogTab = makeTabButton("Change Log", 4)

local visualsPage = Instance.new("Frame")
visualsPage.Size = UDim2.new(1, -30, 1, -30)
visualsPage.Position = UDim2.new(0, 15, 0, 15)
visualsPage.BackgroundTransparency = 1
visualsPage.Visible = true
visualsPage.ZIndex = 3
visualsPage.Parent = contentFrame

local settingsPage = Instance.new("Frame")
settingsPage.Size = UDim2.new(1, -30, 1, -30)
settingsPage.Position = UDim2.new(0, 15, 0, 15)
settingsPage.BackgroundTransparency = 1
settingsPage.Visible = false
settingsPage.ZIndex = 3
settingsPage.Parent = contentFrame

local creditsPage = Instance.new("Frame")
creditsPage.Size = UDim2.new(1, -30, 1, -30)
creditsPage.Position = UDim2.new(0, 15, 0, 15)
creditsPage.BackgroundTransparency = 1
creditsPage.Visible = false
creditsPage.ZIndex = 3
creditsPage.Parent = contentFrame

local changeLogPage = Instance.new("Frame")
changeLogPage.Size = UDim2.new(1, -30, 1, -30)
changeLogPage.Position = UDim2.new(0, 15, 0, 15)
changeLogPage.BackgroundTransparency = 1
changeLogPage.Visible = false
changeLogPage.ZIndex = 3
changeLogPage.Parent = contentFrame

local function createCustomToggle(parent, text, defaultState, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 50)
    container.BackgroundColor3 = Theme.TabBg
    container.BorderSizePixel = 0
    container.ZIndex = 4
    container.Parent = parent
    
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 8)
    cc.Parent = container

    local stroke = Instance.new("UIStroke")
    stroke.Color = Theme.Stroke
    stroke.Thickness = 1
    stroke.Parent = container

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -90, 1, 0)
    label.Position = UDim2.new(0, 15, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.TextMain
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.AutoLocalize = false
    label.ZIndex = 5
    label.Parent = container

    local toggleBg = Instance.new("Frame")
    toggleBg.Size = UDim2.new(0, 48, 0, 24)
    toggleBg.Position = UDim2.new(1, -65, 0.5, -12)
    toggleBg.BackgroundColor3 = defaultState and Theme.Accent or Color3.fromRGB(60, 70, 90)
    toggleBg.BorderSizePixel = 0
    toggleBg.ZIndex = 5
    toggleBg.Parent = container

    local bgCorner = Instance.new("UICorner")
    bgCorner.CornerRadius = UDim.new(1, 0)
    bgCorner.Parent = toggleBg

    local toggleKnob = Instance.new("Frame")
    toggleKnob.Size = UDim2.new(0, 20, 0, 20)
    toggleKnob.Position = defaultState and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 2, 0.5, -10)
    toggleKnob.BackgroundColor3 = Theme.TextMain
    toggleKnob.BorderSizePixel = 0
    toggleKnob.ZIndex = 6
    toggleKnob.Parent = toggleBg

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = toggleKnob

    local isOn = defaultState
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.ZIndex = 7
    btn.Parent = container

    btn.MouseButton1Click:Connect(function()
        isOn = not isOn
        TweenService:Create(toggleBg, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = isOn and Theme.Accent or Color3.fromRGB(60, 70, 90)}):Play()
        TweenService:Create(toggleKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Position = isOn and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 2, 0.5, -10)}):Play()
        if callback then callback(isOn) end
    end)

    return container
end

createCustomToggle(visualsPage, "Enable Chams", chamsEnabled, function(state)
    chamsEnabled = state
    if chamsEnabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                if not showEnemiesOnly or player.Team ~= LocalPlayer.Team then
                    applyChams(player.Character)
                end
            end
        end
    else
        for character, _ in pairs(activeChams) do
            clearChams(character)
        end
    end
end)

local colorLabel = Instance.new("TextLabel")
colorLabel.Size = UDim2.new(1, 0, 0, 20)
colorLabel.Position = UDim2.new(0, 0, 0, 65)
colorLabel.BackgroundTransparency = 1
colorLabel.Text = "CHAMS COLOR"
colorLabel.TextColor3 = Theme.Accent
colorLabel.Font = Enum.Font.GothamBold
colorLabel.TextSize = 12
colorLabel.TextXAlignment = Enum.TextXAlignment.Left
colorLabel.AutoLocalize = false
colorLabel.ZIndex = 4
colorLabel.Parent = visualsPage

local colorContainer = Instance.new("Frame")
colorContainer.Size = UDim2.new(1, 0, 0, 120)
colorContainer.Position = UDim2.new(0, 0, 0, 90)
colorContainer.BackgroundTransparency = 1
colorContainer.ZIndex = 4
colorContainer.Parent = visualsPage

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.new(0, 32, 0, 32)
grid.CellPadding = UDim2.new(0, 12, 0, 12)
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = colorContainer

local colors = {
    Color3.fromRGB(255, 50, 50),
    Color3.fromRGB(50, 255, 50),
    Color3.fromRGB(0, 170, 255),
    Color3.fromRGB(255, 255, 50),
    Color3.fromRGB(255, 50, 255),
    Color3.fromRGB(50, 255, 255),
    Color3.fromRGB(255, 255, 255),
    Color3.fromRGB(255, 165, 0),
    Color3.fromRGB(150, 50, 255),
    Color3.fromRGB(255, 100, 100)
}

for i, col in ipairs(colors) do
    local cBtn = Instance.new("TextButton")
    cBtn.BackgroundColor3 = col
    cBtn.Text = ""
    cBtn.BorderSizePixel = 0
    cBtn.LayoutOrder = i
    cBtn.ZIndex = 5
    cBtn.Parent = colorContainer
    
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(1, 0)
    cc.Parent = cBtn
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0, 0, 0)
    stroke.Thickness = 2
    stroke.Transparency = 0.5
    stroke.Parent = cBtn
    
    cBtn.MouseEnter:Connect(function()
        TweenService:Create(cBtn, TweenInfo.new(0.15), {Size = UDim2.new(0, 36, 0, 36)}):Play()
        TweenService:Create(stroke, TweenInfo.new(0.15), {Color = Theme.TextMain, Transparency = 0}):Play()
    end)
    cBtn.MouseLeave:Connect(function()
        TweenService:Create(cBtn, TweenInfo.new(0.15), {Size = UDim2.new(0, 32, 0, 32)}):Play()
        TweenService:Create(stroke, TweenInfo.new(0.15), {Color = Color3.fromRGB(0, 0, 0), Transparency = 0.5}):Play()
    end)
    
    cBtn.MouseButton1Click:Connect(function()
        currentColor = col
        for character, highlight in pairs(activeChams) do
            if highlight and highlight.Parent then 
                highlight.OutlineColor = currentColor
                highlight.FillColor = currentColor
            end
        end
    end)
end

createCustomToggle(settingsPage, "Show Enemies Only", showEnemiesOnly, function(state)
    showEnemiesOnly = state
    if chamsEnabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                if not showEnemiesOnly or player.Team ~= LocalPlayer.Team then
                    applyChams(player.Character)
                else
                    clearChams(player.Character)
                end
            end
        end
    end
end)

local creditsTitle = Instance.new("TextLabel")
creditsTitle.Size = UDim2.new(1, 0, 0, 30)
creditsTitle.Position = UDim2.new(0, 0, 0, 10)
creditsTitle.BackgroundTransparency = 1
creditsTitle.Text = "HOME DEFENSE"
creditsTitle.TextColor3 = Theme.Accent
creditsTitle.Font = Enum.Font.GothamBlack
creditsTitle.TextSize = 22
creditsTitle.AutoLocalize = false
creditsTitle.ZIndex = 4
creditsTitle.Parent = creditsPage

local creditsSub = Instance.new("TextLabel")
creditsSub.Size = UDim2.new(1, 0, 0, 20)
creditsSub.Position = UDim2.new(0, 0, 0, 40)
creditsSub.BackgroundTransparency = 1
creditsSub.Text = "Created by ykue and his team"
creditsSub.TextColor3 = Theme.TextMain
creditsSub.Font = Enum.Font.GothamBold
creditsSub.TextSize = 13
creditsSub.AutoLocalize = false
creditsSub.ZIndex = 4
creditsSub.Parent = creditsPage

local creditsLine = Instance.new("Frame")
creditsLine.Size = UDim2.new(1, -20, 0, 1)
creditsLine.Position = UDim2.new(0, 10, 0, 70)
creditsLine.BackgroundColor3 = Theme.Stroke
creditsLine.BorderSizePixel = 0
creditsLine.ZIndex = 4
creditsLine.Parent = creditsPage

local rolesText = [[
<font color="#00AAFF"><b>Lead Developer:</b></font> ykue
<font color="#00AAFF"><b>UI / UX Design:</b></font> ykue
<font color="#00AAFF"><b>Scripting:</b></font> ykue & Team

<font color="#00AAFF"><b>Special Thanks:</b></font>
- Our community for the support
- Everyone testing the builds

<font color="#888888">Copyright 2026. All rights reserved.</font>
]]

local creditsInfo = Instance.new("TextLabel")
creditsInfo.Size = UDim2.new(1, 0, 0, 120)
creditsInfo.Position = UDim2.new(0, 0, 0, 85)
creditsInfo.BackgroundTransparency = 1
creditsInfo.Text = rolesText
creditsInfo.RichText = true
creditsInfo.TextColor3 = Theme.TextSub
creditsInfo.Font = Enum.Font.GothamMedium
creditsInfo.TextSize = 13
creditsInfo.TextXAlignment = Enum.TextXAlignment.Left
creditsInfo.TextYAlignment = Enum.TextYAlignment.Top
creditsInfo.AutoLocalize = false
creditsInfo.ZIndex = 4
creditsInfo.Parent = creditsPage

local changeLogScroll = Instance.new("ScrollingFrame")
changeLogScroll.Size = UDim2.new(1, 0, 1, 0)
changeLogScroll.BackgroundTransparency = 1
changeLogScroll.BorderSizePixel = 0
changeLogScroll.ScrollBarThickness = 4
changeLogScroll.ScrollBarImageColor3 = Theme.Accent
changeLogScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
changeLogScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
changeLogScroll.ZIndex = 4
changeLogScroll.Parent = changeLogPage

local changeLogText = [[
<font color="#00AAFF"><b>Version 1.2</b></font>

<font color="#FFFFFF"><b>[EN]</b></font>
- Improved ESP visibility for enemies.
- New stylish user interface.
- Added the ability to change ESP colors.
- Added a setting to show enemies only.
- Added Credits and Change Log menus.

<font color="#FFFFFF"><b>[RU]</b></font>
- Улучшена видимость врагов сквозь стены.
- Новый стильный интерфейс.
- Добавлена возможность менять цвет подсветки.
- Добавлена настройка "Только враги".
- Добавлены вкладки Credits и Change Log.
]]

local changeLogLabel = Instance.new("TextLabel")
changeLogLabel.Size = UDim2.new(1, -10, 0, 0)
changeLogLabel.AutomaticSize = Enum.AutomaticSize.Y
changeLogLabel.BackgroundTransparency = 1
changeLogLabel.Text = changeLogText
changeLogLabel.RichText = true
changeLogLabel.TextColor3 = Theme.TextSub
changeLogLabel.Font = Enum.Font.GothamMedium
changeLogLabel.TextSize = 13
changeLogLabel.TextWrapped = true
changeLogLabel.TextXAlignment = Enum.TextXAlignment.Left
changeLogLabel.TextYAlignment = Enum.TextYAlignment.Top
changeLogLabel.AutoLocalize = false
changeLogLabel.ZIndex = 4
changeLogLabel.Parent = changeLogScroll

local function switchTab(page)
    visualsPage.Visible = (page == "visuals")
    settingsPage.Visible = (page == "settings")
    creditsPage.Visible = (page == "credits")
    changeLogPage.Visible = (page == "changelog")
    
    local function updateTab(tab, isActive)
        if isActive then
            tab.TextColor3 = Theme.TextMain
            tab.BackgroundColor3 = Theme.TabActive
        else
            tab.TextColor3 = Theme.TextSub
            tab.BackgroundColor3 = Theme.TabBg
        end
    end

    updateTab(visualsTab, page == "visuals")
    updateTab(settingsTab, page == "settings")
    updateTab(creditsTab, page == "credits")
    updateTab(changeLogTab, page == "changelog")
end

visualsTab.MouseButton1Click:Connect(function() switchTab("visuals") end)
settingsTab.MouseButton1Click:Connect(function() switchTab("settings") end)
creditsTab.MouseButton1Click:Connect(function() switchTab("credits") end)
changeLogTab.MouseButton1Click:Connect(function() switchTab("changelog") end)
switchTab("visuals")

function clearChams(character)
    local highlight = activeChams[character]
    if highlight then
        if highlight and highlight.Parent then highlight:Destroy() end
        activeChams[character] = nil
    end
end

function applyChams(character)
    if not character or not character.Parent then return end
    if activeChams[character] then return end
    
    local highlight = Instance.new("Highlight")
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = currentColor
    highlight.FillTransparency = 0.5
    highlight.OutlineColor = currentColor
    highlight.OutlineTransparency = 0
    highlight.Adornee = character
    highlight.Parent = character

    activeChams[character] = highlight
end

local function onCharacterAdded(player, character)
    if player == LocalPlayer then return end
    character:WaitForChild("Humanoid", 5)
    task.wait(0.5)
    if chamsEnabled then 
        if not showEnemiesOnly or player.Team ~= LocalPlayer.Team then
            applyChams(character) 
        end
    end
end

local function onPlayerAdded(player)
    if player == LocalPlayer then return end
    player.CharacterAdded:Connect(function(char) onCharacterAdded(player, char) end)
    if player.Character and chamsEnabled then 
        if not showEnemiesOnly or player.Team ~= LocalPlayer.Team then
            applyChams(player.Character) 
        end
    end
end

for _, player in ipairs(Players:GetPlayers()) do onPlayerAdded(player) end
Players.PlayerAdded:Connect(onPlayerAdded)

Players.PlayerRemoving:Connect(function(player)
    if player.Character then clearChams(player.Character) end
end)

local draggingWindow = false
local dragStart = nil
local startPos = nil

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingWindow = true
        dragStart = input.Position
        startPos = mainFrame.Position
        shadow.Position = mainFrame.Position + UDim2.new(0, -5, 0, -5)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        if draggingWindow and dragStart and startPos then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            shadow.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X - 5, startPos.Y.Scale, startPos.Y.Offset + delta.Y - 5)
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingWindow = false
    end
end)

closeButton.MouseButton1Click:Connect(function() 
    mainFrame.Visible = false 
    shadow.Visible = false
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.KeyCode == Enum.KeyCode.RightShift then
        mainFrame.Visible = not mainFrame.Visible
        shadow.Visible = mainFrame.Visible
    end
end)
