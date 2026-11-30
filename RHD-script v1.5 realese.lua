local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

if not LocalPlayer then return end

pcall(function()
    local old = (gethui and gethui()) or LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if old and old:FindFirstChild("HomeDefenseGui") then
        old.HomeDefenseGui:Destroy()
    end
end)

local chamsEnabled = false
local showEnemiesOnly = true
local visibleInvisibleEnabled = false
local fullBrightnessEnabled = false
local activeChams = {}
local normalChamsColor = Color3.fromRGB(55, 165, 245)
local visibleChamsColor = Color3.fromRGB(65, 220, 125)
local invisibleChamsColor = Color3.fromRGB(255, 70, 78)
local originalLighting = nil

local aimEnabled = false
local aimAlwaysOn = false
local aimPanel
local aimCheckWalls = true
local aimBodyGroup = "Head"
local aimSmoothing = 0.98
local aimFOV = 120
local aimMaxDistance = 1000
local aimFOVColor = Color3.fromRGB(0, 170, 255)

local themes = {
    Blue = {
        MainBgStart = Color3.fromRGB(12, 16, 26), MainBgEnd = Color3.fromRGB(22, 28, 45),
        PanelBg = Color3.fromRGB(18, 22, 35), TabBg = Color3.fromRGB(28, 35, 55),
        TabActive = Color3.fromRGB(40, 55, 85), Accent = Color3.fromRGB(0, 170, 255),
        TextMain = Color3.fromRGB(255, 255, 255), TextSub = Color3.fromRGB(140, 150, 170),
        Stroke = Color3.fromRGB(40, 50, 75)
    },
    Red = {
        MainBgStart = Color3.fromRGB(29, 9, 14), MainBgEnd = Color3.fromRGB(55, 15, 24),
        PanelBg = Color3.fromRGB(34, 13, 19), TabBg = Color3.fromRGB(57, 20, 29),
        TabActive = Color3.fromRGB(91, 28, 42), Accent = Color3.fromRGB(255, 55, 75),
        TextMain = Color3.fromRGB(255, 245, 246), TextSub = Color3.fromRGB(190, 145, 153),
        Stroke = Color3.fromRGB(105, 35, 49)
    },
    Green = {
        MainBgStart = Color3.fromRGB(8, 25, 18), MainBgEnd = Color3.fromRGB(15, 47, 31),
        PanelBg = Color3.fromRGB(12, 31, 23), TabBg = Color3.fromRGB(21, 53, 37),
        TabActive = Color3.fromRGB(29, 82, 53), Accent = Color3.fromRGB(45, 225, 125),
        TextMain = Color3.fromRGB(245, 255, 249), TextSub = Color3.fromRGB(143, 180, 157),
        Stroke = Color3.fromRGB(35, 91, 61)
    },
    Purple = {
        MainBgStart = Color3.fromRGB(22, 11, 34), MainBgEnd = Color3.fromRGB(42, 19, 63),
        PanelBg = Color3.fromRGB(27, 15, 40), TabBg = Color3.fromRGB(46, 25, 65),
        TabActive = Color3.fromRGB(70, 35, 100), Accent = Color3.fromRGB(177, 92, 255),
        TextMain = Color3.fromRGB(252, 247, 255), TextSub = Color3.fromRGB(171, 150, 190),
        Stroke = Color3.fromRGB(78, 45, 108)
    }
}

local Theme = themes.Blue
local themed = {}
local themeOptionButtons = {}
local toggleThemeUpdaters = {}
local selectedThemeName = "Blue"
local function themeObject(object, property, key)
    object[property] = Theme[key]
    table.insert(themed, {object = object, property = property, key = key})
end
local function applyTheme(name)
    local selected = themes[name]
    if not selected then return end
    Theme = selected
    selectedThemeName = name
    for _, item in ipairs(themed) do
        if item.object and item.object.Parent then
            item.object[item.property] = Theme[item.key]
        end
    end
    if mainGradient then
        mainGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.MainBgStart),
            ColorSequenceKeypoint.new(1, Theme.MainBgEnd)
        })
    end
    if trainGradient then
        trainGradient.Color = ColorSequence.new(Theme.Accent, Theme.Accent)
    end
    if titleLabel then
        titleLabel.Text = "HOME DEFENSE <font size='12' color='#" .. Theme.Accent:ToHex() .. "'>| v1.5 Realese</font>"
    end
    for themeName, button in pairs(themeOptionButtons) do
        if button and button.Parent then
            local chosen = themeName == selectedThemeName
            button.BackgroundColor3 = chosen and Theme.TabActive or Theme.TabBg
            local stroke = button:FindFirstChildOfClass("UIStroke")
            if stroke then
                stroke.Color = chosen and Theme.Accent or Theme.Stroke
                stroke.Transparency = chosen and 0 or 0.35
                stroke.Thickness = chosen and 1.6 or 1
            end
            local marker = button:FindFirstChild("ThemeMarker")
            if marker then marker.BackgroundColor3 = themes[themeName].Accent end
            local status = button:FindFirstChild("ThemeStatus")
            if status then
                status.Text = chosen and "SELECTED" or "SELECT"
                status.TextColor3 = chosen and Theme.Accent or Theme.TextSub
            end
            local label = button:FindFirstChild("ThemeName")
            if label then label.TextColor3 = Theme.TextMain end
        end
    end
    for _, updateToggleTheme in ipairs(toggleThemeUpdaters) do
        updateToggleTheme()
    end
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HomeDefenseGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 2147483647

local guiParent = LocalPlayer:WaitForChild("PlayerGui")
if type(gethui) == "function" then
    local ok, hui = pcall(gethui)
    if ok and hui then guiParent = hui end
elseif syn and syn.protect_gui then
    pcall(function() syn.protect_gui(screenGui) end)
    guiParent = game:GetService("CoreGui")
end
screenGui.Parent = guiParent

local shadow = Instance.new("Frame")
shadow.Size = UDim2.new(0, 540, 0, 370)
shadow.Position = UDim2.new(0.5, -270, 0.5, -185)
shadow.BackgroundColor3 = Color3.new(0, 0, 0)
shadow.BackgroundTransparency = 0.48
shadow.BorderSizePixel = 0
shadow.Parent = screenGui
local shadowCorner = Instance.new("UICorner")
shadowCorner.CornerRadius = UDim.new(0, 14)
shadowCorner.Parent = shadow

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 530, 0, 360)
mainFrame.Position = UDim2.new(0.5, -265, 0.5, -180)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui
themeObject(mainFrame, "BackgroundColor3", "MainBgStart")
local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

mainGradient = Instance.new("UIGradient")
mainGradient.Color = ColorSequence.new(Theme.MainBgStart, Theme.MainBgEnd)
mainGradient.Rotation = 45
mainGradient.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Thickness = 2
mainStroke.LineJoinMode = Enum.LineJoinMode.Round
mainStroke.Parent = mainFrame
themeObject(mainStroke, "Color", "Stroke")

local mainWindowTween
local shadowWindowTween
local function setMainWindowHeight(newHeight, instant)
    if mainWindowTween then mainWindowTween:Cancel() end
    if shadowWindowTween then shadowWindowTween:Cancel() end

    local currentPosition = mainFrame.Position
    local targetShadowPosition = currentPosition + UDim2.new(0, -5, 0, -5)
    local targetMainSize = UDim2.new(0, 530, 0, newHeight)
    local targetShadowSize = UDim2.new(0, 540, 0, newHeight + 10)

    if instant then
        mainFrame.Size = targetMainSize
        mainFrame.Position = currentPosition
        shadow.Size = targetShadowSize
        shadow.Position = targetShadowPosition
    else
        local tweenInfo = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        mainWindowTween = TweenService:Create(mainFrame, tweenInfo, {
            Size = targetMainSize
        })
        shadowWindowTween = TweenService:Create(shadow, tweenInfo, {
            Size = targetShadowSize,
            Position = targetShadowPosition
        })
        mainWindowTween:Play()
        shadowWindowTween:Play()
    end
end

trainGradient = Instance.new("UIGradient")
trainGradient.Color = ColorSequence.new(Theme.Accent, Theme.Accent)
trainGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 1),
    NumberSequenceKeypoint.new(0.4, 0), NumberSequenceKeypoint.new(0.5, 0),
    NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1)
})
trainGradient.Offset = Vector2.new(-1, 0)
trainGradient.Parent = mainStroke
TweenService:Create(trainGradient, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {Offset = Vector2.new(1, 0)}):Play()

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, -60, 0, 50)
titleBar.BackgroundTransparency = 1
titleBar.Parent = mainFrame
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 1, 0)
titleLabel.Position = UDim2.new(0, 20, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "HOME DEFENSE <font size='12' color='#00AAFF'>| v1.5 Realese</font>"
titleLabel.RichText = true
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 16
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar
themeObject(titleLabel, "TextColor3", "TextMain")

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 30, 0, 30)
closeButton.Position = UDim2.new(1, -42, 0, 10)
closeButton.Text = "×"
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 22
closeButton.BorderSizePixel = 0
closeButton.Parent = mainFrame
themeObject(closeButton, "BackgroundColor3", "TabBg")
themeObject(closeButton, "TextColor3", "TextSub")
local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeButton
closeButton.MouseEnter:Connect(function()
    TweenService:Create(closeButton, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(190, 45, 55), TextColor3 = Color3.new(1, 1, 1)}):Play()
end)
closeButton.MouseLeave:Connect(function()
    TweenService:Create(closeButton, TweenInfo.new(0.2), {BackgroundColor3 = Theme.TabBg, TextColor3 = Theme.TextSub}):Play()
end)

local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -30, 0, 1)
divider.Position = UDim2.new(0, 15, 0, 50)
divider.BorderSizePixel = 0
divider.Parent = mainFrame
themeObject(divider, "BackgroundColor3", "Stroke")

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(0, 140, 1, -110)
tabBar.Position = UDim2.new(0, 15, 0, 65)
tabBar.BackgroundTransparency = 1
tabBar.Parent = mainFrame
local tabLayout = Instance.new("UIListLayout")
tabLayout.Padding = UDim.new(0, 6)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = tabBar

local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, -180, 1, -110)
contentFrame.Position = UDim2.new(0, 165, 0, 65)
contentFrame.BorderSizePixel = 0
contentFrame.Parent = mainFrame
themeObject(contentFrame, "BackgroundColor3", "PanelBg")
local contentCorner = Instance.new("UICorner")
contentCorner.CornerRadius = UDim.new(0, 10)
contentCorner.Parent = contentFrame
local contentStroke = Instance.new("UIStroke")
contentStroke.Thickness = 1
contentStroke.Parent = contentFrame
themeObject(contentStroke, "Color", "Stroke")

local function makePage()
    local page = Instance.new("Frame")
    page.Size = UDim2.new(1, -30, 1, -30)
    page.Position = UDim2.new(0, 15, 0, 15)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = contentFrame
    return page
end
local visualsPage = makePage()
local combatPage = makePage()
local settingsPage = makePage()
local creditsPage = makePage()
local changeLogPage = makePage()

local function makeTabButton(text, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.Text = text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.BorderSizePixel = 0
    btn.LayoutOrder = order
    btn.Parent = tabBar
    themeObject(btn, "BackgroundColor3", "TabBg")
    themeObject(btn, "TextColor3", "TextSub")
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Parent = btn
    themeObject(stroke, "Color", "Stroke")
    return btn
end
local visualsTab = makeTabButton("Visuals", 1)
local combatTab = makeTabButton("Combat", 2)
local settingsTab = makeTabButton("Settings", 3)
local creditsTab = makeTabButton("Credits", 4)
local changeLogTab = makeTabButton("Change Log", 5)

local function makeLabel(parent, text, y, height, size)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, height or 20)
    label.Position = UDim2.new(0, 0, 0, y)
    label.BackgroundTransparency = 1
    label.Text = text
    label.Font = Enum.Font.GothamBold
    label.TextSize = size or 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    themeObject(label, "TextColor3", "Accent")
    return label
end

local function createCustomToggle(parent, text, defaultState, callback, y)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 50)
    container.Position = UDim2.new(0, 0, 0, y or 0)
    container.BorderSizePixel = 0
    container.Parent = parent
    themeObject(container, "BackgroundColor3", "TabBg")
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = container
    local outline = Instance.new("UIStroke")
    outline.Thickness = 1
    outline.Parent = container
    themeObject(outline, "Color", "Stroke")
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -90, 1, 0)
    label.Position = UDim2.new(0, 15, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container
    themeObject(label, "TextColor3", "TextMain")
    local toggleBg = Instance.new("Frame")
    toggleBg.Size = UDim2.new(0, 48, 0, 24)
    toggleBg.Position = UDim2.new(1, -65, 0.5, -12)
    toggleBg.BorderSizePixel = 0
    toggleBg.Parent = container
    toggleBg.BackgroundColor3 = defaultState and Theme.Accent or Color3.fromRGB(60, 70, 90)
    toggleBg:SetAttribute("ThemeAccentToggle", true)
    toggleBg:SetAttribute("IsOn", defaultState)
    local bgCorner = Instance.new("UICorner")
    bgCorner.CornerRadius = UDim.new(1, 0)
    bgCorner.Parent = toggleBg
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 20, 0, 20)
    knob.Position = defaultState and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 2, 0.5, -10)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Parent = toggleBg
    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob
    local state = defaultState
    table.insert(toggleThemeUpdaters, function()
        if toggleBg and toggleBg.Parent then
            toggleBg.BackgroundColor3 = state and Theme.Accent or Color3.fromRGB(60, 70, 90)
        end
    end)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 1, 0)
    button.BackgroundTransparency = 1
    button.Text = ""
    button.Parent = container
    button.MouseButton1Click:Connect(function()
        state = not state
        toggleBg:SetAttribute("IsOn", state)
        TweenService:Create(toggleBg, TweenInfo.new(0.2), {BackgroundColor3 = state and Theme.Accent or Color3.fromRGB(60, 70, 90)}):Play()
        TweenService:Create(knob, TweenInfo.new(0.2), {Position = state and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 2, 0.5, -10)}):Play()
        if callback then callback(state) end
    end)
    return container
end

local function applyFullBrightness()
    if not fullBrightnessEnabled then return end
    pcall(function()
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.fromRGB(190, 190, 190)
        Lighting.OutdoorAmbient = Color3.fromRGB(210, 210, 210)
        Lighting.ExposureCompensation = 0.25
        Lighting.GlobalShadows = false
    end)
end

local function setFullBrightness(enabled)
    if enabled then
        if not originalLighting then
            originalLighting = {
                Brightness = Lighting.Brightness,
                ClockTime = Lighting.ClockTime,
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
                ExposureCompensation = Lighting.ExposureCompensation,
                GlobalShadows = Lighting.GlobalShadows
            }
        end
        fullBrightnessEnabled = true
        applyFullBrightness()
    else
        fullBrightnessEnabled = false
        if originalLighting then
            for property, value in pairs(originalLighting) do
                pcall(function() Lighting[property] = value end)
            end
            originalLighting = nil
        end
    end
end

task.spawn(function()
    while screenGui and screenGui.Parent do
        if fullBrightnessEnabled then
            applyFullBrightness()
        end
        task.wait(0.45)
    end
end)

local chamsRow = createCustomToggle(visualsPage, "Enable Chams", false, function(state)
    chamsEnabled = state
    if state then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and (not showEnemiesOnly or player.Team ~= LocalPlayer.Team) then
                applyChams(player.Character)
            end
        end
    else
        for character in pairs(activeChams) do clearChams(character) end
    end
end, 0)

local chamsPanel = Instance.new("Frame")
chamsPanel.Name = "ChamsAdvancedSettings"
chamsPanel.Size = UDim2.new(1, 0, 0, 0)
chamsPanel.Position = UDim2.new(0, 0, 0, 58)
chamsPanel.ClipsDescendants = true
chamsPanel.BackgroundColor3 = Theme.TabBg
chamsPanel.BorderSizePixel = 0
chamsPanel.Visible = false
chamsPanel.Parent = visualsPage
local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 9)
panelCorner.Parent = chamsPanel
local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Theme.Stroke
panelStroke.Transparency = 0.15
panelStroke.Parent = chamsPanel
themeObject(chamsPanel, "BackgroundColor3", "TabBg")
themeObject(panelStroke, "Color", "Stroke")

local panelTitle = Instance.new("TextLabel")
panelTitle.Size = UDim2.new(1, -24, 0, 20)
panelTitle.Position = UDim2.new(0, 12, 0, 8)
panelTitle.BackgroundTransparency = 1
panelTitle.Text = "CHAMS SETTINGS"
panelTitle.Font = Enum.Font.GothamBold
panelTitle.TextSize = 11
panelTitle.TextXAlignment = Enum.TextXAlignment.Left
panelTitle.Parent = chamsPanel
themeObject(panelTitle, "TextColor3", "Accent")

local palette = {
    Color3.fromRGB(255, 70, 78), Color3.fromRGB(65, 220, 125),
    Color3.fromRGB(55, 165, 245), Color3.fromRGB(245, 205, 75),
    Color3.fromRGB(205, 105, 235), Color3.fromRGB(235, 239, 245)
}

local colorPreviewButton
local activeColorPopup

local function makeColorPickerRow(labelText, y, initialColor, onPick, parentFrame)
    parentFrame = parentFrame or chamsPanel
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 110, 0, 22)
    label.Position = UDim2.new(0, 12, 0, y)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parentFrame
    themeObject(label, "TextColor3", "TextMain")

    local current = Instance.new("TextButton")
    current.Name = labelText .. "ColorButton"
    current.Size = UDim2.new(0, 20, 0, 20)
    current.Position = UDim2.new(0, 118, 0, y + 1)
    current.BackgroundColor3 = initialColor
    current.Text = ""
    current.AutoButtonColor = false
    current.BorderSizePixel = 0
    current.Parent = parentFrame
    current.ZIndex = 5
    local currentCorner = Instance.new("UICorner")
    currentCorner.CornerRadius = UDim.new(1, 0)
    currentCorner.Parent = current
    local currentStroke = Instance.new("UIStroke")
    currentStroke.Color = Color3.new(1, 1, 1)
    currentStroke.Thickness = 2
    currentStroke.Transparency = 0
    currentStroke.Parent = current

    current.MouseButton1Click:Connect(function()
        if activeColorPopup then
            activeColorPopup:Destroy()
            activeColorPopup = nil
        end

        local popup = Instance.new("Frame")
        popup.Name = "ChamsColorPalettePopup"
        local popupTargetSize = UDim2.new(0, 270, 0, 142)
        popup.Size = UDim2.new(0, 220, 0, 112)
        popup.AnchorPoint = Vector2.new(0.5, 0.5)
        popup.Position = UDim2.new(0.5, 0, 0.5, 0)
        popup.BackgroundColor3 = Theme.PanelBg
        popup.BackgroundTransparency = 1
        popup.BorderSizePixel = 0
        popup.ZIndex = 30
        popup.Parent = screenGui
        activeColorPopup = popup
        local popupCorner = Instance.new("UICorner")
        popupCorner.CornerRadius = UDim.new(0, 12)
        popupCorner.Parent = popup
        local popupStroke = Instance.new("UIStroke")
        popupStroke.Color = Theme.Accent
        popupStroke.Thickness = 1.5
        popupStroke.Transparency = 1
        popupStroke.Parent = popup

        local popupTitle = Instance.new("TextLabel")
        popupTitle.Size = UDim2.new(1, -48, 0, 30)
        popupTitle.Position = UDim2.new(0, 14, 0, 8)
        popupTitle.BackgroundTransparency = 1
        popupTitle.Text = "CHOOSE " .. labelText .. " COLOR"
        popupTitle.Font = Enum.Font.GothamBold
        popupTitle.TextSize = 12
        popupTitle.TextXAlignment = Enum.TextXAlignment.Left
        popupTitle.TextColor3 = Theme.TextMain
        popupTitle.ZIndex = 31
        popupTitle.Parent = popup
        popupTitle.Active = true
        popupTitle.Selectable = false

        local popupDragging = false
        local popupDragInput, popupDragStart, popupStartPosition
        popupTitle.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                popupDragging = true
                popupDragInput = input
                popupDragStart = input.Position
                popupStartPosition = popup.Position
            end
        end)
        local popupMoveConnection
        popupMoveConnection = UserInputService.InputChanged:Connect(function(input)
            if popupDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - popupDragStart
                popup.Position = UDim2.new(popupStartPosition.X.Scale, popupStartPosition.X.Offset + delta.X,
                    popupStartPosition.Y.Scale, popupStartPosition.Y.Offset + delta.Y)
            end
        end)
        local popupEndConnection
        popupEndConnection = UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                popupDragging = false
            end
        end)
        popup.Destroying:Connect(function()
            if popupMoveConnection then popupMoveConnection:Disconnect() end
            if popupEndConnection then popupEndConnection:Disconnect() end
        end)

        local function closePalette()
            if activeColorPopup == popup then activeColorPopup = nil end
            popupDragging = false
            if popupMoveConnection then popupMoveConnection:Disconnect() end
            if popupEndConnection then popupEndConnection:Disconnect() end
            local closeTween = TweenService:Create(popup,
                TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                {Size = UDim2.new(0, 220, 0, 112), BackgroundTransparency = 1})
            TweenService:Create(popupStroke, TweenInfo.new(0.12), {Transparency = 1}):Play()
            closeTween:Play()
            closeTween.Completed:Connect(function()
                if popup and popup.Parent then popup:Destroy() end
            end)
        end

        local openTween = TweenService:Create(popup,
            TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            {Size = popupTargetSize, BackgroundTransparency = 0})
        openTween:Play()
        TweenService:Create(popupStroke, TweenInfo.new(0.2), {Transparency = 0}):Play()

        local close = Instance.new("TextButton")
        close.Size = UDim2.new(0, 26, 0, 26)
        close.Position = UDim2.new(1, -34, 0, 7)
        close.BackgroundColor3 = Theme.TabBg
        close.Text = "×"
        close.TextColor3 = Theme.TextSub
        close.Font = Enum.Font.GothamBold
        close.TextSize = 19
        close.BorderSizePixel = 0
        close.ZIndex = 32
        close.Parent = popup
        local closeCorner = Instance.new("UICorner")
        closeCorner.CornerRadius = UDim.new(0, 7)
        closeCorner.Parent = close
        close.MouseButton1Click:Connect(closePalette)

        local swatchHolder = Instance.new("Frame")
        swatchHolder.Size = UDim2.new(1, -28, 0, 72)
        swatchHolder.Position = UDim2.new(0, 14, 0, 48)
        swatchHolder.BackgroundTransparency = 1
        swatchHolder.ZIndex = 31
        swatchHolder.Parent = popup
        local grid = Instance.new("UIGridLayout")
        grid.CellSize = UDim2.new(0, 34, 0, 34)
        grid.CellPadding = UDim2.new(0, 12, 0, 8)
        grid.FillDirectionMaxCells = 3
        grid.SortOrder = Enum.SortOrder.LayoutOrder
        grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
        grid.VerticalAlignment = Enum.VerticalAlignment.Center
        grid.Parent = swatchHolder

        for index, color in ipairs(palette) do
            local swatch = Instance.new("TextButton")
            swatch.Name = "ColorOption" .. index
            swatch.Size = UDim2.new(0, 34, 0, 34)
            swatch.BackgroundColor3 = color
            swatch.Text = ""
            swatch.AutoButtonColor = false
            swatch.BorderSizePixel = 0
            swatch.LayoutOrder = index
            swatch.ZIndex = 32
            swatch.Parent = swatchHolder
            local round = Instance.new("UICorner")
            round.CornerRadius = UDim.new(1, 0)
            round.Parent = swatch
            local edge = Instance.new("UIStroke")
            edge.Color = Color3.new(1, 1, 1)
            edge.Thickness = (current.BackgroundColor3 == color) and 3 or 1
            edge.Transparency = (current.BackgroundColor3 == color) and 0 or 0.65
            edge.Parent = swatch
            swatch.MouseButton1Click:Connect(function()
                current.BackgroundColor3 = color
                onPick(color)
                closePalette()
            end)
        end
    end)

    return current
end

local normalPreview = makeColorPickerRow("NORMAL", 36, normalChamsColor, function(color)
    normalChamsColor = color
    if colorPreviewButton then colorPreviewButton.BackgroundColor3 = color end
end)

createCustomToggle(chamsPanel, "Visible / Invisible Colors", false, function(state)
    visibleInvisibleEnabled = state
end, 68)

local visiblePreview = makeColorPickerRow("VISIBLE", 126, visibleChamsColor, function(color)
    visibleChamsColor = color
end)
local invisiblePreview = makeColorPickerRow("INVISIBLE", 166, invisibleChamsColor, function(color)
    invisibleChamsColor = color
end)

createCustomToggle(chamsPanel, "Show Enemies Only", true, function(state)
    showEnemiesOnly = state
    if chamsEnabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                if not state or player.Team ~= LocalPlayer.Team then
                    applyChams(player.Character)
                else
                    clearChams(player.Character)
                end
            end
        end
    end
end, 202)

local expandButton = Instance.new("TextButton")
expandButton.Name = "ExpandChamsSettings"
expandButton.Size = UDim2.new(0, 30, 0, 30)
expandButton.Position = UDim2.new(1, -105, 0.5, -15)
expandButton.BackgroundTransparency = 1
expandButton.Text = ""
expandButton.Parent = chamsRow
expandButton.ZIndex = 7
local chevron = Instance.new("Frame")
chevron.Name = "Chevron"
chevron.Size = UDim2.new(0, 18, 0, 18)
chevron.Position = UDim2.new(0.5, -9, 0.5, -9)
chevron.BackgroundTransparency = 1
chevron.Parent = expandButton
chevron.ZIndex = 8
local function makeChevronArm(rotation, position)
    local arm = Instance.new("Frame")
    arm.Size = UDim2.new(0, 10, 0, 2)
    arm.Position = position
    arm.AnchorPoint = Vector2.new(0.5, 0.5)
    arm.Rotation = rotation
    arm.BackgroundColor3 = Theme.TextSub
    arm.BorderSizePixel = 0
    arm.Parent = chevron
    arm.ZIndex = 8
    return arm
end
makeChevronArm(45, UDim2.new(0, 6, 0, 9))
makeChevronArm(-45, UDim2.new(1, -6, 0, 9))

colorPreviewButton = Instance.new("TextButton")
colorPreviewButton.Name = "ChamsColorPreview"
colorPreviewButton.Size = UDim2.new(0, 20, 0, 20)
colorPreviewButton.Position = UDim2.new(1, -135, 0.5, -10)
colorPreviewButton.BackgroundColor3 = normalChamsColor
colorPreviewButton.Text = ""
colorPreviewButton.BorderSizePixel = 0
colorPreviewButton.Parent = chamsRow
colorPreviewButton.ZIndex = 7
local previewRound = Instance.new("UICorner")
previewRound.CornerRadius = UDim.new(1, 0)
previewRound.Parent = colorPreviewButton
local previewEdge = Instance.new("UIStroke")
previewEdge.Color = Color3.new(1,1,1)
previewEdge.Transparency = 0.25
previewEdge.Parent = colorPreviewButton

local panelExpanded = false
local panelTween
local brightnessRow
local brightnessRow

local function updateVisualsWindowLayout()
    local brightnessY = panelExpanded and 324 or 68
    if brightnessRow then
        brightnessRow.Position = UDim2.new(0, 0, 0, brightnessY)
    end
    local windowHeight = panelExpanded and 514 or 360
    setMainWindowHeight(windowHeight, false)
end

local function toggleChamsPanel()
    panelExpanded = not panelExpanded
    if panelTween then panelTween:Cancel() end
    chamsPanel.Visible = true
    local panelHeight = panelExpanded and 256 or 0
    panelTween = TweenService:Create(chamsPanel,
        TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        {Size = UDim2.new(1, 0, 0, panelHeight)})
    panelTween:Play()
    updateVisualsWindowLayout()
    TweenService:Create(chevron,
        TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        {Rotation = panelExpanded and 180 or 0}):Play()
    if not panelExpanded then
        task.delay(0.3, function()
            if not panelExpanded then chamsPanel.Visible = false end
        end)
    end
end
expandButton.MouseButton1Click:Connect(toggleChamsPanel)
colorPreviewButton.MouseButton1Click:Connect(toggleChamsPanel)

brightnessRow = createCustomToggle(visualsPage, "FullBrightness", false, function(state)
    fullBrightnessEnabled = state
    setFullBrightness(state)
end, 68)

local aimPanelExpanded = false
local aimPanelTween
local aimRow = createCustomToggle(combatPage, "Enable Aim", false, function(state)
    aimEnabled = state
end, 0)
aimRow.Name = "AimToggleRow"

local aimExpandButton = Instance.new("TextButton")
aimExpandButton.Name = "ExpandAimSettings"
aimExpandButton.Size = UDim2.new(0, 30, 0, 30)
aimExpandButton.Position = UDim2.new(1, -105, 0.5, -15)
aimExpandButton.BackgroundTransparency = 1
aimExpandButton.Text = ""
aimExpandButton.Parent = aimRow
aimExpandButton.ZIndex = 8

local aimChevron = Instance.new("Frame")
aimChevron.Name = "Chevron"
aimChevron.Size = UDim2.new(0, 18, 0, 18)
aimChevron.Position = UDim2.new(0.5, -9, 0.5, -9)
aimChevron.BackgroundTransparency = 1
aimChevron.Parent = aimExpandButton
aimChevron.ZIndex = 9

local function makeAimChevronArm(rotation, position)
    local arm = Instance.new("Frame")
    arm.Size = UDim2.new(0, 10, 0, 2)
    arm.Position = position
    arm.AnchorPoint = Vector2.new(0.5, 0.5)
    arm.Rotation = rotation
    arm.BackgroundColor3 = Theme.TextSub
    arm.BorderSizePixel = 0
    arm.Parent = aimChevron
    arm.ZIndex = 9
end
makeAimChevronArm(45, UDim2.new(0, 6, 0, 9))
makeAimChevronArm(-45, UDim2.new(1, -6, 0, 9))

aimPanel = Instance.new("Frame")
aimPanel.Name = "AimAdvancedSettings"
aimPanel.Size = UDim2.new(1, 0, 0, 0)
aimPanel.Position = UDim2.new(0, 0, 0, 56)
aimPanel.BackgroundColor3 = Theme.TabBg
aimPanel.BorderSizePixel = 0
aimPanel.ClipsDescendants = true
aimPanel.Visible = false
aimPanel.Parent = combatPage
themeObject(aimPanel, "BackgroundColor3", "TabBg")
local aimPanelCorner = Instance.new("UICorner")
aimPanelCorner.CornerRadius = UDim.new(0, 9)
aimPanelCorner.Parent = aimPanel
local aimPanelStroke = Instance.new("UIStroke")
aimPanelStroke.Color = Theme.Stroke
aimPanelStroke.Transparency = 0.15
aimPanelStroke.Parent = aimPanel
themeObject(aimPanelStroke, "Color", "Stroke")

local aimPanelTitle = Instance.new("TextLabel")
aimPanelTitle.Size = UDim2.new(1, -24, 0, 20)
aimPanelTitle.Position = UDim2.new(0, 12, 0, 8)
aimPanelTitle.BackgroundTransparency = 1
aimPanelTitle.Text = "AIM ADVANCED SETTINGS"
aimPanelTitle.Font = Enum.Font.GothamBold
aimPanelTitle.TextSize = 11
aimPanelTitle.TextXAlignment = Enum.TextXAlignment.Left
aimPanelTitle.Parent = aimPanel
themeObject(aimPanelTitle, "TextColor3", "Accent")

createCustomToggle(aimPanel, "Check Walls", true, function(state)
    aimCheckWalls = state
end, 38)

createCustomToggle(aimPanel, "Always On", false, function(state)
    aimAlwaysOn = state
end, 92)

local bodyPartLabel = Instance.new("TextLabel")
bodyPartLabel.Size = UDim2.new(0, 110, 0, 22)
bodyPartLabel.Position = UDim2.new(0, 12, 0, 152)
bodyPartLabel.BackgroundTransparency = 1
bodyPartLabel.Text = "Target part"
bodyPartLabel.Font = Enum.Font.GothamSemibold
bodyPartLabel.TextSize = 11
bodyPartLabel.TextXAlignment = Enum.TextXAlignment.Left
bodyPartLabel.Parent = aimPanel
themeObject(bodyPartLabel, "TextColor3", "TextMain")

local bodyPartButton = Instance.new("TextButton")
bodyPartButton.Name = "AimBodyPartDropdown"
bodyPartButton.Size = UDim2.new(0, 178, 0, 30)
bodyPartButton.Position = UDim2.new(0, 118, 0, 148)
bodyPartButton.BackgroundColor3 = Theme.PanelBg
bodyPartButton.BorderSizePixel = 0
bodyPartButton.Text = "  Head"
bodyPartButton.Font = Enum.Font.GothamMedium
bodyPartButton.TextSize = 11
bodyPartButton.TextXAlignment = Enum.TextXAlignment.Left
bodyPartButton.TextColor3 = Theme.TextMain
bodyPartButton.Parent = aimPanel
themeObject(bodyPartButton, "BackgroundColor3", "PanelBg")
themeObject(bodyPartButton, "TextColor3", "TextMain")
local bodyButtonCorner = Instance.new("UICorner")
bodyButtonCorner.CornerRadius = UDim.new(0, 7)
bodyButtonCorner.Parent = bodyPartButton
local bodyButtonStroke = Instance.new("UIStroke")
bodyButtonStroke.Color = Theme.Stroke
bodyButtonStroke.Parent = bodyPartButton
themeObject(bodyButtonStroke, "Color", "Stroke")

local bodyPartList = Instance.new("Frame")
bodyPartList.Name = "AimBodyPartOptions"
bodyPartList.Size = UDim2.new(0, 178, 0, 116)
bodyPartList.Position = UDim2.new(0, 118, 0, 182)
bodyPartList.BackgroundColor3 = Theme.PanelBg
bodyPartList.BorderSizePixel = 0
bodyPartList.Visible = false
bodyPartList.ZIndex = 30
bodyPartList.Parent = aimPanel
themeObject(bodyPartList, "BackgroundColor3", "PanelBg")
local bodyListCorner = Instance.new("UICorner")
bodyListCorner.CornerRadius = UDim.new(0, 7)
bodyListCorner.Parent = bodyPartList
local bodyListLayout = Instance.new("UIListLayout")
bodyListLayout.Padding = UDim.new(0, 2)
bodyListLayout.SortOrder = Enum.SortOrder.LayoutOrder
bodyListLayout.Parent = bodyPartList
local bodyPartOptions = {"Head", "Torso", "Legs", "Arms"}
for index, partName in ipairs(bodyPartOptions) do
    local option = Instance.new("TextButton")
    option.Name = "AimPart_" .. partName
    option.Size = UDim2.new(1, -6, 0, 27)
    option.Position = UDim2.new(0, 3, 0, 0)
    option.BackgroundColor3 = Theme.TabBg
    option.BorderSizePixel = 0
    option.Text = "  " .. partName
    option.TextXAlignment = Enum.TextXAlignment.Left
    option.TextColor3 = Theme.TextMain
    option.Font = Enum.Font.GothamMedium
    option.TextSize = 11
    option.LayoutOrder = index
    option.ZIndex = 31
    option.Parent = bodyPartList
    themeObject(option, "BackgroundColor3", "TabBg")
    themeObject(option, "TextColor3", "TextMain")
    local optionCorner = Instance.new("UICorner")
    optionCorner.CornerRadius = UDim.new(0, 5)
    optionCorner.Parent = option
    option.MouseButton1Click:Connect(function()
        aimBodyGroup = partName
        bodyPartButton.Text = "  " .. partName
        bodyPartList.Visible = false
    end)
end
local bodyPartChevron = Instance.new("TextLabel")
bodyPartChevron.Name = "DropdownChevron"
bodyPartChevron.Size = UDim2.new(0, 20, 1, 0)
bodyPartChevron.Position = UDim2.new(1, -24, 0, 0)
bodyPartChevron.BackgroundTransparency = 1
bodyPartChevron.Text = "v"
bodyPartChevron.Font = Enum.Font.GothamBold
bodyPartChevron.TextSize = 12
bodyPartChevron.TextColor3 = Theme.TextSub
bodyPartChevron.Parent = bodyPartButton
bodyPartButton.MouseButton1Click:Connect(function()
    bodyPartList.Visible = not bodyPartList.Visible
    bodyPartChevron.Text = bodyPartList.Visible and "^" or "v"
end)

local function makeAimSlider(labelText, y, minValue, maxValue, initialValue, suffix, callback)
    local holder = Instance.new("Frame")
    holder.Name = "Aim" .. labelText:gsub("%s+", "") .. "Slider"
    holder.Size = UDim2.new(1, -24, 0, 48)
    holder.Position = UDim2.new(0, 12, 0, y)
    holder.BackgroundTransparency = 1
    holder.Parent = aimPanel

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -108, 0, 18)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = holder
    themeObject(label, "TextColor3", "TextMain")

    local valueContainer = Instance.new("Frame")
    valueContainer.Name = "ValueContainer"
    valueContainer.Size = UDim2.new(0, 92, 0, 20)
    valueContainer.Position = UDim2.new(1, -92, 0, -1)
    valueContainer.BackgroundColor3 = Theme.PanelBg
    valueContainer.BackgroundTransparency = 0.15
    valueContainer.BorderSizePixel = 0
    valueContainer.Parent = holder
    themeObject(valueContainer, "BackgroundColor3", "PanelBg")
    local valueCorner = Instance.new("UICorner")
    valueCorner.CornerRadius = UDim.new(0, 5)
    valueCorner.Parent = valueContainer

    local valueLabel = Instance.new("TextBox")
    valueLabel.Name = "EditableValue"
    valueLabel.Size = UDim2.new(0, 49, 1, 0)
    valueLabel.Position = UDim2.new(0, 0, 0, 0)
    valueLabel.BackgroundTransparency = 1
    valueLabel.BorderSizePixel = 0
    valueLabel.ClearTextOnFocus = false
    valueLabel.TextEditable = true
    valueLabel.Font = Enum.Font.GothamMedium
    valueLabel.TextSize = 11
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Text = tostring(initialValue)
    valueLabel.Parent = valueContainer
    themeObject(valueLabel, "TextColor3", "TextSub")
    local valuePadding = Instance.new("UIPadding")
    valuePadding.PaddingRight = UDim.new(0, 3)
    valuePadding.Parent = valueLabel

    local unitLabel = Instance.new("TextLabel")
    unitLabel.Name = "UnitLabel"
    unitLabel.Size = UDim2.new(0, 40, 1, 0)
    unitLabel.Position = UDim2.new(0, 51, 0, 0)
    unitLabel.BackgroundTransparency = 1
    unitLabel.Active = false
    unitLabel.Selectable = false
    unitLabel.Text = (suffix or ""):gsub("%s+", "")
    unitLabel.Font = Enum.Font.GothamMedium
    unitLabel.TextSize = 10
    unitLabel.TextXAlignment = Enum.TextXAlignment.Left
    unitLabel.Parent = valueContainer
    themeObject(unitLabel, "TextColor3", "TextSub")

    local track = Instance.new("TextButton")
    track.Size = UDim2.new(1, 0, 0, 7)
    track.Position = UDim2.new(0, 0, 0, 29)
    track.Text = ""
    track.AutoButtonColor = false
    track.BorderSizePixel = 0
    track.BackgroundColor3 = Color3.fromRGB(55, 65, 84)
    track.Parent = holder
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = track

    local fill = Instance.new("Frame")
    fill.BorderSizePixel = 0
    fill.BackgroundColor3 = Theme.Accent
    fill.Size = UDim2.new((initialValue - minValue) / (maxValue - minValue), 0, 1, 0)
    fill.Parent = track
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 13, 0, 13)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((initialValue - minValue) / (maxValue - minValue), 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Parent = track
    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

    local currentValue = initialValue
    local draggingSlider = false
    local function setValue(value)
        value = math.clamp(math.floor(value + 0.5), minValue, maxValue)
        currentValue = value
        local progress = (value - minValue) / (maxValue - minValue)
        fill.Size = UDim2.new(progress, 0, 1, 0)
        knob.Position = UDim2.new(progress, 0, 0.5, 0)
        valueLabel.Text = tostring(value)
        callback(value)
    end
    local function setFromX(x)
        local ratio = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        setValue(minValue + (maxValue - minValue) * ratio)
    end

    valueLabel.FocusLost:Connect(function()
        local typed = tonumber(valueLabel.Text)
        if typed then
            setValue(typed)
        else
            valueLabel.Text = tostring(currentValue)
        end
    end)
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = false
        end
    end)
end

makeAimSlider("FOV", 190, 30, 500, aimFOV, " px", function(value) aimFOV = value end)
makeAimSlider("Max distance", 250, 100, 2000, aimMaxDistance, " studs", function(value) aimMaxDistance = value end)
makeAimSlider("Aim strength", 310, 40, 100, 98, "%", function(value)
    aimSmoothing = value / 100
end)

local showFOVCircle = false
createCustomToggle(aimPanel, "Show FOV", false, function(state)
    showFOVCircle = state
end, 368)

local fovCircleStroke
local fovColorButton = makeColorPickerRow("FOV COLOR", 426, aimFOVColor, function(color)
    aimFOVColor = color
    if fovCircleStroke then fovCircleStroke.Color = color end
end, aimPanel)

aimExpandButton.MouseButton1Click:Connect(function()
    aimPanelExpanded = not aimPanelExpanded
    if aimPanelTween then aimPanelTween:Cancel() end
    aimPanel.Visible = true
    aimPanelTween = TweenService:Create(aimPanel,
        TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        {Size = UDim2.new(1, 0, 0, aimPanelExpanded and 476 or 0)})
    aimPanelTween:Play()
    local combatHeight = aimPanelExpanded and 670 or 360
    setMainWindowHeight(combatHeight, false)
    TweenService:Create(aimChevron,
        TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        {Rotation = aimPanelExpanded and 180 or 0}):Play()
    if not aimPanelExpanded then bodyPartList.Visible = false end
    if not aimPanelExpanded then
        task.delay(0.3, function()
            if not aimPanelExpanded then aimPanel.Visible = false end
        end)
    end
end)

makeLabel(settingsPage, "MENU APPEARANCE", 65, 20, 11)
local themeRow = Instance.new("Frame")
themeRow.Size = UDim2.new(1, 0, 0, 104)
themeRow.Position = UDim2.new(0, 0, 0, 91)
themeRow.BackgroundTransparency = 1
themeRow.Parent = settingsPage
local themeGrid = Instance.new("UIGridLayout")
themeGrid.CellSize = UDim2.new(0.5, -5, 0, 44)
themeGrid.CellPadding = UDim2.new(0, 8, 0, 8)
themeGrid.SortOrder = Enum.SortOrder.LayoutOrder
themeGrid.Parent = themeRow
local themeButtons = {
    {name = "Blue", description = "Ocean", color = themes.Blue.Accent},
    {name = "Red", description = "Crimson", color = themes.Red.Accent},
    {name = "Green", description = "Emerald", color = themes.Green.Accent},
    {name = "Purple", description = "Violet", color = themes.Purple.Accent}
}
for index, info in ipairs(themeButtons) do
    local button = Instance.new("TextButton")
    button.Name = "Theme_" .. info.name
    button.Size = UDim2.new(0, 150, 0, 44)
    button.BackgroundColor3 = Theme.TabActive
    button.Text = ""
    button.BorderSizePixel = 0
    button.LayoutOrder = index
    button.AutoButtonColor = false
    button.Parent = themeRow
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = button
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Color = info.color
    stroke.Transparency = 0.25
    stroke.Parent = button
    local marker = Instance.new("Frame")
    marker.Name = "ThemeMarker"
    marker.Size = UDim2.new(0, 5, 0, 22)
    marker.Position = UDim2.new(0, 9, 0.5, -11)
    marker.BackgroundColor3 = info.color
    marker.BorderSizePixel = 0
    marker.Parent = button
    local markerCorner = Instance.new("UICorner")
    markerCorner.CornerRadius = UDim.new(1, 0)
    markerCorner.Parent = marker
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "ThemeName"
    nameLabel.Size = UDim2.new(1, -62, 0, 19)
    nameLabel.Position = UDim2.new(0, 23, 0, 5)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = info.name
    nameLabel.Font = Enum.Font.GothamSemibold
    nameLabel.TextSize = 12
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.TextColor3 = Theme.TextMain
    nameLabel.Parent = button
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "ThemeStatus"
    statusLabel.Size = UDim2.new(1, -62, 0, 13)
    statusLabel.Position = UDim2.new(0, 23, 0, 24)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = info.name == selectedThemeName and "SELECTED" or "SELECT"
    statusLabel.Font = Enum.Font.GothamMedium
    statusLabel.TextSize = 8
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.TextColor3 = Theme.TextSub
    statusLabel.Parent = button
    themeOptionButtons[info.name] = button
    button.MouseButton1Click:Connect(function()
        applyTheme(info.name)
    end)
end
applyTheme("Blue")

local creditsTitle = Instance.new("TextLabel")
creditsTitle.Size = UDim2.new(1, 0, 0, 30)
creditsTitle.Position = UDim2.new(0, 0, 0, 10)
creditsTitle.BackgroundTransparency = 1
creditsTitle.Text = "HOME DEFENSE"
creditsTitle.Font = Enum.Font.GothamBlack
creditsTitle.TextSize = 22
creditsTitle.Parent = creditsPage
themeObject(creditsTitle, "TextColor3", "Accent")
local creditsInfo = Instance.new("TextLabel")
creditsInfo.Size = UDim2.new(1, 0, 0, 140)
creditsInfo.Position = UDim2.new(0, 0, 0, 50)
creditsInfo.BackgroundTransparency = 1
creditsInfo.Text = "Created by ykue and his team\n\nLead Developer: ykue\nUI / UX Design: ykue\nScripting: ykue & Team\n\nSpecial thanks to the community and testers."
creditsInfo.Font = Enum.Font.GothamMedium
creditsInfo.TextSize = 13
creditsInfo.TextXAlignment = Enum.TextXAlignment.Left
creditsInfo.TextYAlignment = Enum.TextYAlignment.Top
creditsInfo.Parent = creditsPage
themeObject(creditsInfo, "TextColor3", "TextSub")

local changeLogScroll = Instance.new("ScrollingFrame")
changeLogScroll.Name = "ChangeLogScroll"
changeLogScroll.Size = UDim2.new(1, 0, 1, 0)
changeLogScroll.Position = UDim2.new(0, 0, 0, 0)
changeLogScroll.BackgroundTransparency = 1
changeLogScroll.BorderSizePixel = 0
changeLogScroll.ScrollBarThickness = 4
changeLogScroll.ScrollingDirection = Enum.ScrollingDirection.Y
changeLogScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
changeLogScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
changeLogScroll.Parent = changeLogPage

local changeLog = Instance.new("TextLabel")
changeLog.Name = "ChangeLogText"
changeLog.Size = UDim2.new(1, -12, 0, 0)
changeLog.AutomaticSize = Enum.AutomaticSize.Y
changeLog.Position = UDim2.new(0, 0, 0, 0)
changeLog.BackgroundTransparency = 1
changeLog.Text = [[WHAT'S NEW · VERSION 1.5 Realese

[EN]
- Added Aim to the Combat tab with Always On and hold-to-aim modes.
- Added Check Walls and target-part selection (Head, Torso, Legs, Arms).
- Added adjustable FOV, optional FOV circle, and maximum target distance.
- Added editable Aim strength (40–100%).
- Improved menu stability and fixed layout issues.

[RU]
- Добавлен Aim во вкладку Combat с режимами Always On и наведения при удержании кнопки.
- Добавлены Check Walls и выбор части тела (голова, торс, ноги, руки).
- Добавлены настройка FOV, отдельное отображение круга FOV и максимальная дистанция.
- Добавлена настройка силы Aim с ручным вводом значения от 40 до 100%.
- Улучшена стабильность меню и исправлены проблемы с расположением элементов.]]
changeLog.Font = Enum.Font.GothamMedium
changeLog.TextSize = 13
changeLog.TextXAlignment = Enum.TextXAlignment.Left
changeLog.TextYAlignment = Enum.TextYAlignment.Top
changeLog.TextWrapped = true
changeLog.Parent = changeLogScroll
themeObject(changeLog, "TextColor3", "TextSub")

local function resizeChangeLogContent()
    local width = math.max(changeLogScroll.AbsoluteSize.X - 16, 120)
    local measured = TextService:GetTextSize(
        changeLog.Text,
        changeLog.TextSize,
        changeLog.Font,
        Vector2.new(width, 100000)
    )
    local contentHeight = math.ceil(measured.Y) + 18
    changeLog.Size = UDim2.new(1, -12, 0, contentHeight)
    changeLog.AutomaticSize = Enum.AutomaticSize.None
    changeLogScroll.CanvasSize = UDim2.new(0, 0, 0, contentHeight + 8)
end
changeLogScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeChangeLogContent)
task.defer(resizeChangeLogContent)

local function switchTab(page)
    visualsPage.Visible = page == "visuals"
    combatPage.Visible = page == "combat"
    settingsPage.Visible = page == "settings"
    creditsPage.Visible = page == "credits"
    changeLogPage.Visible = page == "changelog"

    if page == "visuals" then
        if panelTween then panelTween:Cancel() end
        chamsPanel.Visible = panelExpanded
        chamsPanel.Size = UDim2.new(1, 0, 0, panelExpanded and 256 or 0)
        if chevron then chevron.Rotation = panelExpanded and 180 or 0 end
        local h = panelExpanded and 514 or 360
        setMainWindowHeight(h, true)
        if brightnessRow then brightnessRow.Position = UDim2.new(0, 0, 0, panelExpanded and 324 or 68) end
    elseif page == "combat" then
        if aimPanelTween then aimPanelTween:Cancel() end
        aimPanel.Visible = aimPanelExpanded
        aimPanel.Size = UDim2.new(1, 0, 0, aimPanelExpanded and 460 or 0)
        aimChevron.Rotation = aimPanelExpanded and 180 or 0
        local h = aimPanelExpanded and 730 or 360
        setMainWindowHeight(h, true)
    else
        setMainWindowHeight(360, true)
    end

    local tabs = {
        {visualsTab, "visuals"}, {combatTab, "combat"}, {settingsTab, "settings"},
        {creditsTab, "credits"}, {changeLogTab, "changelog"}
    }
    for _, entry in ipairs(tabs) do
        local active = entry[2] == page
        entry[1].BackgroundColor3 = active and Theme.TabActive or Theme.TabBg
        entry[1].TextColor3 = active and Theme.TextMain or Theme.TextSub
    end
end
visualsTab.MouseButton1Click:Connect(function() switchTab("visuals") end)
combatTab.MouseButton1Click:Connect(function() switchTab("combat") end)
settingsTab.MouseButton1Click:Connect(function() switchTab("settings") end)
creditsTab.MouseButton1Click:Connect(function() switchTab("credits") end)
changeLogTab.MouseButton1Click:Connect(function() switchTab("changelog") end)
switchTab("visuals")

function clearChams(character)
    local highlight = activeChams[character]
    if highlight then
        if highlight.Parent then highlight:Destroy() end
        activeChams[character] = nil
    end
end
function applyChams(character)
    if not character or not character.Parent or activeChams[character] then return end
    local highlight = Instance.new("Highlight")
    highlight.Name = "RHD_Chams"
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = normalChamsColor
    highlight.FillTransparency = 0.5
    highlight.OutlineColor = normalChamsColor
    highlight.OutlineTransparency = 0
    highlight.Adornee = character
    highlight.Parent = character
    activeChams[character] = highlight
end

local visibilityAccumulator = 0
RunService.Heartbeat:Connect(function(dt)
    if not chamsEnabled then return end
    visibilityAccumulator += dt
    if visibilityAccumulator < 0.12 then return end
    visibilityAccumulator = 0

    local camera = workspace.CurrentCamera
    if not camera then return end
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.IgnoreWater = true

    for character, highlight in pairs(activeChams) do
        if not character.Parent or not highlight.Parent then
            activeChams[character] = nil
        else
            local targetPart = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
            if targetPart then
                local chosenColor = normalChamsColor
                if visibleInvisibleEnabled then
                    rayParams.FilterDescendantsInstances = {LocalPlayer.Character, character}
                    local direction = targetPart.Position - camera.CFrame.Position
                    local hit = workspace:Raycast(camera.CFrame.Position, direction, rayParams)
                    local isVisible = hit == nil
                    chosenColor = isVisible and visibleChamsColor or invisibleChamsColor
                end
                highlight.FillColor = chosenColor
                highlight.OutlineColor = chosenColor
            end
        end
    end
end)

local function getAimParts(character)
    local namesByGroup = {
        Head = {"Head"},
        Torso = {"UpperTorso", "Torso", "HumanoidRootPart"},
        Legs = {"LeftUpperLeg", "RightUpperLeg", "Left Leg", "Right Leg", "LeftLowerLeg", "RightLowerLeg"},
        Arms = {"LeftUpperArm", "RightUpperArm", "Left Arm", "Right Arm", "LeftLowerArm", "RightLowerArm"}
    }
    local result = {}
    for _, name in ipairs(namesByGroup[aimBodyGroup] or namesByGroup.Head) do
        local part = character:FindFirstChild(name)
        if part and part:IsA("BasePart") then table.insert(result, part) end
    end
    return result
end

local function isAimTargetVisible(camera, character, targetPart)
    local origin = camera.CFrame.Position
    local direction = targetPart.Position - origin
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
    params.FilterDescendantsInstances = {LocalPlayer.Character, character}
    local result = workspace:Raycast(origin, direction, params)
    return result == nil
end

local fovCircle = Instance.new("Frame")
fovCircle.Name = "AimFOVCircle"
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Size = UDim2.new(0, aimFOV * 2, 0, aimFOV * 2)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.BackgroundTransparency = 1
fovCircle.BorderSizePixel = 0
fovCircle.Visible = false
fovCircle.Active = false
fovCircle.ZIndex = 2
fovCircle.Parent = screenGui
local fovCircleCorner = Instance.new("UICorner")
fovCircleCorner.CornerRadius = UDim.new(1, 0)
fovCircleCorner.Parent = fovCircle
fovCircleStroke = Instance.new("UIStroke")
fovCircleStroke.Thickness = 1.5
fovCircleStroke.Transparency = 0.12
fovCircleStroke.Color = aimFOVColor
fovCircleStroke.Parent = fovCircle

RunService:BindToRenderStep("RHD_AimAssist_v15", Enum.RenderPriority.Camera.Value + 1, function(dt)
    local camera = workspace.CurrentCamera
    if camera then
        fovCircle.Size = UDim2.new(0, aimFOV * 2, 0, aimFOV * 2)
        fovCircle.Position = UDim2.new(0, camera.ViewportSize.X * 0.5, 0, camera.ViewportSize.Y * 0.5)
        fovCircle.Visible = showFOVCircle
    else
        fovCircle.Visible = false
    end
    if not aimEnabled then return end
    if not aimAlwaysOn and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
    local camera = workspace.CurrentCamera
    if not camera or (camera.CameraType ~= Enum.CameraType.Custom and camera.CameraType ~= Enum.CameraType.Follow) then return end

    local viewport = camera.ViewportSize
    local screenCenter = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
    local bestPart, bestDistance = nil, math.huge

    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local rootPart = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso"))
        if player ~= LocalPlayer and character and character.Parent and humanoid and humanoid.Health > 0 and rootPart then
            if (not showEnemiesOnly or player.Team ~= LocalPlayer.Team)
                and (rootPart.Position - camera.CFrame.Position).Magnitude <= aimMaxDistance then
                for _, part in ipairs(getAimParts(character)) do
                    if part.Parent == character then
                    local screenPoint, onScreen = camera:WorldToViewportPoint(part.Position)
                    if onScreen and screenPoint.Z > 0 then
                        local distance = (Vector2.new(screenPoint.X, screenPoint.Y) - screenCenter).Magnitude
                        if distance <= aimFOV and distance < bestDistance then
                            local visible = true
                            if aimCheckWalls then visible = isAimTargetVisible(camera, player.Character, part) end
                            if visible then
                                bestDistance = distance
                                bestPart = part
                            end
                        end
                    end
                    end
                end
            end
        end
    end

    if bestPart then
        local desired = CFrame.lookAt(camera.CFrame.Position, bestPart.Position)
        local alpha = 1 - math.pow(1 - math.clamp(aimSmoothing, 0.40, 1), math.max(dt * 60, 0.01))
        camera.CFrame = camera.CFrame:Lerp(desired, alpha)
    end
end)

local function onCharacterAdded(player, character)
    if player == LocalPlayer then return end
    character:WaitForChild("Humanoid", 5)
    task.wait(0.35)
    if chamsEnabled and (not showEnemiesOnly or player.Team ~= LocalPlayer.Team) then
        applyChams(character)
    end
end
local function onPlayerAdded(player)
    if player == LocalPlayer then return end
    player.CharacterAdded:Connect(function(character)
        onCharacterAdded(player, character)
    end)
    if player.Character and chamsEnabled and (not showEnemiesOnly or player.Team ~= LocalPlayer.Team) then
        applyChams(player.Character)
    end
end
for _, player in ipairs(Players:GetPlayers()) do onPlayerAdded(player) end
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(function(player)
    if player.Character then clearChams(player.Character) end
end)

local dragging = false
local dragStart, startPosition
local function updateDrag(input)
    local delta = input.Position - dragStart
    local position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
        startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    mainFrame.Position = position
    shadow.Position = mainFrame.Position + UDim2.new(0, -5, 0, -5)
end
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = mainFrame.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        updateDrag(input)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

closeButton.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
    shadow.Visible = false
end)
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.RightShift then
        mainFrame.Visible = not mainFrame.Visible
        shadow.Visible = mainFrame.Visible
    end
end)

screenGui.Destroying:Connect(function()
    pcall(function() RunService:UnbindFromRenderStep("RHD_AimAssist_v15") end)
    if fullBrightnessEnabled then setFullBrightness(false) end
    for character in pairs(activeChams) do clearChams(character) end
end)
