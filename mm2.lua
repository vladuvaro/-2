--[[
    ╔══════════════════════════════════════════════════════════════════════╗
    ║        MM2 COMBAT & MOVEMENT HUB • CHAMS ESP EDITION                 ║
    ║        Fixed Lags, Optimized Loops & Smooth Performance              ║
    ╚══════════════════════════════════════════════════════════════════════╝
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

if CoreGui:FindFirstChild("OmegaMM2CombatHub") then
    CoreGui.OmegaMM2CombatHub:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "OmegaMM2CombatHub"
ScreenGui.Parent = CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.ResetOnSpawn = false

local Config = {
    AutoPickupGun = true,
    InstantGunOnSheriffDeath = true,
    MurderAimbot = false,
    LockedMurderTarget = nil,
    KillAura = false,
    KillAuraRange = 15,
    WalkSpeed = 25,
    JumpPower = 50,
    FlyEnabled = false,
    FlySpeed = 50,
    NoClipEnabled = false,
    AntiFlingEnabled = true,
    RoleESPEnabled = true,
    MenuVisible = true,
    
    Keybinds = {
        Menu = Enum.KeyCode.K,
        MurderAimbot = Enum.KeyCode.E,
        WallShoot = Enum.KeyCode.Q,
        Fly = Enum.KeyCode.F,
        NoClip = Enum.KeyCode.N,
        AntiFling = Enum.KeyCode.C,
        KillAura = Enum.KeyCode.Z
    }
}

local toggleCallbacks = {}

-- Система уведомлений
local NotificationsHolder = Instance.new("Frame")
NotificationsHolder.Name = "NotificationsHolder"
NotificationsHolder.Parent = ScreenGui
NotificationsHolder.Size = UDim2.new(0, 260, 0, 300)
NotificationsHolder.Position = UDim2.new(1, -275, 1, -315)
NotificationsHolder.BackgroundTransparency = 1

local NotifLayout = Instance.new("UIListLayout")
NotifLayout.Parent = NotificationsHolder
NotifLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifLayout.Padding = UDim.new(0, 6)

local function SendNotification(text, color)
    task.spawn(function()
        local notif = Instance.new("Frame")
        notif.Parent = NotificationsHolder
        notif.Size = UDim2.new(1, 0, 0, 36)
        notif.BackgroundColor3 = Color3.fromRGB(35, 32, 45)
        notif.BackgroundTransparency = 0.1
        notif.BorderSizePixel = 0
        
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = notif
        
        local stroke = Instance.new("UIStroke")
        stroke.Color = color or Color3.fromRGB(200, 162, 200)
        stroke.Transparency = 0.3
        stroke.Thickness = 1.2
        stroke.Parent = notif
        
        local label = Instance.new("TextLabel")
        label.Parent = notif
        label.Size = UDim2.new(1, -16, 1, 0)
        label.Position = UDim2.new(0, 12, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(240, 230, 245)
        label.TextSize = 12
        label.Font = Enum.Font.GothamMedium
        label.TextXAlignment = Enum.TextXAlignment.Left
        
        task.wait(3.5)
        notif:Destroy()
    end)
end

-- Автоподбор пистолета
local function FindDroppedGuns()
    local found = {}
    for _, v in pairs(Workspace:GetChildren()) do
        if v then
            local nameLower = string.lower(v.Name)
            if nameLower == "gundrop" or nameLower == "gun_drop" or nameLower == "gun" then
                if not v:IsDescendantOf(Players) then
                    table.insert(found, v)
                end
            end
        end
    end
    return found
end

local function TeleportGunInstantly()
    pcall(function()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        
        for _, v in pairs(FindDroppedGuns()) do
            local targetPart = v:IsA("BasePart") and v or (v:IsA("Model") and (v.PrimaryPart or v:FindFirstChild("Handle") or v:FindFirstChildWhichIsA("BasePart", true)))
            if targetPart then
                if targetPart:IsA("BasePart") then
                    targetPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    targetPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                    targetPart.CFrame = hrp.CFrame
                elseif v:IsA("Model") and v.PrimaryPart then
                    v:SetPrimaryPartCFrame(hrp.CFrame)
                end
                
                if firetouchinterest then
                    firetouchinterest(hrp, targetPart, 0)
                    firetouchinterest(hrp, targetPart, 1)
                end
            end
        end
    end)
end

-- Отслеживание смерти шерифа
task.spawn(function()
    local lastSheriffAlive = nil
    while true do
        task.wait(0.5)
        pcall(function()
            local currentSheriff = nil
            for _, player in pairs(Players:GetPlayers()) do
                if player.Character then
                    local hasGun = player.Character:FindFirstChild("Gun") or (player.Backpack and player.Backpack:FindFirstChild("Gun"))
                    if hasGun then
                        currentSheriff = player
                        break
                    end
                end
            end
            
            if lastSheriffAlive and lastSheriffAlive.Parent and (not currentSheriff or not currentSheriff.Character or not currentSheriff.Character:FindFirstChild("Humanoid") or currentSheriff.Character.Humanoid.Health <= 0) then
                SendNotification("🚨 Шериф погиб! Пистолет моментально у вас!", Color3.fromRGB(255, 120, 120))
                if Config.InstantGunOnSheriffDeath then
                    for i = 1, 10 do
                        TeleportGunInstantly()
                        task.wait(0.02)
                    end
                end
                lastSheriffAlive = nil
            end
            
            if currentSheriff and currentSheriff.Character and currentSheriff.Character:FindFirstChild("Humanoid") and currentSheriff.Character.Humanoid.Health > 0 then
                lastSheriffAlive = currentSheriff
            end
        end)
    end
end)

-- Система Role Chams ESP (Подсветка персонажей через Highlight)
local chamsObjects = {}

local function GetPlayerRole(player)
    if not player.Character then return "Innocent", Color3.fromRGB(152, 251, 152) end
    local backpack = player:FindFirstChild("Backpack")
    local char = player.Character
    
    local hasKnife = char:FindFirstChild("Knife") or (backpack and backpack:FindFirstChild("Knife"))
    local hasGun = char:FindFirstChild("Gun") or (backpack and backpack:FindFirstChild("Gun"))
    
    if hasKnife then
        return "Murderer", Color3.fromRGB(255, 50, 50)
    elseif hasGun then
        return "Sheriff", Color3.fromRGB(50, 150, 255)
    else
        return "Innocent", Color3.fromRGB(152, 251, 152)
    end
end

local function CreateChams(player)
    if chamsObjects[player] then return end
    
    local highlight = Instance.new("Highlight")
    highlight.Name = player.Name .. "_Chams"
    highlight.Adornee = player.Character
    highlight.Parent = ScreenGui
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillTransparency = 0.5
    highlight.OutlineTransparency = 0
    
    chamsObjects[player] = highlight
end

local function RemoveChams(player)
    if chamsObjects[player] then
        chamsObjects[player]:Destroy()
        chamsObjects[player] = nil
    end
end

local chamsUpdateTimer = 0
RunService.RenderStepped:Connect(function(dt)
    if not Config.RoleESPEnabled then
        for _, highlight in pairs(chamsObjects) do
            highlight.Enabled = false
        end
        return
    end
    
    chamsUpdateTimer = chamsUpdateTimer + dt
    local updateColors = false
    if chamsUpdateTimer >= 0.2 then
        chamsUpdateTimer = 0
        updateColors = true
    end
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
                if not chamsObjects[player] or chamsObjects[player].Parent ~= ScreenGui then
                    CreateChams(player)
                end
                
                local highlight = chamsObjects[player]
                if highlight then
                    highlight.Enabled = true
                    highlight.Adornee = player.Character
                    
                    if updateColors then
                        _, color = GetPlayerRole(player)
                        highlight.FillColor = color
                        highlight.OutlineColor = color
                    end
                end
            else
                RemoveChams(player)
            end
        end
    end
end)

Players.PlayerRemoving:Connect(function(player)
    RemoveChams(player)
end)

-- Главное меню
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.Size = UDim2.new(0, 520, 0, 380)
MainFrame.Position = UDim2.new(0.5, -260, 0.5, -190)
MainFrame.BackgroundColor3 = Color3.fromRGB(28, 26, 36)
MainFrame.BorderSizePixel = 0
MainFrame.Draggable = true
MainFrame.Active = true

local UICornerMain = Instance.new("UICorner")
UICornerMain.CornerRadius = UDim.new(0, 12)
UICornerMain.Parent = MainFrame

local UIStrokeMain = Instance.new("UIStroke")
UIStrokeMain.Color = Color3.fromRGB(200, 162, 200)
UIStrokeMain.Transparency = 0.4
UIStrokeMain.Thickness = 1.5
UIStrokeMain.Parent = MainFrame

local function ToggleMenu()
    Config.MenuVisible = not Config.MenuVisible
    MainFrame.Visible = Config.MenuVisible
end

-- Плавающая кнопка 🌸
local FloatingBtn = Instance.new("TextButton")
FloatingBtn.Name = "FloatingButton"
FloatingBtn.Parent = ScreenGui
FloatingBtn.Size = UDim2.new(0, 48, 0, 48)
FloatingBtn.Position = UDim2.new(0, 35, 0, 220)
FloatingBtn.Text = "🌸"
FloatingBtn.TextSize = 24
FloatingBtn.BackgroundColor3 = Color3.fromRGB(245, 240, 245)
FloatingBtn.BorderSizePixel = 0
FloatingBtn.Draggable = true
FloatingBtn.Active = true

local UICornerBtn = Instance.new("UICorner")
UICornerBtn.CornerRadius = UDim.new(0, 14)
UICornerBtn.Parent = FloatingBtn
FloatingBtn.MouseButton1Click:Connect(ToggleMenu)

-- Кнопка убийства мардера через стены
local ShootButton = Instance.new("TextButton")
ShootButton.Name = "MurdKillButton"
ShootButton.Parent = ScreenGui
ShootButton.Size = UDim2.new(0, 130, 0, 48)
ShootButton.Position = UDim2.new(0, 35, 0, 150)
ShootButton.BackgroundColor3 = Color3.fromRGB(45, 30, 45)
ShootButton.Text = "💥 УБИТЬ МАРДЕРА"
ShootButton.TextSize = 12
ShootButton.TextColor3 = Color3.fromRGB(255, 182, 193)
ShootButton.Font = Enum.Font.GothamBold
ShootButton.BorderSizePixel = 0
ShootButton.Draggable = true
ShootButton.Active = true

local ShootBtnCorner = Instance.new("UICorner")
ShootBtnCorner.CornerRadius = UDim.new(0, 10)
ShootBtnCorner.Parent = ShootButton

local function FindMurderer()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local hasKnife = player.Character:FindFirstChild("Knife") or (player.Backpack and player.Backpack:FindFirstChild("Knife"))
            if hasKnife and player.Character:FindFirstChild("HumanoidRootPart") then
                return player
            end
        end
    end
    return nil
end

local function ShootMurdererThroughWalls()
    pcall(function()
        local char = LocalPlayer.Character
        if not char then return end
        local gun = char:FindFirstChild("Gun") or LocalPlayer.Backpack:FindFirstChild("Gun")
        if not gun then 
            SendNotification("❌ Нет пистолета!", Color3.fromRGB(255, 120, 120))
            return 
        end
        local murderer = FindMurderer()
        if not murderer or not murderer.Character then 
            SendNotification("⚠️ Убийца не найден!", Color3.fromRGB(255, 200, 100))
            return 
        end
        local targetPart = murderer.Character:FindFirstChild("HumanoidRootPart") or murderer.Character:FindFirstChild("UpperTorso")
        if not targetPart then return end
        
        gun.Parent = char
        local velocity = targetPart.AssemblyLinearVelocity
        local predictedPos = targetPart.Position + (Vector3.new(velocity.X, 0, velocity.Z) * 0.06)
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, predictedPos)
        
        local shootRemote = gun:FindFirstChild("Shoot") or gun:FindFirstChild("KnifeServer") or gun:FindFirstChild("RemoteEvent")
        if shootRemote and shootRemote:IsA("RemoteEvent") then
            shootRemote:FireServer(predictedPos)
        elseif gun:FindFirstChild("ToolActivate") then
            gun.ToolActivate:Fire(predictedPos)
        else
            gun:Activate()
        end
        SendNotification("🎯 Выстрел в мардера через стены!", Color3.fromRGB(152, 251, 152))
    end)
end

ShootButton.MouseButton1Click:Connect(ShootMurdererThroughWalls)

-- Шапка
local TopBar = Instance.new("Frame")
TopBar.Parent = MainFrame
TopBar.Size = UDim2.new(1, 0, 0, 45)
TopBar.BackgroundColor3 = Color3.fromRGB(35, 32, 45)
TopBar.BorderSizePixel = 0

local UICornerTop = Instance.new("UICorner")
UICornerTop.CornerRadius = UDim.new(0, 12)
UICornerTop.Parent = TopBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Parent = TopBar
TitleLabel.Size = UDim2.new(1, -20, 1, 0)
TitleLabel.Position = UDim2.new(0, 16, 0, 0)
TitleLabel.Text = "⚡ MM2 COMBAT & MOVEMENT HUB"
TitleLabel.TextColor3 = Color3.fromRGB(240, 230, 245)
TitleLabel.TextSize = 14
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left

-- Поиск цели для Аимбота
local function GetPlayerInSight()
    local targetPlayer = nil
    local shortestDist = math.huge
    local mousePos = UserInputService:GetMouseLocation()
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local root = player.Character:FindFirstChild("HumanoidRootPart") or player.Character:FindFirstChild("UpperTorso")
            local humanoid = player.Character:FindFirstChild("Humanoid")
            if root and humanoid and humanoid.Health > 0 then
                local screenPoint, onScreen = Camera:WorldToScreenPoint(root.Position)
                local dist = (Vector2.new(screenPoint.X, screenPoint.Y) - mousePos).Magnitude
                if dist < shortestDist then
                    shortestDist = dist
                    targetPlayer = player
                end
            end
        end
    end
    return targetPlayer
end

-- Обработка клавиш
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed then
        if input.KeyCode == Config.Keybinds.Menu then
            ToggleMenu()
        elseif input.KeyCode == Config.Keybinds.MurderAimbot then
            if not Config.MurderAimbot then
                local target = GetPlayerInSight()
                if target and target.Character then
                    local targetTorso = target.Character:FindFirstChild("UpperTorso") or target.Character:FindFirstChild("HumanoidRootPart")
                    if targetTorso then
                        Config.LockedMurderTarget = targetTorso
                        Config.MurderAimbot = true
                        SendNotification("🔒 Умный лок на цели: " .. target.Name, Color3.fromRGB(152, 251, 152))
                        if toggleCallbacks["MurderAimbot"] then toggleCallbacks["MurderAimbot"](true) end
                    end
                end
            else
                Config.MurderAimbot = false
                Config.LockedMurderTarget = nil
                SendNotification("🔓 Цель отпущена", Color3.fromRGB(255, 182, 193))
                if toggleCallbacks["MurderAimbot"] then toggleCallbacks["MurderAimbot"](false) end
            end
        elseif input.KeyCode == Config.Keybinds.WallShoot then
            ShootMurdererThroughWalls()
        end
    end
end)

-- Переключение вкладок
local TabContentFrame = Instance.new("Frame")
TabContentFrame.Parent = MainFrame
TabContentFrame.Size = UDim2.new(1, -24, 1, -100)
TabContentFrame.Position = UDim2.new(0, 12, 0, 88)
TabContentFrame.BackgroundTransparency = 1

local tabs = {}
local function CreateTab(name)
    local sf = Instance.new("ScrollingFrame")
    sf.Name = name .. "Tab"
    sf.Parent = TabContentFrame
    sf.Size = UDim2.new(1, 0, 1, 0)
    sf.BackgroundTransparency = 1
    sf.BorderSizePixel = 0
    sf.CanvasSize = UDim2.new(0, 0, 1.2, 0)
    sf.ScrollBarThickness = 3
    sf.Visible = false
    
    local layout = Instance.new("UIListLayout")
    layout.Parent = sf
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 8)
    
    tabs[name] = sf
    return sf
end

local TabBar = Instance.new("Frame")
TabBar.Parent = MainFrame
TabBar.Size = UDim2.new(1, -24, 0, 32)
TabBar.Position = UDim2.new(0, 12, 0, 50)
TabBar.BackgroundTransparency = 1

local tabNames = {"Combat", "Movement"}
for i, tName in ipairs(tabNames) do
    local btn = Instance.new("TextButton")
    btn.Parent = TabBar
    btn.Size = UDim2.new(0, 130, 1, 0)
    btn.Position = UDim2.new(0, (i-1) * 140, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(38, 35, 48)
    btn.Text = tName
    btn.TextColor3 = Color3.fromRGB(180, 175, 195)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamMedium
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn
    
    CreateTab(tName)
    
    btn.MouseButton1Click:Connect(function()
        for _, tab in pairs(tabs) do tab.Visible = false end
        tabs[tName].Visible = true
    end)
end
tabs["Combat"].Visible = true

local function AddToggle(parent, title, identifier, callback)
    local btn = Instance.new("TextButton")
    btn.Parent = parent
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.BackgroundColor3 = Color3.fromRGB(35, 32, 45)
    btn.Text = "  " .. title
    btn.TextColor3 = Color3.fromRGB(220, 215, 230)
    btn.TextSize = 13
    btn.Font = Enum.Font.Gotham
    btn.TextXAlignment = Enum.TextXAlignment.Left
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn
    
    local statusIndicator = Instance.new("Frame")
    statusIndicator.Parent = btn
    statusIndicator.Size = UDim2.new(0, 10, 0, 10)
    statusIndicator.Position = UDim2.new(1, -25, 0.5, -5)
    statusIndicator.BackgroundColor3 = Color3.fromRGB(100, 90, 110)
    
    local indCorner = Instance.new("UICorner")
    indCorner.CornerRadius = UDim.new(1, 0)
    indCorner.Parent = statusIndicator
    
    local state = false
    local function triggerToggle()
        state = not state
        statusIndicator.BackgroundColor3 = state and Color3.fromRGB(152, 251, 152) or Color3.fromRGB(100, 90, 110)
        callback(state)
    end
    
    if identifier then toggleCallbacks[identifier] = triggerToggle end
    btn.MouseButton1Click:Connect(triggerToggle)
end

-- COMBAT TAB
local CombatTab = tabs["Combat"]

AddToggle(CombatTab, "Instant Auto Pickup Gun", "AutoPickup", function(state)
    Config.AutoPickupGun = state
    if state then
        task.spawn(function()
            while Config.AutoPickupGun do
                task.wait(0.2)
                TeleportGunInstantly()
            end
        end)
    end
end)

AddToggle(CombatTab, "🎯 Prediction Body Aim Lock (Press E)", "MurderAimbot", function(state)
    Config.MurderAimbot = state
    if not state then Config.LockedMurderTarget = nil end
end)

RunService.RenderStepped:Connect(function()
    if Config.MurderAimbot and Config.LockedMurderTarget then
        if Config.LockedMurderTarget.Parent and Config.LockedMurderTarget.Parent:FindFirstChild("Humanoid") then
            if Config.LockedMurderTarget.Parent.Humanoid.Health > 0 then
                local targetPart = Config.LockedMurderTarget
                local velocity = targetPart.AssemblyLinearVelocity
                local predictedPosition = targetPart.Position + (Vector3.new(velocity.X, 0, velocity.Z) * 0.06)
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, predictedPosition)
            else
                Config.MurderAimbot = false
                Config.LockedMurderTarget = nil
            end
        else
            Config.MurderAimbot = false
            Config.LockedMurderTarget = nil
        end
    end
end)

AddToggle(CombatTab, "Kill Aura (Knife 15m)", "KillAura", function(state)
    Config.KillAura = state
    if state then
        task.spawn(function()
            while Config.KillAura do
                task.wait(0.3)
                pcall(function()
                    local char = LocalPlayer.Character
                    local knife = char and char:FindFirstChild("Knife") or LocalPlayer.Backpack:FindFirstChild("Knife")
                    if knife and char and char:FindFirstChild("HumanoidRootPart") then
                        for _, player in pairs(Players:GetPlayers()) do
                            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                                if (char.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude <= Config.KillAuraRange then
                                    knife.Parent = char
                                    knife:Activate()
                                end
                            end
                        end
                    end
                end)
            end
        end)
    end
end)

AddToggle(CombatTab, "Role Chams ESP (Highlight Roles)", "RoleESP", function(state)
    Config.RoleESPEnabled = state
end)

-- MOVEMENT TAB
local MovementTab = tabs["Movement"]

local function AddSlider(parent, title, min, max, default, callback)
    local frame = Instance.new("Frame")
    frame.Parent = parent
    frame.Size = UDim2.new(1, 0, 0, 48)
    frame.BackgroundColor3 = Color3.fromRGB(35, 32, 45)
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Parent = frame
    label.Size = UDim2.new(1, -20, 0, 20)
    label.Position = UDim2.new(0, 12, 0, 4)
    label.Text = title .. ": " .. default
    label.TextColor3 = Color3.fromRGB(220, 215, 230)
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    
    local sliderBtn = Instance.new("TextButton")
    sliderBtn.Parent = frame
    sliderBtn.Size = UDim2.new(1, -24, 0, 10)
    sliderBtn.Position = UDim2.new(0, 12, 0, 30)
    sliderBtn.BackgroundColor3 = Color3.fromRGB(48, 44, 60)
    sliderBtn.Text = ""
    
    local sCorner = Instance.new("UICorner")
    sCorner.CornerRadius = UDim.new(0, 5)
    sCorner.Parent = sliderBtn
    
    local fill = Instance.new("Frame")
    fill.Parent = sliderBtn
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(216, 191, 216)
    fill.BorderSizePixel = 0
    
    local fCorner = Instance.new("UICorner")
    fCorner.CornerRadius = UDim.new(0, 5)
    fCorner.Parent = fill
    
    local dragging = false
    sliderBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local pos = math.clamp((input.Position.X - sliderBtn.AbsolutePosition.X) / sliderBtn.AbsoluteSize.X, 0, 1)
            fill.Size = UDim2.new(pos, 0, 1, 0)
            local val = math.floor(min + (max - min) * pos)
            label.Text = title .. ": " .. val
            callback(val)
        end
    end)
end

AddSlider(MovementTab, "WalkSpeed", 16, 150, 25, function(v)
    Config.WalkSpeed = v
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = v
    end
end)

AddSlider(MovementTab, "JumpPower", 50, 200, 50, function(v)
    Config.JumpPower = v
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.JumpPower = v
    end
end)

AddToggle(MovementTab, "Smooth Fly Mode (Press F)", "Fly", function(state)
    Config.FlyEnabled = state
    if state then
        task.spawn(function()
            while Config.FlyEnabled do
                RunService.Heartbeat:Wait()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChild("Humanoid")
                
                if hrp and hum then
                    if not hrp:FindFirstChild("OmegaFlyBV") then
                        local bv = Instance.new("BodyVelocity", hrp)
                        bv.Name = "OmegaFlyBV"
                        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                        bv.Velocity = Vector3.new(0, 0, 0)
                        
                        local bg = Instance.new("BodyGyro", hrp)
                        bg.Name = "OmegaFlyBG"
                        bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                        bg.CFrame = hrp.CFrame
                    end
                    
                    hum.PlatformStand = true
                    local camCF = Camera.CFrame
                    local moveDir = Vector3.new(0, 0, 0)
                    
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + camCF.LookVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - camCF.LookVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - camCF.RightVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + camCF.RightVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
                    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir = moveDir - Vector3.new(0, 1, 0) end
                    
                    hrp.OmegaFlyBV.Velocity = moveDir * Config.FlySpeed
                    hrp.OmegaFlyBG.CFrame = camCF
                end
            end
            
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChild("Humanoid")
                if hrp then
                    if hrp:FindFirstChild("OmegaFlyBV") then hrp.OmegaFlyBV:Destroy() end
                    if hrp:FindFirstChild("OmegaFlyBG") then hrp.OmegaFlyBG:Destroy() end
                end
                if hum then hum.PlatformStand = false end
            end)
        end)
    end
end)

AddToggle(MovementTab, "NoClip (Press N)", "NoClip", function(state)
    Config.NoClipEnabled = state
end)

AddToggle(MovementTab, "Anti-Fling", "AntiFling", function(state)
    Config.AntiFlingEnabled = state
end)

RunService.Heartbeat:Connect(function()
    pcall(function()
        local char = LocalPlayer.Character
        if char and char:FindFirstChildOfClass("Humanoid") then
            local hum = char.Humanoid
            if hum.WalkSpeed ~= Config.WalkSpeed then
                hum.WalkSpeed = Config.WalkSpeed
            end
            if hum.JumpPower ~= Config.JumpPower then
                hum.JumpPower = Config.JumpPower
            end
        end
    end)
end)

RunService.Stepped:Connect(function()
    if Config.NoClipEnabled and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end

    if Config.AntiFlingEnabled and LocalPlayer.Character then
        pcall(function()
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    for _, part in pairs(player.Character:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                            part.CustomPhysicalProperties = PhysicalProperties.new(0, 0, 0, 0, 0)
                        end
                    end
                end
            end
        end)
    end
end)

print("MM2 Combat & Movement Hub Loaded Successfully with Chams ESP!")
