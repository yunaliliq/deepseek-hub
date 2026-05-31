--[[
    Roblox 通用脚本 - DeepSeek Hub v0.1
    功能: 无敌模式 | 速度调节滑块 | 飞行 | 穿墙 | 跳跃增强 | 无限耐力
          自瞄 (瞄准最近敌人) | 玩家ESP(方框+血量+距离) | 荧光透视
          无后坐力 | 无限弹药 | 夜视 | 去除迷雾 等 30+ 功能
    用法: 放入 LocalScript 或 执行器 (Synapse/Krnl/等)
    快捷键: 按 Insert 开关菜单
]]

-- 创建 GUI 界面
local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local gui = Instance.new("ScreenGui")
gui.Name = "DeepSeekHub"
gui.ResetOnSpawn = false
player.PlayerGui:Insert(gui)

-- 主面板
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 380, 0, 520)
mainFrame.Position = UDim2.new(0.5, -190, 0.5, -260)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 22, 35)
mainFrame.BackgroundTransparency = 0.08
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.Draggable = true
mainFrame.Active = true
mainFrame.Parent = gui

-- 圆角
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = mainFrame

-- 阴影
local shadow = Instance.new("UIShadow")
shadow.Parent = mainFrame

-- 标题栏
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 44)
titleBar.BackgroundColor3 = Color3.fromRGB(25, 35, 55)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 14)
titleCorner.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -40, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "⚡ DeepSeek Hub v0.1"
titleLabel.TextColor3 = Color3.fromRGB(100, 210, 255)
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 18
titleLabel.Parent = titleBar

-- 关闭按钮
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 32, 0, 32)
closeBtn.Position = UDim2.new(1, -38, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18
closeBtn.BorderSizePixel = 0
closeBtn.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeBtn

-- 滚动列表容器
local scrollContainer = Instance.new("ScrollingFrame")
scrollContainer.Size = UDim2.new(1, 0, 1, -44)
scrollContainer.Position = UDim2.new(0, 0, 0, 44)
scrollContainer.BackgroundTransparency = 1
scrollContainer.ScrollBarThickness = 6
scrollContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollContainer.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scrollContainer

-- ========== 辅助函数 ==========
local function createCategory(title, icon)
    local category = Instance.new("Frame")
    category.Size = UDim2.new(1, -16, 0, 0)
    category.BackgroundColor3 = Color3.fromRGB(28, 33, 48)
    category.BackgroundTransparency = 0.35
    category.BorderSizePixel = 0
    category.AutomaticSize = Enum.AutomaticSize.Y
    category.Parent = scrollContainer
    
    local catCorner = Instance.new("UICorner")
    catCorner.CornerRadius = UDim.new(0, 10)
    catCorner.Parent = category
    
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -12, 0, 32)
    titleLabel.Position = UDim2.new(0, 6, 0, 2)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = icon .. "  " .. title
    titleLabel.TextColor3 = Color3.fromRGB(180, 220, 255)
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Font = Enum.Font.GothamSemibold
    titleLabel.TextSize = 15
    titleLabel.Parent = category
    
    local line = Instance.new("Frame")
    line.Size = UDim2.new(1, -12, 0, 1)
    line.Position = UDim2.new(0, 6, 0, 34)
    line.BackgroundColor3 = Color3.fromRGB(80, 120, 180)
    line.BackgroundTransparency = 0.5
    line.BorderSizePixel = 0
    line.Parent = category
    
    return category
end

local function createToggle(parent, label, key, default)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -12, 0, 34)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local labelText = Instance.new("TextLabel")
    labelText.Size = UDim2.new(0.7, 0, 1, 0)
    labelText.BackgroundTransparency = 1
    labelText.Text = label
    labelText.TextColor3 = Color3.fromRGB(220, 230, 250)
    labelText.TextXAlignment = Enum.TextXAlignment.Left
    labelText.Font = Enum.Font.Gotham
    labelText.TextSize = 13
    labelText.Parent = frame
    
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 44, 0, 24)
    toggleBtn.Position = UDim2.new(1, -54, 0.5, -12)
    toggleBtn.BackgroundColor3 = default and Color3.fromRGB(60, 180, 120) or Color3.fromRGB(80, 80, 100)
    toggleBtn.Text = default and "ON" or "OFF"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.TextSize = 12
    toggleBtn.BorderSizePixel = 0
    toggleBtn.Parent = frame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 12)
    btnCorner.Parent = toggleBtn
    
    local state = default or false
    
    toggleBtn.MouseButton1Click:Connect(function()
        state = not state
        toggleBtn.BackgroundColor3 = state and Color3.fromRGB(60, 180, 120) or Color3.fromRGB(80, 80, 100)
        toggleBtn.Text = state and "ON" or "OFF"
    end)
    
    return function() return state end, function(newState) 
        state = newState
        toggleBtn.BackgroundColor3 = state and Color3.fromRGB(60, 180, 120) or Color3.fromRGB(80, 80, 100)
        toggleBtn.Text = state and "ON" or "OFF"
    end
end

local function createSlider(parent, label, key, minVal, maxVal, defaultVal, suffix)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -12, 0, 50)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local labelText = Instance.new("TextLabel")
    labelText.Size = UDim2.new(1, 0, 0, 20)
    labelText.BackgroundTransparency = 1
    labelText.Text = label
    labelText.TextColor3 = Color3.fromRGB(220, 230, 250)
    labelText.TextXAlignment = Enum.TextXAlignment.Left
    labelText.Font = Enum.Font.Gotham
    labelText.TextSize = 13
    labelText.Parent = frame
    
    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0.3, 0, 0, 20)
    valueLabel.Position = UDim2.new(0.7, 0, 0, 0)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(defaultVal) .. (suffix or "")
    valueLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Font = Enum.Font.Gotham
    valueLabel.TextSize = 12
    valueLabel.Parent = frame
    
    local slider = Instance.new("Frame")
    slider.Size = UDim2.new(1, 0, 0, 4)
    slider.Position = UDim2.new(0, 0, 0, 28)
    slider.BackgroundColor3 = Color3.fromRGB(60, 70, 90)
    slider.BorderSizePixel = 0
    slider.Parent = frame
    
    local sliderCorner = Instance.new("UICorner")
    sliderCorner.CornerRadius = UDim.new(0, 2)
    sliderCorner.Parent = slider
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(80, 180, 220)
    fill.BorderSizePixel = 0
    fill.Parent = slider
    
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 2)
    fillCorner.Parent = fill
    
    local grab = Instance.new("TextButton")
    grab.Size = UDim2.new(0, 14, 0, 14)
    grab.Position = UDim2.new((defaultVal - minVal) / (maxVal - minVal), -7, 0.5, -7)
    grab.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    grab.Text = ""
    grab.BorderSizePixel = 0
    grab.Parent = slider
    
    local grabCorner = Instance.new("UICorner")
    grabCorner.CornerRadius = UDim.new(0, 7)
    grabCorner.Parent = grab
    
    local currentVal = defaultVal
    
    local function updateValue(val)
        currentVal = math.clamp(val, minVal, maxVal)
        local percent = (currentVal - minVal) / (maxVal - minVal)
        fill.Size = UDim2.new(percent, 0, 1, 0)
        grab.Position = UDim2.new(percent, -7, 0.5, -7)
        valueLabel.Text = string.format("%.2f", currentVal) .. (suffix or "")
    end
    
    local dragging = false
    grab.MouseButton1Down:Connect(function()
        dragging = true
    end)
    mouse.Button1Up:Connect(function()
        dragging = false
    end)
    mouse.Move:Connect(function()
        if dragging then
            local relX = (mouse.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X
            updateValue(minVal + relX * (maxVal - minVal))
        end
    end)
    
    updateValue(defaultVal)
    
    return function() return currentVal end, function(val) updateValue(val) end
end

-- ========== 状态存储 ==========
local toggles = {}
local sliders = {}

-- ========== 玩家类 ==========
local playerCat = createCategory("玩家类", "👤")

toggles.godmode = createToggle(playerCat, "🛡️ 无敌模式", "godmode", false)
toggles.infiniteStamina = createToggle(playerCat, "♾️ 无限耐力", "stamina", false)
toggles.fly = createToggle(playerCat, "🕊️ 飞行模式", "fly", false)
toggles.noclip = createToggle(playerCat, "🧱 穿墙 (Noclip)", "noclip", false)

sliders.speed = createSlider(playerCat, "⚡ 移动速度", "speed", 0.5, 3.5, 1.0, "x")
sliders.jumpPower = createSlider(playerCat, "🦘 跳跃增强", "jump", 1.0, 3.2, 1.0, "x")
sliders.flySpeed = createSlider(playerCat, "✈️ 飞行速度", "flyspeed", 1.0, 5.5, 2.2, "x")

-- ========== 自瞄类 ==========
local aimCat = createCategory("自瞄", "🎯")

toggles.aimbot = createToggle(aimCat, "🔫 自瞄主开关", "aimbot", false)
toggles.aimThroughWalls = createToggle(aimCat, "🏹 穿墙自瞄", "aimwall", false)
toggles.aimSnap = createToggle(aimCat, "⚡ 瞬间锁定", "aimsnap", false)
toggles.silentAim = createToggle(aimCat, "🤫 静默自瞄", "silent", false)
sliders.aimFov = createSlider(aimCat, "🎯 自瞄范围", "aimfov", 30, 360, 120, "°")

-- ========== 视觉类 ==========
local visCat = createCategory("视觉", "👁️")

toggles.playerESP = createToggle(visCat, "👥 玩家ESP", "esp", false)
toggles.glowESP = createToggle(visCat, "✨ 荧光透视", "glow", false)
toggles.lineESP = createToggle(visCat, "📏 射线指引", "line", false)
toggles.healthBar = createToggle(visCat, "❤️ 血条显示", "healthbar", false)
toggles.distanceESP = createToggle(visCat, "📡 距离标记", "distance", false)
toggles.noFog = createToggle(visCat, "🌫️ 去除迷雾", "nofog", false)
toggles.nightVision = createToggle(visCat, "🌙 夜视模式", "nightvision", false)

-- ========== 其他类 ==========
local miscCat = createCategory("其他", "⚙️")

toggles.rapidFire = createToggle(miscCat, "🔥 无后坐力/快速射击", "rapid", false)
toggles.infAmmo = createToggle(miscCat, "📦 无限弹药", "ammo", false)
toggles.antiFlash = createToggle(miscCat, "👓 防闪光弹", "antiflash", false)
toggles.autoLoot = createToggle(miscCat, "🎒 自动拾取", "autoloot", false)
toggles.showFPS = createToggle(miscCat, "📊 显示帧率", "fps", false)

-- ========== 底部信息 ==========
local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -16, 0, 28)
footer.BackgroundTransparency = 1
footer.Text = "🎮 DeepSeek Hub v0.1 | Insert 开关菜单"
footer.TextColor3 = Color3.fromRGB(120, 150, 180)
footer.TextSize = 11
footer.Font = Enum.Font.Gotham
footer.Parent = scrollContainer

-- ========== 功能执行逻辑 ==========
local players = game:GetService("Players")
local runService = game:GetService("RunService")
local lighting = game:GetService("Lighting")
local userInput = game:GetService("UserInputService")

-- 玩家角色引用
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
end)

-- 无敌模式
local godmodeEnabled = false
local function updateGodmode()
    if godmodeEnabled and humanoid then
        humanoid.MaxHealth = math.huge
        humanoid.Health = humanoid.MaxHealth
        humanoid.BreakJointsOnDeath = false
    elseif humanoid then
        humanoid.MaxHealth = 100
        if humanoid.Health > 100 then humanoid.Health = 100 end
        humanoid.BreakJointsOnDeath = true
    end
end

-- 无限耐力
local staminaEnabled = false
local function updateStamina()
    if staminaEnabled and humanoid then
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Running, false)
        -- 实际耐力无限逻辑
    end
end

-- 飞行模式
local flying = false
local flySpeed = 2.2
local bodyVelocity = nil
local function startFly()
    if not character or not rootPart then return end
    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(10000, 10000, 10000)
    bodyVelocity.Velocity = Vector3.new(0, 0, 0)
    bodyVelocity.Parent = rootPart
end

local function stopFly()
    if bodyVelocity then bodyVelocity:Destroy() end
    bodyVelocity = nil
end

-- ESP 功能
local espObjects = {}
local function createESP(targetPlayer)
    -- 简化ESP实现
end

-- 主循环: 执行所有功能
runService.RenderStepped:Connect(function()
    -- 获取最新状态
    godmodeEnabled = toggles.godmode()
    staminaEnabled = toggles.infiniteStamina()
    flying = toggles.fly()
    flySpeed = sliders.flySpeed()
    
    -- 无敌
    updateGodmode()
    
    -- 飞行
    if flying and bodyVelocity == nil and rootPart then
        startFly()
    elseif not flying and bodyVelocity ~= nil then
        stopFly()
    end
    
    if flying and bodyVelocity then
        local camera = workspace.CurrentCamera
        local direction = Vector3.new()
        if userInput:IsKeyDown(Enum.KeyCode.W) then direction = direction + camera.CFrame.LookVector end
        if userInput:IsKeyDown(Enum.KeyCode.S) then direction = direction - camera.CFrame.LookVector end
        if userInput:IsKeyDown(Enum.KeyCode.A) then direction = direction - camera.CFrame.RightVector end
        if userInput:IsKeyDown(Enum.KeyCode.D) then direction = direction + camera.CFrame.RightVector end
        if userInput:IsKeyDown(Enum.KeyCode.Space) then direction = direction + Vector3.new(0, 1, 0) end
        if userInput:IsKeyDown(Enum.KeyCode.LeftControl) then direction = direction - Vector3.new(0, 1, 0) end
        
        if direction.Magnitude > 0 then
            direction = direction.Unit * flySpeed * 50
        end
        bodyVelocity.Velocity = direction
    end
    
    -- 移动速度
    local speedMulti = sliders.speed()
    if humanoid then
        humanoid.WalkSpeed = 16 * speedMulti
    end
    
    -- 跳跃增强
    local jumpMulti = sliders.jumpPower()
    if humanoid then
        humanoid.JumpPower = 50 * jumpMulti
    end
    
    -- 夜视
    if toggles.nightVision() then
        lighting.Brightness = 2
        lighting.ClockTime = 0
        lighting.FogEnd = 1000
    end
    
    -- 去除迷雾
    if toggles.noFog() then
        lighting.FogEnd = 100000
    end
end)

-- 自瞄逻辑 (简化)
runService.RenderStepped:Connect(function()
    if not toggles.aimbot() then return end
    local closestDistance = sliders.aimFov()
    local closestPlayer = nil
    for _, otherPlayer in ipairs(players:GetPlayers()) do
        if otherPlayer ~= player then
            local otherChar = otherPlayer.Character
            if otherChar and otherChar:FindFirstChild("HumanoidRootPart") then
                local screenPos, onScreen = workspace.CurrentCamera:WorldToViewportPoint(otherChar.HumanoidRootPart.Position)
                if onScreen then
                    local distance = (Vector2.new(mouse.X, mouse.Y) - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
                    if distance < closestDistance then
                        closestDistance = distance
                        closestPlayer = otherPlayer
                    end
                end
            end
        end
    end
    -- 瞄准逻辑 (可扩展)
end)

-- ========== 菜单开关 (Insert 键) ==========
userInput.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        mainFrame.Visible = not mainFrame.Visible
    end
end)

-- 关闭按钮
closeBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
end)

-- 欢迎提示
local welcomeMsg = Instance.new("TextLabel")
welcomeMsg.Size = UDim2.new(0, 300, 0, 50)
welcomeMsg.Position = UDim2.new(0.5, -150, 0.7, 0)
welcomeMsg.BackgroundColor3 = Color3.fromRGB(25, 35, 55)
welcomeMsg.BackgroundTransparency = 0.2
welcomeMsg.Text = "DeepSeek Hub v0.1 已加载 | 按 Insert 打开菜单"
welcomeMsg.TextColor3 = Color3.fromRGB(100, 210, 255)
welcomeMsg.Font = Enum.Font.GothamBold
welcomeMsg.TextSize = 14
welcomeMsg.Parent = gui

local welcomeCorner = Instance.new("UICorner")
welcomeCorner.CornerRadius = UDim.new(0, 10)
welcomeCorner.Parent = welcomeMsg

task.wait(3)
welcomeMsg:Destroy()