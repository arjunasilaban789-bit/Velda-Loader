--[[
    Velda TSB - The Strongest Battlegrounds
    Bagian dari Velda Loader
    Owner    : Velda Nava
    GitHub   : https://github.com/arjunasilaban789-bit
    Versi    : 1.0.0
    Gratis, tidak diperjualbelikan.
]]

local CONFIG = {
    Owner = "Velda Nava",
    Brand = "Velda TSB",
    Version = "1.0.0",
    BaseUrl = "https://raw.githubusercontent.com/arjunasilaban789-bit/Velda-Loader/main",
    Theme = "Dark",
    Acrylic = true,
    MinimizeKey = Enum.KeyCode.LeftControl,
}

-- // Reconhecimento do jogo
local PlaceId = game.PlaceId
local JobId = game.JobId

if PlaceId ~= 10449761463 then
    game.StarterGui:SetCore("SendNotification", {
        Title = CONFIG.Brand,
        Text = "This is not The Strongest Battlegrounds",
        Duration = 5,
    })
    return
end

-- // Esperar o jogo carregar completamente
repeat
    wait()
until game:IsLoaded()

-- // Carregamento da interface
local Fluent = loadstring(game:HttpGet(CONFIG.BaseUrl .. "/lib/Fluent.lua"))()
local SaveManager = loadstring(game:HttpGet(CONFIG.BaseUrl .. "/lib/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet(CONFIG.BaseUrl .. "/lib/InterfaceManager.lua"))()
local Options = Fluent.Options

-- Se for mobile 
local UserInputService = game:GetService("UserInputService")
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local Window -- declarado antes para estar visível fora do if/else

if isMobile then
    Window = Fluent:CreateWindow({
        Title = CONFIG.Brand .. " " .. Fluent.Version,
        SubTitle = "The Strongest Battlegrounds (📱)",
        TabWidth = 180,
        Size = UDim2.fromOffset(540, 320),
        Acrylic = CONFIG.Acrylic,
        Theme = CONFIG.Theme,
        MinimizeKey = CONFIG.MinimizeKey
    }) 
else
    Window = Fluent:CreateWindow({
        Title = CONFIG.Brand .. " " .. Fluent.Version,
        SubTitle = "The Strongest Battlegrounds (💻)",
        TabWidth = 180,
        Size = UDim2.fromOffset(730, 550),
        Acrylic = CONFIG.Acrylic,
        Theme = CONFIG.Theme,
        MinimizeKey = CONFIG.MinimizeKey
    }) 
end


-- // Tabs
local Tabs = {
    Info = Window:AddTab({ Title = "Info", Icon = "info" }),
    Main = Window:AddTab({ Title = "Main", Icon = "user" }),
    Exploits = Window:AddTab({ Title = "Exploits", Icon = "skull" }),
    Combat = Window:AddTab({ Title = "Combat", Icon = "swords" }),
    Teleport = Window:AddTab({ Title = "Teleport", Icon = "map-pin" }),
    Animations = Window:AddTab({ Title = "Custom Animations", Icon = "user-cog" }),
    -- Misc = Window:AddTab({ Title = "Misc", Icon = "cog" }),
    Settings = Window:AddTab({ Title = "Settings", Icon = "settings" })
}


-- // Função para criar uma proteção no void
local function createVoidProtection()
    local partSize = Vector3.new(10000, 10, 10000) -- Aumentando a espessura (Y = 10)
    local partPosition = Vector3.new(0, -500, 0) -- Posição da parte (ajuste a altura conforme necessário)
    local partTransparency = 0.5 -- Transparência da parte
    local partColor = Color3.fromRGB(255, 0, 0) -- Cor da parte (vermelho claro)
    local existingPart = workspace:FindFirstChild("VoidProtection")
    
    if existingPart then
        if existingPart.Size ~= partSize then existingPart.Size = partSize end
        if existingPart.Position ~= partPosition then existingPart.Position = partPosition end
        if existingPart.Transparency ~= partTransparency then existingPart.Transparency = partTransparency end
        if existingPart.Color ~= partColor then existingPart.Color = partColor end
        if not existingPart.Anchored then existingPart.Anchored = true end
        if not existingPart.CanCollide then existingPart.CanCollide = true end
    else
        local voidPart = Instance.new("Part")
        voidPart.Size = partSize
        voidPart.Position = partPosition
        voidPart.Anchored = true
        voidPart.CanCollide = true
        voidPart.Transparency = partTransparency
        voidPart.Color = partColor
        voidPart.Name = "VoidProtection"
        voidPart.Parent = workspace
    end

end

createVoidProtection()

-- // Função para os exploits

local function funcExploits()
    local player = game.Players.LocalPlayer
    local userId = player.UserId
    local playerName = player.Name

    if workspace:GetAttribute("VIPServer") ~= tostring(userId) then
        workspace:SetAttribute("VIPServer", tostring(userId))
    end

    if workspace:GetAttribute("VIPServerOwner") ~= playerName then
        workspace:SetAttribute("VIPServerOwner", playerName)
    end

    if player:GetAttribute("ExtraSlots") == nil then
        player:SetAttribute("ExtraSlots", false)
    end

    if player:GetAttribute("EmoteSearchBar") == nil then
        player:SetAttribute("EmoteSearchBar", false)
    end

    if workspace:GetAttribute("NoDashCooldown") == nil then
        workspace:SetAttribute("NoDashCooldown", false)
    end

    if workspace:GetAttribute("NoFatigue") == nil then
        workspace:SetAttribute("NoFatigue", false)
    end
end

funcExploits()

---------------------------------------------------------------------------------
------------------------------ // INFO TAB \\ -----------------------------------
---------------------------------------------------------------------------------

-- Executor
Tabs.Info:AddParagraph({
    Title = "Executor: " .. identifyexecutor(),
    Content = ""
})

-- Credits
Tabs.Info:AddParagraph({
    Title = "Credits:",
    Content = ""
})
Tabs.Info:AddParagraph({
    Title = CONFIG.Brand .. " " .. CONFIG.Version,
    Content = "Owner: " .. CONFIG.Owner .. "\nGratis, tidak diperjualbelikan."
})

-- dawid
Tabs.Info:AddParagraph({
    Title = "dawid(UI)",
    Content = ""
})
--

---------------------------------------------------------------------------------
------------------------------ // MAIN TAB \\ -----------------------------------
---------------------------------------------------------------------------------
Tabs.Main:AddSection("Character")

-- // Speed Boost
local WalkSpeedConnections = {
    wsLoop = nil,
    wsCA = nil
}
local CFrameSpeedConnection = nil
local SelectedSpeedMethod = "Disabled"
local LastSpeedValue = 0

-- Função para aplicar o speed boost
local function applySpeedBoost(Character, Value, Method)
    local Human = Character:FindFirstChildOfClass("Humanoid")
    local HRP = Character:FindFirstChild("HumanoidRootPart")
    if not Human or not HRP then return end

    -- Desconecta conexões anteriores
    if WalkSpeedConnections.wsLoop then WalkSpeedConnections.wsLoop:Disconnect() end
    if WalkSpeedConnections.wsCA then WalkSpeedConnections.wsCA:Disconnect() end
    if CFrameSpeedConnection then CFrameSpeedConnection:Disconnect() end

    local RunService = game:GetService("RunService")

    if Method == "CFrame Speed" then
        CFrameSpeedConnection = RunService.Heartbeat:Connect(function()
            if Character and HRP and Human.MoveDirection.Magnitude > 0 then
                local moveDirection = Human.MoveDirection * Value / 50
                HRP.CFrame = HRP.CFrame + moveDirection
            end
        end)
    elseif Method == "Velocity Speed" then
        CFrameSpeedConnection = RunService.Heartbeat:Connect(function()
            if Character and HRP and Human.MoveDirection.Magnitude > 0 then
                local moveDirection = Human.MoveDirection * Value
                HRP.Velocity = Vector3.new(
                    moveDirection.X,
                    HRP.Velocity.Y,
                    moveDirection.Z
                )
            end
        end)
    elseif Method == "Loop WalkSpeed" then
        local function WalkSpeedChange()
            if Character and Human then
                Human.WalkSpeed = Value
            end
        end

        -- Aplica imediatamente
        WalkSpeedChange()

        -- Conexão reativa: se o WalkSpeed for alterado, reatribui
        WalkSpeedConnections.wsLoop = Human:GetPropertyChangedSignal("WalkSpeed"):Connect(WalkSpeedChange)

        -- Conexão para reaplicar quando o personagem for recarregado
        local Player = game:GetService("Players").LocalPlayer
        WalkSpeedConnections.wsCA = Player.CharacterAdded:Connect(function(nChar)
            local NewHuman = nChar:WaitForChild("Humanoid")
            Character, Human = nChar, NewHuman
            WalkSpeedChange()
            WalkSpeedConnections.wsLoop = (WalkSpeedConnections.wsLoop and WalkSpeedConnections.wsLoop:Disconnect() and false)
                or NewHuman:GetPropertyChangedSignal("WalkSpeed"):Connect(WalkSpeedChange)
        end)
    end
end

-- Dropdown para selecionar o método de Speed
local SpeedMethodDropdown = Tabs.Main:AddDropdown("SpeedMethod", {
    Title = "Speed Method",
    Description = "Choose the speed modification method",
    Values = {"Disabled", "CFrame Speed", "Velocity Speed", "Loop WalkSpeed"},
    Default = "Disabled",
    Multi = false
})

SpeedMethodDropdown:OnChanged(function(Value)
    SelectedSpeedMethod = Value
    if WalkSpeedConnections.wsLoop then WalkSpeedConnections.wsLoop:Disconnect() end
    if WalkSpeedConnections.wsCA then WalkSpeedConnections.wsCA:Disconnect() end
    if CFrameSpeedConnection then CFrameSpeedConnection:Disconnect() end

    local Player = game:GetService("Players").LocalPlayer
    if Player.Character and tonumber(LastSpeedValue) and Value ~= "Disabled" then
        applySpeedBoost(Player.Character, tonumber(LastSpeedValue), Value)
    end
end)

Tabs.Main:AddInput("SpeedInput", {
    Title = "Speed Boost",
    Description = "Adjust the character's speed",
    Default = "0",
    Placeholder = "Put a value",
    Numeric = true,
    Finished = false,
    Callback = function(Value)
        local number = tonumber(Value)
        if not number then return end

        LastSpeedValue = number
        local Player = game:GetService("Players").LocalPlayer
        local Character = Player.Character or Player.CharacterAdded:Wait()

        if SelectedSpeedMethod ~= "Disabled" then
            applySpeedBoost(Character, number, SelectedSpeedMethod)
        end
    end
})


-- // Jump Boost
local JumpBoostConnections = {
    jpLoop = nil,
    jpCA = nil
}
local SelectedJumpMethod = "Disabled"
local LastJumpValue = 0

-- Função para aplicar o Jump Boost
local function applyJumpBoost(Character, Value, Method)
    local Human = Character:FindFirstChildOfClass("Humanoid")
    if not Human then return end

    -- Desconecta conexões anteriores
    if JumpBoostConnections.jpLoop then JumpBoostConnections.jpLoop:Disconnect() end
    if JumpBoostConnections.jpCA then JumpBoostConnections.jpCA:Disconnect() end

    local function JumpChange()
        if Human then
            if Method == "Loop JumpPower" then
                Human.UseJumpPower = true
                Human.JumpPower = Value
            end
        end
    end

    -- Aplica imediatamente
    JumpChange()

    -- Conexão para restaurar se alguém mudar
    JumpBoostConnections.jpLoop = (Method == "Loop JumpPower")
        and Human:GetPropertyChangedSignal("JumpPower"):Connect(JumpChange)
        
    -- Conexão quando personagem for recriado
    local Player = game:GetService("Players").LocalPlayer
    JumpBoostConnections.jpCA = Player.CharacterAdded:Connect(function(newChar)
        local NewHuman = newChar:WaitForChild("Humanoid")
        Character, Human = newChar, NewHuman
        JumpChange()
        JumpBoostConnections.jpLoop = (JumpBoostConnections.jpLoop and JumpBoostConnections.jpLoop:Disconnect() and false)
            or (Method == "Loop JumpPower"
                and NewHuman:GetPropertyChangedSignal("JumpPower"):Connect(JumpChange))
    end)

    -- Se o valor for disabled, desconecta as conexões
    if Method == "Disabled" then
        JumpBoostConnections.jpLoop = (JumpBoostConnections.jpLoop and JumpBoostConnections.jpLoop:Disconnect() and false)
        JumpBoostConnections.jpCA = (JumpBoostConnections.jpCA and JumpBoostConnections.jpCA:Disconnect() and false)
    end
end

-- Dropdown do método
local JumpMethodDropdown = Tabs.Main:AddDropdown("JumpMethod", {
    Title = "Jump Method",
    Description = "Choose how the jump is modified",
    Values = {"Disabled", "Loop JumpPower"},
    Default = "Disabled",
    Multi = false
})

JumpMethodDropdown:OnChanged(function(Value)
    SelectedJumpMethod = Value

    -- Sempre desconecta as conexões anteriores
    if JumpBoostConnections.jpLoop then
        JumpBoostConnections.jpLoop:Disconnect()
        JumpBoostConnections.jpLoop = nil
    end
    if JumpBoostConnections.jpCA then
        JumpBoostConnections.jpCA:Disconnect()
        JumpBoostConnections.jpCA = nil
    end

    -- Só aplica se NÃO for "Disabled"
    if Value ~= "Disabled" then
        local Player = game:GetService("Players").LocalPlayer
        if Player.Character and tonumber(LastJumpValue) then
            applyJumpBoost(Player.Character, tonumber(LastJumpValue), Value)
        end
    end
end)


-- Input de valor do pulo
Tabs.Main:AddInput("JumpBoost", {
    Title = "Jump Boost",
    Description = "Adjust the character's jump / No jump bypass",
    Default = "0",
    Placeholder = "Put a value",
    Numeric = true,
    Finished = false,
    Callback = function(Value)
        local number = tonumber(Value)
        if not number then return end

        LastJumpValue = number
        local Player = game:GetService("Players").LocalPlayer
        local Character = Player.Character or Player.CharacterAdded:Wait()

        if SelectedJumpMethod ~= "Disabled" then
            applyJumpBoost(Character, number, SelectedJumpMethod)
        end
    end
})

-- // Infinite Jump
local InfiniteJumpConnection = nil

local function toggleInfiniteJump(state)
    local UIS = game:GetService("UserInputService")
    local LP = game:GetService("Players").LocalPlayer

    if state then
        InfiniteJumpConnection = UIS.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end

            -- Aceita toques e espaços
            if input.UserInputType == Enum.UserInputType.Touch or
               (input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.Space) then

                local char = LP.Character
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum then
                        hum:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end
            end
        end)
    else
        if InfiniteJumpConnection then
            InfiniteJumpConnection:Disconnect()
            InfiniteJumpConnection = nil
        end
    end
end

Tabs.Main:AddToggle("InfiniteJumpToggle", {
    Title = "Infinite Jump",
    Description = "Allows you to jump infinitely without touching the ground",
    Default = false,
    Callback = toggleInfiniteJump
})

-- Fly System Variables
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- Configurações
local FLY_ENABLED = false
local FLY_SPEED = 100
local QE_FLY_ENABLED = true
local BASE_SPEED = 1
local VEHICLE_SPEED = 1

-- Variáveis de controle
local flyConnections = {}
local control = {
    Forward = 0,
    Backward = 0,
    Left = 0,
    Right = 0,
    Up = 0,
    Down = 0
}

-- Função para obter a parte raiz do personagem
local function getCharacterRoot(character)
    return character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso")
end

-- Função para parar o voo
local function stopFlying()
    FLY_ENABLED = false
    
    -- Desconecta todas as conexões
    for _, connection in ipairs(flyConnections) do
        connection:Disconnect()
    end
    flyConnections = {}

    -- Reseta o personagem
    local player = Players.LocalPlayer
    if player and player.Character then
        local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.PlatformStand = false
        end
        
        local rootPart = getCharacterRoot(player.Character)
        if rootPart then
            for _, obj in ipairs(rootPart:GetChildren()) do
                if obj:IsA("BodyGyro") or obj:IsA("BodyVelocity") then
                    obj:Destroy()
                end
            end
        end
    end
end

-- Função principal de voo
local function startFlying(vfly)
    local player = Players.LocalPlayer
    repeat task.wait() until player and player.Character
    local rootPart = getCharacterRoot(player.Character)
    if not rootPart then return end

    -- Limpa conexões anteriores
    stopFlying()

    -- Cria os componentes físicos
    local bodyGyro = Instance.new("BodyGyro")
    local bodyVelocity = Instance.new("BodyVelocity")

    bodyGyro.P = 10000
    bodyGyro.maxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bodyGyro.cframe = rootPart.CFrame
    bodyGyro.Parent = rootPart

    bodyVelocity.velocity = Vector3.new(0, 0, 0)
    bodyVelocity.maxForce = Vector3.new(math.huge, math.huge, math.huge)
    bodyVelocity.Parent = rootPart

    -- Ativa o voo
    FLY_ENABLED = true
    if player.Character:FindFirstChildOfClass("Humanoid") then
        player.Character:FindFirstChildOfClass("Humanoid").PlatformStand = true
    end

    -- Suporte Mobile: usa ControlModule para detectar movimento do analógico
    if UserInputService.TouchEnabled then
        local controlModule = nil
        pcall(function()
            controlModule = require(player.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))
        end)

        table.insert(flyConnections, RunService.Heartbeat:Connect(function()
            if not FLY_ENABLED then return end

            local speedMultiplier = vfly and VEHICLE_SPEED or BASE_SPEED
            local moveDirection = Vector3.new(0, 0, 0)
            if controlModule then
                local dir = controlModule:GetMoveVector()
                -- dir.Z is for forward/backward, dir.X is for left/right
                moveDirection = Vector3.new(dir.X, control.Up - control.Down, -dir.Z)
            else
                moveDirection = Vector3.new(
                    control.Right - control.Left,
                    control.Up - control.Down,
                    control.Forward - control.Backward
                )
            end

            if moveDirection.Magnitude > 0 then
                local camera = workspace.CurrentCamera
                local lookVector = camera.CFrame.LookVector
                local rightVector = camera.CFrame.RightVector
                local upVector = Vector3.new(0, 1, 0)

                local movement = (lookVector * moveDirection.Z) +
                                 (rightVector * moveDirection.X) +
                                 (upVector * moveDirection.Y)

                bodyVelocity.velocity = movement * FLY_SPEED * speedMultiplier
            else
                bodyVelocity.velocity = Vector3.new(0, 0, 0)
            end

            bodyGyro.cframe = workspace.CurrentCamera.CFrame
        end))
    else
        -- PC: controles de teclado
        table.insert(flyConnections, RunService.Heartbeat:Connect(function()
            if not FLY_ENABLED then return end

            local speedMultiplier = vfly and VEHICLE_SPEED or BASE_SPEED
            local moveDirection = Vector3.new(
                control.Right - control.Left,
                control.Up - control.Down,
                control.Forward - control.Backward
            )

            if moveDirection.Magnitude > 0 then
                local camera = workspace.CurrentCamera
                local lookVector = camera.CFrame.lookVector
                local rightVector = camera.CFrame.rightVector
                local upVector = Vector3.new(0, 1, 0)

                local movement = (lookVector * moveDirection.Z) + 
                                 (rightVector * moveDirection.X) + 
                                 (upVector * moveDirection.Y)
                
                bodyVelocity.velocity = movement * FLY_SPEED * speedMultiplier
            else
                bodyVelocity.velocity = Vector3.new(0, 0, 0)
            end

            bodyGyro.cframe = workspace.CurrentCamera.CoordinateFrame
        end))

        table.insert(flyConnections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            
            local key = input.KeyCode.Name:lower()
            if key == "w" then control.Forward = 1
            elseif key == "s" then control.Backward = 1
            elseif key == "a" then control.Left = 1
            elseif key == "d" then control.Right = 1
            elseif QE_FLY_ENABLED and key == "e" then control.Up = 1
            elseif QE_FLY_ENABLED and key == "q" then control.Down = 1 end
        end))

        table.insert(flyConnections, UserInputService.InputEnded:Connect(function(input)
            local key = input.KeyCode.Name:lower()
            if key == "w" then control.Forward = 0
            elseif key == "s" then control.Backward = 0
            elseif key == "a" then control.Left = 0
            elseif key == "d" then control.Right = 0
            elseif key == "e" then control.Up = 0
            elseif key == "q" then control.Down = 0 end
        end))
    end
end

-- Toggle para ativar/desativar o voo
Tabs.Main:AddToggle("FlyToggle", {
    Title = "Fly",
    Description = "",
    Default = false,
    Callback = function(state)
        if state then
            startFlying(false) -- Inicia o voo normal
        else
            stopFlying() -- Para o voo
        end
    end
})

-- Slider para ajustar a velocidade do voo
Tabs.Main:AddInput("FlySpeedSlider", {
    Title = "Fly Speed",
    Description = "",
    Default = 100,
    Min = 10,
    Max = 500,
    Rounding = 1,
    Callback = function(Value)
        FLY_SPEED = Value
    end
})



---------------------------------------------------------------------------------
------------------------------ // EXPLOITS TAB \\ -------------------------------
---------------------------------------------------------------------------------
Tabs.Exploits:AddSection("Emotes")
-- // Emote Search Bar
Tabs.Exploits:AddToggle("EmoteSearchBarToggle", {
    Title = "Emote Search Bar",
    Description = "Adds a search bar to the emotes menu",
    Default = false,
    Callback = function(state)
        if state then
            game.Players.LocalPlayer:SetAttribute("EmoteSearchBar", true)
        else
            game.Players.LocalPlayer:SetAttribute("EmoteSearchBar", false)
        end
    end
})

-- // Extra Slots
Tabs.Exploits:AddToggle("ExtraSlotsToggle", {
    Title = "Extra Slots",
    Description = "Unlocks extra emote slots",
    Default = false,
    Callback = function(state)
        if state then
            game.Players.LocalPlayer:SetAttribute("ExtraSlots", true)
        else
            game.Players.LocalPlayer:SetAttribute("ExtraSlots", false)
        end
    end
})

-- Dashes section
Tabs.Exploits:AddSection("Custom Dashes")

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer

-- Dash configurations
local dashConfigs = {
    front = {
        animationId = "rbxassetid://10479335397",
        speed = 100,
        duration = 0.60,
        maxForce = 1e8,
        pValue = 1e8,
        obstacleDistance = 6,
        enabled = false,
        direction = function(hrp) return hrp.CFrame.LookVector end
    },
    left = {
        animationId = "rbxassetid://10480796021",
        speed = 150,
        duration = 0.25,
        maxForce = 1e8,
        pValue = 1e8,
        enabled = false,
        direction = function(hrp) return -hrp.CFrame.RightVector end
    },
    right = {
        animationId = "rbxassetid://10480793962",
        speed = 150,
        duration = 0.25,
        maxForce = 1e8,
        pValue = 1e8,
        enabled = false,
        direction = function(hrp) return hrp.CFrame.RightVector end
    },
    back = {
        animationId = "rbxassetid://10491993682",
        speed = 100,
        duration = 0.5,
        enabled = false,
        direction = function(hrp) return -hrp.CFrame.LookVector end,
        requiresExistingBV = true
    }
}

local connections = {}
local activeDashes = {} -- Tabela para rastrear dashes ativos

-- Utility functions
local function cleanup()
    for _, conn in pairs(connections) do
        if conn and conn.Connected then conn:Disconnect() end
    end
    connections = {}
    activeDashes = {}
end

local function createBodyVelocity(hrp, config)
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(config.maxForce, 0, config.maxForce)
    bv.P = config.pValue
    bv.Parent = hrp
    return bv
end

local function findBodyVelocity(hrp)
    for _, child in pairs(hrp:GetChildren()) do
        if child:IsA("BodyVelocity") then return child end
    end
    return nil
end

-- Main dash function
local function applyDash(hrp, dashType, animationTrack)
    local config = dashConfigs[dashType]
    local bodyVelocity = findBodyVelocity(hrp)
    local finalSpeed = config.speed
    
    -- Front dash special logic
    if dashType == "front" then
        if bodyVelocity then
            finalSpeed = bodyVelocity.Velocity.Magnitude * config.speed
        else
            bodyVelocity = createBodyVelocity(hrp, config)
        end
    -- Side dashes
    elseif dashType == "left" or dashType == "right" then
        if not bodyVelocity then
            bodyVelocity = createBodyVelocity(hrp, config)
        end
    -- Back dash
    elseif dashType == "back" and config.requiresExistingBV then
        if not bodyVelocity then return end
    end
    
    if not bodyVelocity then return end
    
    local stopped = false
    local raycastParams
    local dashId = dashType .. "_" .. tick() -- ID único para este dash
    
    -- Registra o dash ativo
    activeDashes[dashId] = {
        bodyVelocity = bodyVelocity,
        dashType = dashType,
        animationTrack = animationTrack
    }
    
    -- Setup obstacle detection for front dash
    if dashType == "front" then
        raycastParams = RaycastParams.new()
        raycastParams.FilterDescendantsInstances = {player.Character}
        raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    end
    
    local function stopDash(conn)
        if stopped then return end
        
        if bodyVelocity and bodyVelocity.Parent and dashType ~= "back" then
            bodyVelocity:Destroy()
        elseif bodyVelocity and dashType == "back" then
            bodyVelocity.Velocity = Vector3.zero
        end
        if conn and conn.Connected then conn:Disconnect() end
        
        -- Remove da tabela de dashes ativos
        activeDashes[dashId] = nil
        stopped = true
    end
    
    -- Conecta ao evento de parada da animação
    local animStoppedConn
    if animationTrack then
        animStoppedConn = animationTrack.Stopped:Connect(function()
            stopDash(animStoppedConn)
        end)
    end
    
    local heartbeatConn = RunService.Heartbeat:Connect(function()
        if not bodyVelocity or not bodyVelocity.Parent or stopped or not config.enabled then
            stopDash(heartbeatConn)
            return
        end
        
        -- Verifica se a animação ainda está tocando
        if animationTrack and not animationTrack.IsPlaying then
            stopDash(heartbeatConn)
            return
        end
        
        -- Front dash obstacle detection
        if dashType == "front" and raycastParams then
            local result = Workspace:Raycast(hrp.Position, config.direction(hrp) * config.obstacleDistance, raycastParams)
            if result and result.Instance then
                stopDash(heartbeatConn)
                return
            end
        end
        
        bodyVelocity.Velocity = config.direction(hrp) * finalSpeed
    end)
    
    -- Fallback: para o dash após a duração máxima (caso a animação não pare)
    task.delay(config.duration, function()
        if not stopped then 
            stopDash(heartbeatConn)
            if animStoppedConn and animStoppedConn.Connected then
                animStoppedConn:Disconnect()
            end
        end
    end)
end

-- Character setup
local function setupCharacter()
    local character = player.Character
    if not character then return end
    
    local humanoid = character:WaitForChild("Humanoid")
    
    connections[#connections + 1] = humanoid.AnimationPlayed:Connect(function(track)
        local animId = track.Animation.AnimationId
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        
        for dashType, config in pairs(dashConfigs) do
            if config.enabled and animId == config.animationId then
                -- Passa a track da animação para a função applyDash
                applyDash(hrp, dashType, track)
                break
            end
        end
    end)
end

-- Initialize
local function init()
    cleanup()
    if player.Character then setupCharacter() end
    connections[#connections + 1] = player.CharacterAdded:Connect(function()
        cleanup()
        task.wait(0.1)
        setupCharacter()
    end)
end

init()

-- UI Elements
Tabs.Exploits:AddInput("DashSpeed", {
    Title = "Front Dash Speed/Distance",
    Description = "",
    Default = "100",
    Placeholder = "Put a value",
    Numeric = true,
    Finished = false,
    Callback = function(value)
        local num = tonumber(value)
        if num and num > 0 then dashConfigs.front.speed = num end
    end
})

Tabs.Exploits:AddToggle("CustomFrontDashToggle", {
    Title = "Custom Front Dash",
    Description = "",
    Default = false,
    Callback = function(state)
        dashConfigs.front.enabled = state
        if state and player.Character then setupCharacter() end
    end
})

Tabs.Exploits:AddParagraph({Title = "Side Dash", Content = ""})

Tabs.Exploits:AddInput("SideDashSpeed", {
    Title = "Side Dash Speed/Distance",
    Description = "",
    Default = "150",
    Placeholder = "Put a value",
    Numeric = true,
    Finished = false,
    Callback = function(value)
        local num = tonumber(value)
        if num and num > 0 then
            dashConfigs.left.speed = num
            dashConfigs.right.speed = num
        end
    end
})

Tabs.Exploits:AddToggle("CustomSideDashToggle", {
    Title = "Custom Side Dash",
    Description = "",
    Default = false,
    Callback = function(state)
        dashConfigs.left.enabled = state
        dashConfigs.right.enabled = state
        if state and player.Character then setupCharacter() end
    end
})

Tabs.Exploits:AddParagraph({Title = "Back Dash", Content = ""})

Tabs.Exploits:AddInput("BackDashSpeed", {
    Title = "Back Dash Speed/Distance",
    Description = "",
    Default = "100",
    Placeholder = "Put a value",
    Numeric = true,
    Finished = false,
    Callback = function(value)
        local num = tonumber(value)
        if num and num > 0 then dashConfigs.back.speed = num end
    end
})

Tabs.Exploits:AddToggle("CustomBackDashToggle", {
    Title = "Custom Back Dash",
    Description = "",
    Default = false,
    Callback = function(state)
        dashConfigs.back.enabled = state
        if state and player.Character then setupCharacter() end
    end
})

Tabs.Exploits:AddSection("Character Exploits")

-- // No Dash Cooldown
local NoDashCooldownToggle = Tabs.Exploits:AddToggle("NoDashCooldownToggle", {
    Title = "No Dash Cooldown", 
    Description = "Disables side dash cooldown",
    Default = false,
    Callback = function(state)
        if state then
            workspace:SetAttribute("NoDashCooldown", true)
        else
            workspace:SetAttribute("NoDashCooldown", false)
        end
    end 
})

-- // No fatigue
local NoFatigueToggle = Tabs.Exploits:AddToggle("NoFatigueToggle", {
    Title = "No Fatigue", 
    Description = "Removes fatigue — no slowdown from running or jumping, even with low health.",
    Default = false,
    Callback = function(state)
        if state then
            workspace:SetAttribute("NoFatigue", true)
        else
            workspace:SetAttribute("NoFatigue", false)
        end
    end 
})

-- // No Ragodoll 
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local NoRagdollConnection = nil

-- Função para ativar/desativar No Ragdoll
local function toggleNoRagdoll(state)
    if state then
        NoRagdollConnection = RunService.RenderStepped:Connect(function()
            local character = Players.LocalPlayer.Character
            if character then
                local ragdoll = character:FindFirstChild("Ragdoll")
                local ragdollSim = character:FindFirstChild("RagdollSim")

                if ragdoll then ragdoll:Destroy() end
                if ragdollSim then ragdollSim:Destroy() end
            end
        end)
    else
        -- Desconecta o evento se estiver ativo
        if NoRagdollConnection then
            NoRagdollConnection:Disconnect()
            NoRagdollConnection = nil
        end
    end
end

-- Toggle para No Ragdoll
Tabs.Exploits:AddToggle("NoRagdollToggle", {
    Title = "No Ragdoll",
    Description = "No ragdoll effects",
    Default = false,
    Callback = toggleNoRagdoll
})

-- // No Freeze
local NoFreezeConnection = nil

local function toggleNoFreeze(state)
    if state then
        NoFreezeConnection = RunService.RenderStepped:Connect(function()
            local character = Players.LocalPlayer.Character
            if character then
                local freeze = character:FindFirstChild("Freeze")
                if freeze then freeze:Destroy() end
            end
        end)
    else
        -- Desconecta o evento se estiver ativo
        if NoFreezeConnection then
            NoFreezeConnection:Disconnect()
            NoFreezeConnection = nil
        end
    end
end

Tabs.Exploits:AddToggle("NoFreezeToggle", {
    Title = "No Freeze",
    Description = "your character will not freeze, you can evade combos using dash",
    Default = false,
    Callback = toggleNoFreeze
})

-- // No jump bypass
local NoJumpConnection = nil

local function toggleNoJump(state)
    if state then
        NoJumpConnection = RunService.RenderStepped:Connect(function()
            local character = Players.LocalPlayer.Character
            if character then
                local noJump = character:FindFirstChild("NoJump")
                if noJump then noJump:Destroy() end
            end
        end)
    else
        -- Desconecta o evento se estiver ativo
        if NoJumpConnection then
            NoJumpConnection:Disconnect()
            NoJumpConnection = nil
        end
    end
end

Tabs.Exploits:AddToggle("NoJumpToggle", {
    Title = "No Jump Bypass",
    Description = "Allows you to jump even if the game tries to prevent it",
    Default = false,
    Callback = toggleNoJump
})

-- // No slow
local NoSlowConnection = nil

local function toggleNoSlow(state)
    if state then
        NoSlowConnection = RunService.RenderStepped:Connect(function()
            local character = Players.LocalPlayer.Character
            if character then
                local slowed = character:FindFirstChild("Slowed")
                if slowed then slowed:Destroy() end
            end
        end)
    else
        -- Desconecta o evento se estiver ativo
        if NoSlowConnection then
            NoSlowConnection:Disconnect()
            NoSlowConnection = nil
        end
    end
end

Tabs.Exploits:AddToggle("NoSlowToggle", {
    Title = "No Slow",
    Description = "Removes slow effects from your character",
    Default = false,
    Callback = toggleNoSlow
})

-- // No Stun
local NoStunConnection = nil

local function toggleNoStun(state)
    if state then
        NoStunConnection = RunService.RenderStepped:Connect(function()
            local character = Players.LocalPlayer.Character
            if character then
                local stun = character:FindFirstChild("ComboStun")
                local ComboStun = character:FindFirstChild("ComboStun")
                local StopRunning = character:FindFirstChild("StopRunning")
                if ComboStun then
                    ComboStun:Destroy()
                end
                if stun then 
                    stun:Destroy() 
                end
                if StopRunning then
                    StopRunning:Destroy()
                end
            end
        end)
    else
        -- Desconecta o evento se estiver ativo
        if NoStunConnection then
            NoStunConnection:Disconnect()
            NoStunConnection = nil
        end
    end
end

Tabs.Exploits:AddToggle("NoStunToggle", {
    Title = "No Stun",
    Description = "Remove stun.",
    Default = false,
    Callback = toggleNoStun
})


-- // No Block slowdown
local player = game.Players.LocalPlayer
local noBlockConnection1 = nil
local noBlockConnection2 = nil

local function toggleBlock(state)
    if state then
        -- Ativa o bloqueio automático
        local function setupBlockingWatcher(char)
            local function resetBlocking()
                if char:GetAttribute("Blocking") == true then
                    char:SetAttribute("Blocking", false)
                end
            end

            -- Zera imediatamente
            resetBlocking()

            -- Conexão pra quando o atributo mudar
            noBlockConnection1 = char:GetAttributeChangedSignal("Blocking"):Connect(resetBlocking)
        end

        -- Já aplica no personagem atual
        if player.Character then
            setupBlockingWatcher(player.Character)
        end

        -- Também aplica nos próximos personagens
        noBlockConnection2 = player.CharacterAdded:Connect(function(char)
            setupBlockingWatcher(char)
        end)

    else
        -- Desativa
        if noBlockConnection1 then
            noBlockConnection1:Disconnect()
            noBlockConnection1 = nil
        end
        if noBlockConnection2 then
            noBlockConnection2:Disconnect()
            noBlockConnection2 = nil
        end
    end
end

Tabs.Exploits:AddToggle("NoBlockToggle", {
    Title = "No Block Slowdown",
    Description = "no slowdown when blocking",
    Default = false,
    Callback = toggleBlock
})



-- Invisible moves section
Tabs.Exploits:AddSection("Invisible Moves")

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

local blockedAnimationId = "rbxassetid://10470389827"

local connection -- vai guardar a conexão do evento

local function onAnimationPlayed(animTrack)
    if animTrack.Animation.AnimationId == blockedAnimationId then
        animTrack:Stop()
    end
end

local function connectBlock()
    if not connection then
        connection = humanoid.AnimationPlayed:Connect(onAnimationPlayed)
    end
end

local function disconnectBlock()
    if connection then
        connection:Disconnect()
        connection = nil
    end
end

-- Atualiza referências ao renascer e reconecta se toggle estiver ligado
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    
    -- Se o toggle estiver ativo, conecta o evento no novo humanoid
    if blockAnimationToggleState then
        connectBlock()
    end
end)

-- Estado do toggle
local blockAnimationToggleState = false

Tabs.Exploits:AddToggle("BlockAnimationToggle", {
    Title = "No Block Animation",
    Description = "",
    Default = false,
    Callback = function(state)
        blockAnimationToggleState = state
        if state then
            connectBlock()
        else
            disconnectBlock()
        end
    end
})

-- quando o jogador morrer, reconecta o evento
character.Humanoid.Died:Connect(function()
    -- Desconecta o evento se o toggle estiver ativo
    if blockAnimationToggleState then
        disconnectBlock()
    end
end)

-- quando o jogador renascer, reconecta o evento
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")

    -- Se o toggle estiver ativo, conecta o evento no novo humanoid
    if blockAnimationToggleState then
        connectBlock()
    end
end)

-- Prey's Peril section
local blockedAnimationId = "rbxassetid://12351854556"

local connection -- vai guardar a conexão do evento

local function onAnimationPlayed(animTrack)
    if animTrack.Animation.AnimationId == blockedAnimationId then
        animTrack:Stop()
    end
end

local function connectBlock()
    if not connection then
        connection = humanoid.AnimationPlayed:Connect(onAnimationPlayed)
    end
end

local function disconnectBlock()
    if connection then
        connection:Disconnect()
        connection = nil
    end
end

-- Atualiza referências ao renascer e reconecta se toggle estiver ligado
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    
    -- Se o toggle estiver ativo, conecta o evento no novo humanoid
    if blockAnimationToggleState then
        connectBlock()
    end
end)

-- Estado do toggle
local blockAnimationToggleState = false

Tabs.Exploits:AddToggle("BlockAnimationToggle", {
    Title = "Prey's Peril",
    Description = "",
    Default = false,
    Callback = function(state)
        blockAnimationToggleState = state
        if state then
            connectBlock()
        else
            disconnectBlock()
        end
    end
})

-- quando o jogador morrer, reconecta o evento
character.Humanoid.Died:Connect(function()
    -- Desconecta o evento se o toggle estiver ativo
    if blockAnimationToggleState then
        disconnectBlock()
    end
end)

-- quando o jogador renascer, reconecta o evento
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")

    -- Se o toggle estiver ativo, conecta o evento no novo humanoid
    if blockAnimationToggleState then
        connectBlock()
    end
end)

-- Omni directional punch
local blockedAnimationId = "rbxassetid://13927612951"

local connection -- vai guardar a conexão do evento

local function onAnimationPlayed(animTrack)
    if animTrack.Animation.AnimationId == blockedAnimationId then
        animTrack:Stop()
    end
end

local function connectBlock()
    if not connection then
        connection = humanoid.AnimationPlayed:Connect(onAnimationPlayed)
    end
end

local function disconnectBlock()
    if connection then
        connection:Disconnect()
        connection = nil
    end
end

-- Atualiza referências ao renascer e reconecta se toggle estiver ligado
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    
    -- Se o toggle estiver ativo, conecta o evento no novo humanoid
    if blockAnimationToggleState then
        connectBlock()
    end
end)

-- Estado do toggle
local blockAnimationToggleState = false

Tabs.Exploits:AddToggle("BlockAnimationToggle", {
    Title = "Omni Directional Punch",
    Description = "",
    Default = false,
    Callback = function(state)
        blockAnimationToggleState = state
        if state then
            connectBlock()
        else
            disconnectBlock()
        end
    end
})

-- quando o jogador morrer, reconecta o evento
character.Humanoid.Died:Connect(function()
    -- Desconecta o evento se o toggle estiver ativo
    if blockAnimationToggleState then
        disconnectBlock()
    end
end)

-- quando o jogador renascer, reconecta o evento
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")

    -- Se o toggle estiver ativo, conecta o evento no novo humanoid
    if blockAnimationToggleState then
        connectBlock()
    end
end)


-- Serious Punch 
local blockedAnimationId = "rbxassetid://12983333733"

local connection -- vai guardar a conexão do evento

local function onAnimationPlayed(animTrack)
    if animTrack.Animation.AnimationId == blockedAnimationId then
        animTrack:Stop()
    end
end

local function connectBlock()
    if not connection then
        connection = humanoid.AnimationPlayed:Connect(onAnimationPlayed)
    end
end

local function disconnectBlock()
    if connection then
        connection:Disconnect()
        connection = nil
    end
end

-- Atualiza referências ao renascer e reconecta se toggle estiver ligado
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    
    -- Se o toggle estiver ativo, conecta o evento no novo humanoid
    if blockAnimationToggleState then
        connectBlock()
    end
end)

-- Estado do toggle
local blockAnimationToggleState = false

Tabs.Exploits:AddToggle("BlockAnimationToggle", {
    Title = "Serious Punch",
    Description = "",
    Default = false,
    Callback = function(state)
        blockAnimationToggleState = state
        if state then
            connectBlock()
        else
            disconnectBlock()
        end
    end
})

-- quando o jogador morrer, reconecta o evento
character.Humanoid.Died:Connect(function()
    -- Desconecta o evento se o toggle estiver ativo
    if blockAnimationToggleState then
        disconnectBlock()
    end
end)

-- quando o jogador renascer, reconecta o evento
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")

    -- Se o toggle estiver ativo, conecta o evento no novo humanoid
    if blockAnimationToggleState then
        connectBlock()
    end
end)

-- Table flip
local blockedAnimationId = "rbxassetid://11365563255"

local connection -- vai guardar a conexão do evento

local function onAnimationPlayed(animTrack)
    if animTrack.Animation.AnimationId == blockedAnimationId then
        animTrack:Stop()
    end
end

local function connectBlock()
    if not connection then
        connection = humanoid.AnimationPlayed:Connect(onAnimationPlayed)
    end
end

local function disconnectBlock()
    if connection then
        connection:Disconnect()
        connection = nil
    end
end

-- Atualiza referências ao renascer e reconecta se toggle estiver ligado
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    
    -- Se o toggle estiver ativo, conecta o evento no novo humanoid
    if blockAnimationToggleState then
        connectBlock()
    end
end)

-- Estado do toggle
local blockAnimationToggleState = false

Tabs.Exploits:AddToggle("BlockAnimationToggle", {
    Title = "Table Flip",
    Description = "",
    Default = false,
    Callback = function(state)
        blockAnimationToggleState = state
        if state then
            connectBlock()
        else
            disconnectBlock()
        end
    end
})

-- quando o jogador morrer, reconecta o evento
character.Humanoid.Died:Connect(function()
    -- Desconecta o evento se o toggle estiver ativo
    if blockAnimationToggleState then
        disconnectBlock()
    end
end)

-- quando o jogador renascer, reconecta o evento
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")

    -- Se o toggle estiver ativo, conecta o evento no novo humanoid
    if blockAnimationToggleState then
        connectBlock()
    end
end)

-- Hold trashcan
local blockedAnimationId = "rbxassetid://13813448561"

local connection -- vai guardar a conexão do evento

local function onAnimationPlayed(animTrack)
    if animTrack.Animation.AnimationId == blockedAnimationId then
        animTrack:Stop()
    end
end

local function connectBlock()
    if not connection then
        connection = humanoid.AnimationPlayed:Connect(onAnimationPlayed)
    end
end

local function disconnectBlock()
    if connection then
        connection:Disconnect()
        connection = nil
    end
end

-- Atualiza referências ao renascer e reconecta se toggle estiver ligado
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    
    -- Se o toggle estiver ativo, conecta o evento no novo humanoid
    if blockAnimationToggleState then
        connectBlock()
    end
end)

-- Estado do toggle
local blockAnimationToggleState = false

Tabs.Exploits:AddToggle("BlockAnimationToggle", {
    Title = "Hold Trashcan",
    Description = "",
    Default = false,
    Callback = function(state)
        blockAnimationToggleState = state
        if state then
            connectBlock()
        else
            disconnectBlock()
        end
    end
})

-- quando o jogador morrer, reconecta o evento
character.Humanoid.Died:Connect(function()
    -- Desconecta o evento se o toggle estiver ativo
    if blockAnimationToggleState then
        disconnectBlock()
    end
end)

-- quando o jogador renascer, reconecta o evento
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")

    -- Se o toggle estiver ativo, conecta o evento no novo humanoid
    if blockAnimationToggleState then
        connectBlock()
    end
end)
---------------------------------------------------------------------------------
------------------------------ // COMBAT TAB \\ ---------------------------------
---------------------------------------------------------------------------------
-- M1
Tabs.Combat:AddSection("M1")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local localPlayer = Players.LocalPlayer
local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()

-- Tabela para armazenar jogadores detectados
local playersInZone = {}
local isMonitoring = false
local systemEnabled = false -- Controle do toggle

-- Cria a zona de detecção com transparência 0.5
local detectionZone = Instance.new("Part")
detectionZone.Size = Vector3.new(20, 20, 20)
detectionZone.Transparency = 0.5 -- Semi-transparente como solicitado
detectionZone.Anchored = true
detectionZone.CanCollide = false
detectionZone.Name = "MonitoringZone"
detectionZone.Parent = workspace


-- Aplica textura nas 6 faces
local faces = {
	Enum.NormalId.Front,
	Enum.NormalId.Back,
	Enum.NormalId.Left,
	Enum.NormalId.Right,
	Enum.NormalId.Top,
	Enum.NormalId.Bottom
}

for _, face in ipairs(faces) do
	local texture = Instance.new("Texture")
	texture.Texture = "rbxassetid://14250267593"
	texture.Face = face
	texture.StudsPerTileU = 5
	texture.StudsPerTileV = 5
	texture.Parent = detectionZone
end

-- Função para verificar se um jogador está dentro da zona
local function isPlayerInZone(player)
	if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
		return false
	end
	
	local playerPosition = player.Character.HumanoidRootPart.Position
	local zonePosition = detectionZone.Position
	local zoneSize = detectionZone.Size
	
	-- Verifica se o jogador está dentro dos limites da zona
	local distance = (playerPosition - zonePosition).Magnitude
	local maxDistance = math.min(zoneSize.X, zoneSize.Y, zoneSize.Z) / 2
	
	return distance <= maxDistance
end

-- Função para encontrar o jogador mais próximo
local function findClosestPlayer()
	if #playersInZone == 0 then return nil end
	
	local localHRP = character:FindFirstChild("HumanoidRootPart")
	if not localHRP then return nil end
	
	local closestPlayer = nil
	local closestDistance = math.huge
	
	for _, player in ipairs(playersInZone) do
		if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
			local distance = (player.Character.HumanoidRootPart.Position - localHRP.Position).Magnitude
			if distance < closestDistance then
				closestDistance = distance
				closestPlayer = player
			end
		end
	end
	
	return closestPlayer
end

-- Função para teleportar para um jogador
local function teleportToPlayer(targetPlayer)
	if not targetPlayer or not targetPlayer.Character then return end
	
	local localHRP = character:FindFirstChild("HumanoidRootPart")
	local targetHRP = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
	
	if localHRP and targetHRP then
		-- Teleporta ligeiramente atrás do jogador alvo
		local offset = targetHRP.CFrame.LookVector * -3
		localHRP.CFrame = CFrame.new(targetHRP.Position + offset, targetHRP.Position)
		
		print("Teleportado para:", targetPlayer.Name)
	end
end

-- Função para verificar se o jogador local tem o acessório M1ing
local function hasM1ingAccessory()
	if not character then return false end
	
	for _, accessory in ipairs(character:GetChildren()) do
		if accessory:IsA("Accessory") and accessory.Name == "M1ing" then
			return true
		end
	end
	return false
end

-- Sistema de detecção e monitoramento
local function updatePlayersInZone()
	local newPlayersInZone = {}
	
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= localPlayer and isPlayerInZone(player) then
			table.insert(newPlayersInZone, player)
		end
	end
	
	-- Verifica se houve mudanças na lista
	local hasChanges = #newPlayersInZone ~= #playersInZone
	if not hasChanges then
		for i, player in ipairs(newPlayersInZone) do
			if playersInZone[i] ~= player then
				hasChanges = true
				break
			end
		end
	end
	
	if hasChanges then
		playersInZone = newPlayersInZone
		
		if #playersInZone > 0 then
			print("Jogadores detectados na zona:", #playersInZone)
			for _, player in ipairs(playersInZone) do
				print("- " .. player.Name)
			end
			isMonitoring = true
		else
			print("Nenhum jogador na zona. Parando monitoramento.")
			isMonitoring = false
		end
	end
end

-- Conexão principal do sistema
RunService.Heartbeat:Connect(function()
	-- Só funciona se o sistema estiver habilitado
	if not systemEnabled then return end
	
	-- Atualiza posição da zona para seguir o jogador
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if hrp then
		detectionZone.Position = hrp.Position
	end
	
	-- Atualiza lista de jogadores na zona
	updatePlayersInZone()
	
	-- Se está monitorando e tem o acessório M1ing (teleporte contínuo)
	if isMonitoring and hasM1ingAccessory() and #playersInZone > 0 then
		local closestPlayer = findClosestPlayer()
		if closestPlayer then
			teleportToPlayer(closestPlayer)
		end
	end
end)

-- Reconecta quando o personagem respawna
localPlayer.CharacterAdded:Connect(function(newCharacter)
	character = newCharacter
	playersInZone = {}
	isMonitoring = false
	print("Personagem respawnado. Sistema reiniciado.")
end)


-- ===== INTERFACE DE CONTROLE =====

-- Toggle para ligar/desligar o sistema
Tabs.Combat:AddToggle("SystemToggle", {
    Title = "M1 Catch",
    Description = "",
    Default = false,
    Callback = function(state)
        systemEnabled = state
        if state then
    
            detectionZone.Transparency = 0.5 -- Torna visível quando ativo
        else
            -- textura e zona invisível
            detectionZone.Transparency = 1 -- Torna invisível quando desativado
            for _, child in pairs(detectionZone:GetChildren()) do
                if child:IsA("Texture") then
                    child.Transparency = 1 -- Torna texturas invisíveis
                end
            end
            playersInZone = {}
            isMonitoring = false
        end
    end
})

-- Slider para controlar o tamanho da zona
Tabs.Combat:AddSlider("ZoneSize", {
    Title = "Zone Size",
    Description = "",
    Default = 20,
    Min = 5,
    Max = 100,
    Rounding = 1,
    Callback = function(Value)
        detectionZone.Size = Vector3.new(Value, Value, Value)
    end
})

-- Slider para controlar a transparência
Tabs.Combat:AddSlider("ZoneTransparency", {
    Title = "Zone Transparency",
    Description = "",
    Default = 0.5,
    Min = 0,
    Max = 1,
    Rounding = 2,
    Callback = function(Value)
        detectionZone.Transparency = Value
        -- Atualiza todas as texturas também
        for _, child in pairs(detectionZone:GetChildren()) do
            if child:IsA("Texture") then
                child.Transparency = Value
            end
        end
    end
})

Tabs.Combat:AddSection("Auto Block [BETA]")


local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local localPlayer = Players.LocalPlayer

-- Variáveis de controle
local isToggleEnabled = false
local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
local detectionZone = nil
local heartbeatConnection = nil
local followConnection = nil
local pressedPlayers = {}
local characterConnection = nil
local zoneTransparency = 0.5 -- Valor padrão da transparência
local zoneSize = 20 -- Valor padrão do tamanho

-- Função para atualizar referência do personagem
local function updateCharacter()
    character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
end

-- Função para criar a zona de detecção
local function createDetectionZone()
    -- Cria a zona de detecção invisível com textura
    detectionZone = Instance.new("Part")
    detectionZone.Size = Vector3.new(zoneSize, zoneSize, zoneSize) -- usa o valor do slider
    detectionZone.Transparency = zoneTransparency -- usa o valor do slider
    detectionZone.Anchored = true
    detectionZone.CanCollide = false
    detectionZone.Name = "ShieldZone"
    detectionZone.Parent = workspace
    
    -- Aplica textura nas 6 faces
    local faces = {
        Enum.NormalId.Front,
        Enum.NormalId.Back,
        Enum.NormalId.Left,
        Enum.NormalId.Right,
        Enum.NormalId.Top,
        Enum.NormalId.Bottom
    }
    
    for _, face in ipairs(faces) do
        local texture = Instance.new("Texture")
        texture.Texture = "rbxassetid://14250267593"
        texture.Face = face
        texture.StudsPerTileU = 5
        texture.StudsPerTileV = 5
        texture.Transparency = zoneTransparency -- texturas também seguem a transparência
        texture.Parent = detectionZone
    end
end

-- Função para destruir a zona de detecção
local function destroyDetectionZone()
    if detectionZone then
        detectionZone:Destroy()
        detectionZone = nil
    end
end

-- Verifica se personagem está dentro do escudo
local function isInsideZone(char)
    if not detectionZone then return false end
    
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then
        local distance = (hrp.Position - detectionZone.Position).Magnitude
        return distance <= (detectionZone.Size.X / 2)
    end
    return false
end

-- Função para parar conexões (sem destruir zona)
local function stopConnections()
    if heartbeatConnection then
        heartbeatConnection:Disconnect()
        heartbeatConnection = nil
    end
    
    if followConnection then
        followConnection:Disconnect()
        followConnection = nil
    end
    
    -- Libera todos os players presos
    for player, _ in pairs(pressedPlayers) do
        if character and character:FindFirstChild("Communicate") then
            local args = {
                {
                    Goal = "KeyRelease",
                    Key = Enum.KeyCode.F
                }
            }
            character:FindFirstChild("Communicate"):FireServer(unpack(args))
        end
    end
    
    -- Limpa a lista
    pressedPlayers = {}
end

-- Função para iniciar o sistema
local function startShieldSystem()
    -- Para conexões existentes primeiro
    stopConnections()
    
    -- Atualiza personagem
    updateCharacter()
    
    -- Cria zona se não existir
    if not detectionZone then
        createDetectionZone()
    end
    
    -- Zona segue o jogador
    followConnection = RunService.Heartbeat:Connect(function()
        if detectionZone and character then
            local hrp = character:FindFirstChild("HumanoidRootPart")
            if hrp then
                detectionZone.Position = hrp.Position
            end
        end
    end)
    
    -- Verificação contínua
    heartbeatConnection = RunService.Heartbeat:Connect(function()
        if not character or not character:FindFirstChild("Communicate") then
            return -- Aguarda o personagem estar pronto
        end
        
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer and player.Character then
                if isInsideZone(player.Character) then
                    local hasM1ing = player.Character:FindFirstChild("M1ing")
                    -- Se tem o acessório e ainda não pressionou
                    if hasM1ing and not pressedPlayers[player] then
                        pressedPlayers[player] = true
                       
                        -- Executa KeyPress
                        local args = {
                            {
                                Goal = "KeyPress",
                                Key = Enum.KeyCode.F
                            }
                        }
                        character:WaitForChild("Communicate"):FireServer(unpack(args))
                    end
                    -- Se perdeu o acessório e já tinha pressionado
                    if not hasM1ing and pressedPlayers[player] then
                        pressedPlayers[player] = nil
                        -- Executa KeyRelease
                        local args = {
                            {
                                Goal = "KeyRelease",
                                Key = Enum.KeyCode.F
                            }
                        }
                        character:WaitForChild("Communicate"):FireServer(unpack(args))
                    end
                else
                    -- Fora da zona, liberar se estava preso
                    if pressedPlayers[player] then
                        pressedPlayers[player] = nil
                        local args = {
                            {
                                Goal = "KeyRelease",
                                Key = Enum.KeyCode.F
                            }
                        }
                        character:WaitForChild("Communicate"):FireServer(unpack(args))
                    end
                end
            end
        end
    end)
end

-- Função para parar o sistema completamente
local function stopShieldSystem()
    -- Para todas as conexões
    stopConnections()
    
    if characterConnection then
        characterConnection:Disconnect()
        characterConnection = nil
    end
    
    -- Destroi a zona
    destroyDetectionZone()
end

-- Função para lidar com respawn do personagem
local function onCharacterAdded(newCharacter)
    character = newCharacter
    -- Se o toggle estiver ativado, reposiciona a zona e reinicia conexões
    if isToggleEnabled then
        -- Aguarda um pouco para garantir que o personagem carregou completamente
        task.wait(1)
        -- Se a zona existe, reposiciona para o novo personagem
        if detectionZone then
            local hrp = character:FindFirstChild("HumanoidRootPart")
            if hrp then
                detectionZone.Position = hrp.Position
                -- Reparenta a zona para o workspace para garantir que funcione
                detectionZone.Parent = workspace
            end
            -- Para e reinicia as conexões com o novo personagem
            stopConnections()
            -- Zona segue o jogador
            followConnection = RunService.Heartbeat:Connect(function()
                if detectionZone and character then
                    local hrp = character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        detectionZone.Position = hrp.Position
                    end
                end
            end)
            
            -- Verificação contínua
            heartbeatConnection = RunService.Heartbeat:Connect(function()
                if not character or not character:FindFirstChild("Communicate") then
                    return -- Aguarda o personagem estar pronto
                end
                
                for _, player in ipairs(Players:GetPlayers()) do
                    if player ~= localPlayer and player.Character then
                        if isInsideZone(player.Character) then
                            local hasM1ing = player.Character:FindFirstChild("M1ing")
                            -- Se tem o acessório e ainda não pressionou
                            if hasM1ing and not pressedPlayers[player] then
                                pressedPlayers[player] = true
                               
                                -- Executa KeyPress
                                local args = {
                                    {
                                        Goal = "KeyPress",
                                        Key = Enum.KeyCode.F
                                    }
                                }
                                character:WaitForChild("Communicate"):FireServer(unpack(args))
                            end
                            -- Se perdeu o acessório e já tinha pressionado
                            if not hasM1ing and pressedPlayers[player] then
                                pressedPlayers[player] = nil
                                -- Executa KeyRelease
                                local args = {
                                    {
                                        Goal = "KeyRelease",
                                        Key = Enum.KeyCode.F
                                    }
                                }
                                character:WaitForChild("Communicate"):FireServer(unpack(args))
                            end
                        else
                            -- Fora da zona, liberar se estava preso
                            if pressedPlayers[player] then
                                pressedPlayers[player] = nil
                                local args = {
                                    {
                                        Goal = "KeyRelease",
                                        Key = Enum.KeyCode.F
                                    }
                                }
                                character:WaitForChild("Communicate"):FireServer(unpack(args))
                            end
                        end
                    end
                end
            end)
        else
            -- Se não existe zona, cria uma nova
            startShieldSystem()
        end
    end
end

-- Conecta ao evento de respawn
characterConnection = localPlayer.CharacterAdded:Connect(onCharacterAdded)

-- Slider para controlar tamanho da zona
Tabs.Combat:AddSlider("ZoneSizeSlider", {
    Title = "Zone Size",
    Description = "",
    Default = 20,
    Min = 5,
    Max = 50,
    Rounding = 1,
    Callback = function(Value)
        zoneSize = Value
        -- Atualiza o tamanho da zona se ela existir
        if detectionZone then
            detectionZone.Size = Vector3.new(zoneSize, zoneSize, zoneSize)
        end
    end
})

-- Slider para controlar transparência
Tabs.Combat:AddSlider("ZoneTransparencySlider", {
    Title = "Zone Transparency",
    Description = "",
    Default = 0.5,
    Min = 0,
    Max = 1,
    Rounding = 2,
    Callback = function(Value)
        zoneTransparency = Value
        -- Atualiza a transparência da zona e texturas se ela existir
        if detectionZone then
            detectionZone.Transparency = zoneTransparency
            -- Atualiza todas as texturas também
            for _, child in pairs(detectionZone:GetChildren()) do
                if child:IsA("Texture") then
                    child.Transparency = zoneTransparency
                end
            end
        end
    end
})

-- Toggle do sistema
local Toggle = Tabs.Combat:AddToggle("ShieldZoneToggle", {
    Title = "Auto block M1ing (Need to reactivate after respawn)", 
    Description = "automatically blocks M1ing players in a zone around you",
    Default = false,
    Callback = function(state)
        isToggleEnabled = state
        if state then
            startShieldSystem()
        else
            stopShieldSystem()
        end
    end 
})

-- Monitora mudanças no toggle para respawn
Toggle:OnChanged(function()
    if isToggleEnabled and character then
        -- Se o toggle estiver ativo e houver personagem, garante que o sistema está rodando
        if not detectionZone or not heartbeatConnection or not followConnection then
            startShieldSystem()
        end
    end
end)

-- Extra damage

Tabs.Combat:AddSection("Extra Damage (Hero Hunter's Second Skill)")

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local animationId = "rbxassetid://12296113986"

-- Variáveis de controle
local toggleActive = false
local returnToOriginal = true -- Nova variável para controlar o retorno
local teleportDistance = 100 -- Valor padrão
local animationConnection = nil
local characterConnection = nil
local originalPosition = nil
local currentAnimationTrack = nil

-- Função para configurar o personagem
local function setupCharacter(character)
    if not character then return end
    
    local humanoid = character:WaitForChild("Humanoid")
    local hrp = character:WaitForChild("HumanoidRootPart")
    local animation = Instance.new("Animation")
    animation.AnimationId = animationId
    local animationTrack = humanoid:LoadAnimation(animation)
    
    -- Desconecta conexão anterior se existir
    if animationConnection then
        animationConnection:Disconnect()
    end
    
    -- Conecta o evento da animação apenas se o toggle estiver ativo
    if toggleActive then
        animationConnection = humanoid.AnimationPlayed:Connect(function(track)
            if toggleActive and track.Animation.AnimationId == animationId then
                -- Salva a posição original
                originalPosition = hrp.CFrame
                currentAnimationTrack = track
                
                -- Teleporta o personagem na distância definida pelo slider
                wait(1)
                local currentPos = hrp.Position
                hrp.CFrame = CFrame.new(currentPos.X, currentPos.Y + teleportDistance, currentPos.Z)
                
                -- Conecta o evento de parada da animação para voltar à posição original (apenas se o toggle estiver ativo)
                local stoppedConnection
                stoppedConnection = track.Stopped:Connect(function()
                    if originalPosition and returnToOriginal then
                        hrp.CFrame = originalPosition
                        print("Returned to original position.")
                    end
                    originalPosition = nil
                    stoppedConnection:Disconnect()
                end)
            end
        end)
    end
end

-- Configura o personagem inicial
setupCharacter(player.Character)

-- Configura personagem quando for recriado
characterConnection = player.CharacterAdded:Connect(setupCharacter)

-- Toggle para ativar/desativar o teleporte
Tabs.Combat:AddToggle("ExtraDamageToggle", {
    Title = "Extra Damage (Lethal Whirlwind Stream Skill)",
    Description = "",
    Default = false,
    Callback = function(state)
        toggleActive = state
        
        if state then
            -- Reconfigura o personagem atual com o toggle ativo
            if player.Character then
                setupCharacter(player.Character)
            end
        else
            -- Desconecta o evento da animação se existir
            if animationConnection then
                animationConnection:Disconnect()
                animationConnection = nil
            end
        end
    end
})

-- Toggle para escolher se quer voltar à posição original
Tabs.Combat:AddToggle("ReturnToOriginalToggle", {
    Title = "Teleport Return to Original Position",
    Description = "Choose if you want to return to original position when animation stops",
    Default = false,
    Callback = function(state)
        returnToOriginal = state
        
        if state then
            print("Return to original position: ON")
        else
            print("Return to original position: OFF")
        end
    end
})

-- Slider para controlar a distância do teleporte
Tabs.Combat:AddSlider("TeleportDistance", {
    Title = "Teleport Distance",
    Description = "",
    Default = 100,
    Min = 100,
    Max = 1000,
    Rounding = 1,
    Callback = function(Value)
        teleportDistance = Value
    end
})

-- Skill Bring Player
Tabs.Combat:AddSection("Skill Bring/Teleport")

local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- IDs das animações
local animationIds = {
    "rbxassetid://12296113986", -- Animação 1
    "rbxassetid://12273188754"  -- Animação 2
}

-- Variáveis de controle
local toggleActive = false
local returnToOriginal = false
local animationConnection = nil
local characterConnection = nil
local myOriginalPosition = nil

-- Localizações disponíveis
local locations = {
    ["Void"] = CFrame.new(0, -492, 0),
    ["Atomic Room"] = CFrame.new(1079, 155, 23003),
    ["Death Counter Room"] = CFrame.new(-92, 29, 20347),
    ["Baseplate"] = CFrame.new(968, 20, 23088),
    ["Middle of Map"] = CFrame.new(148, 441, 27), -- Ajuste conforme necessário
    ["Mountain 1"] = CFrame.new(266, 699, 458), -- Ajuste conforme necessário
    ["Mountain 2"] = CFrame.new(551, 630, -265), -- Ajuste conforme necessário
    ["Mountain 3"] = CFrame.new(-107, 642, -328)  -- Ajuste conforme necessário
}

-- Posição selecionada (padrão é a primeira)
local selectedLocation = "Void"
local targetPosition = locations[selectedLocation]

-- Função para verificar se a animação é uma das duas
local function isTargetAnimation(animId)
    for _, targetId in pairs(animationIds) do
        if animId == targetId then
            return true
        end
    end
    return false
end

-- Função para configurar o personagem
local function setupCharacter(character)
    if not character then return end
    
    local humanoid = character:WaitForChild("Humanoid")
    local hrp = character:WaitForChild("HumanoidRootPart")
    
    -- Desconecta conexão anterior se existir
    if animationConnection then
        animationConnection:Disconnect()
    end
    
    -- Conecta o evento da animação apenas se o toggle estiver ativo
    if toggleActive then
        animationConnection = humanoid.AnimationPlayed:Connect(function(track)
            if toggleActive and isTargetAnimation(track.Animation.AnimationId) then
                -- Salva posição original se for para retornar
                if returnToOriginal then
                    myOriginalPosition = hrp.CFrame
                end
                
                -- Aguarda um segundo e teleporta você para a posição selecionada
                wait(1)
                hrp.CFrame = targetPosition
                
                -- Conecta o evento de parada da animação para retornar à posição original
                local stoppedConnection
                stoppedConnection = track.Stopped:Connect(function()
                    if returnToOriginal and myOriginalPosition then
                        hrp.CFrame = myOriginalPosition
                        myOriginalPosition = nil
                    end
                    stoppedConnection:Disconnect()
                end)
            end
        end)
    end
end

-- Configura o personagem inicial
setupCharacter(player.Character)

-- Configura personagem quando for recriado
characterConnection = player.CharacterAdded:Connect(setupCharacter)

-- Dropdown para escolher a localização
Tabs.Combat:AddDropdown("LocationDropdown", {
    Title = "Teleport Location",
    Description = "Choose where to teleport when using Hero Hunter skills",
    Values = {"Void", "Atomic Room", "Death Counter Room", "Baseplate", "Middle of Map", "Mountain 1", "Mountain 2", "Mountain 3"},
    Multi = false,
    Default = 1,
    Callback = function(Value)
        selectedLocation = Value
        targetPosition = locations[Value]
    end
})

-- Toggle para ativar/desativar o teleporte
Tabs.Combat:AddToggle("BringPlayerToggle", {
    Title = "Auto Teleport",
    Description = "Teleports you to selected location when using Hero Hunter skills",
    Default = false,
    Callback = function(state)
        toggleActive = state
        
        if state then
            -- Reconfigura o personagem atual com o toggle ativo
            if player.Character then
                setupCharacter(player.Character)
            end
        else
            -- Desconecta o evento da animação se existir
            if animationConnection then
                animationConnection:Disconnect()
                animationConnection = nil
            end
        end
    end
})

-- Toggle para escolher se quer retornar à posição original
Tabs.Combat:AddToggle("ReturnToOriginalToggle", {
    Title = "TP Back",
    Description = "Return to original position when animation stops",
    Default = false,
    Callback = function(state)
        returnToOriginal = state
    end
})

---------------------------------------------------------------------------------
------------------------------ // TELEPORTS TAB \\ ------------------------------
---------------------------------------------------------------------------------
-- Variables
local function getHumanoidRootPart()
    local player = game:GetService("Players").LocalPlayer
    if not player.Character then return nil end
    return player.Character:FindFirstChild("HumanoidRootPart")
end

local savedPosition = Vector3.new(0, 0, 0) -- Posição salva inicial

-- Botão para salvar a posição atual
Tabs.Teleport:AddButton({
    Title = "Save Position",
    Description = "Save your current position",
    Callback = function()
        local hrp = getHumanoidRootPart()
        if hrp then
            local position = hrp.Position
            savedPosition = position
            print("Position saved: " .. tostring(position))
        end
    end
})

-- Botão para teleportar para a posição salva
Tabs.Teleport:AddButton({
    Title = "Teleport to Saved Position",
    Description = "Teleport to the saved position",
    Callback = function()
        local hrp = getHumanoidRootPart()
        if hrp then
            hrp.CFrame = CFrame.new(savedPosition)
        end
    end
})

-- Teleport to Atomic Room
Tabs.Teleport:AddButton({
    Title = "Atomic Room",
    Description = "Teleport to Atomic Room",
    Callback = function()
        local hrp = getHumanoidRootPart()
        if hrp then
            hrp.CFrame = CFrame.new(1079, 155, 23003)
        end
    end
})

-- Teleport to Death Counter room -92, 29, 20347
Tabs.Teleport:AddButton({
    Title = "Death Counter Room",
    Description = "Teleport to Death Counter Room",
    Callback = function()
        local hrp = getHumanoidRootPart()
        if hrp then
            hrp.CFrame = CFrame.new(-92, 29, 20347)
        end
    end
})

-- Teleport to Void 0, -492, 0
Tabs.Teleport:AddButton({
    Title = "Void",
    Description = "kill players but not you",
    Callback = function()
        local hrp = getHumanoidRootPart()
        if hrp then
            hrp.CFrame = CFrame.new(0, -492, 0)
        end
    end
})

-- Teleport to Baseplate 968, 20, 23088
Tabs.Teleport:AddButton({
    Title = "Baseplate",
    Description = "Teleport to Baseplate",
    Callback = function()
        local hrp = getHumanoidRootPart()
        if hrp then
            hrp.CFrame = CFrame.new(968, 20, 23088)
        end
    end
})

-- Teleport to middle of map 148, 441, 27
Tabs.Teleport:AddButton({
    Title = "Middle of Map",
    Description = "Teleport to middle of map",
    Callback = function()
        local hrp = getHumanoidRootPart()
        if hrp then
            hrp.CFrame = CFrame.new(148, 441, 27)
        end
    end
})

-- Teleport to moutain 1 266, 699, 458
Tabs.Teleport:AddButton({
    Title = "Mountain 1",
    Description = "Teleport to Mountain 1",
    Callback = function()
        local hrp = getHumanoidRootPart()
        if hrp then
            hrp.CFrame = CFrame.new(266, 699, 458)
        end
    end
})

-- Teleport to moutain 2 551, 630, -265
Tabs.Teleport:AddButton({
    Title = "Mountain 2",
    Description = "Teleport to Mountain 2",
    Callback = function()
        local hrp = getHumanoidRootPart()
        if hrp then
            hrp.CFrame = CFrame.new(551, 630, -265)
        end
    end
})

-- Teleport to moutain 3 -107, 642, -328
Tabs.Teleport:AddButton({
    Title = "Mountain 3",
    Description = "Teleport to Mountain 3",
    Callback = function()
        local hrp = getHumanoidRootPart()
        if hrp then
            hrp.CFrame = CFrame.new(-107, 642, -328)
        end
    end
})

-- Teleport to trap 1 378, 440, 448
Tabs.Teleport:AddButton({
    Title = "Trap 1",
    Description = "Teleport to Trap 1",
    Callback = function()
        local hrp = getHumanoidRootPart()
        if hrp then
            hrp.CFrame = CFrame.new(378, 440, 448)
        end
    end
})

-- Teleport to trap 2 287, 440, 481
Tabs.Teleport:AddButton({
    Title = "Trap 2",
    Description = "Teleport to Trap 2",
    Callback = function()
        local hrp = getHumanoidRootPart()
        if hrp then
            hrp.CFrame = CFrame.new(287, 440, 481)
        end
    end
})

-- Teleport to corner 1 -226, 440, -415 
Tabs.Teleport:AddButton({
    Title = "Corner 1",
    Description = "Teleport to Corner 1",
    Callback = function()
        local hrp = getHumanoidRootPart()
        if hrp then
            hrp.CFrame = CFrame.new(-226, 440, -415)
        end
    end
})

-- Teleport to corner 2 526, 440, 481
Tabs.Teleport:AddButton({
    Title = "Corner 2",
    Description = "Teleport to Corner 2",
    Callback = function()
        local hrp = getHumanoidRootPart()
        if hrp then
            hrp.CFrame = CFrame.new(526, 440, 481)
        end
    end
})

-------------------------------------------------------------------------
------------------------- // ANIMATIONS \\ ------------------------------
-------------------------------------------------------------------------
Tabs.Animations:AddSection("Walk/Run Animations")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local blockedAnimations = {}
local currentAnimId = nil
local currentTrack = nil
local humanoid, rootPart

-- Trocar animação personalizada
local function updateReplacementAnimation(newId)
	if newId == nil or newId == "" then
		currentAnimId = nil
		if currentTrack then
			currentTrack:Stop()
			currentTrack = nil
		end
		return
	end

	currentAnimId = "rbxassetid://" .. tostring(newId)

	if currentTrack then
		currentTrack:Stop()
		currentTrack = nil
	end

	if humanoid then
		local anim = Instance.new("Animation")
		anim.AnimationId = currentAnimId
		currentTrack = humanoid:LoadAnimation(anim)
	end
end

-- Aplica listeners ao personagem atual
local function setupCharacter(char)
	humanoid = char:WaitForChild("Humanoid")
	rootPart = char:WaitForChild("HumanoidRootPart")

	-- Reaplica a animação após respawn
	if currentAnimId then
		local anim = Instance.new("Animation")
		anim.AnimationId = currentAnimId
		currentTrack = humanoid:LoadAnimation(anim)
	end

	-- Bloqueia animações padrão quando necessário
	humanoid.AnimationPlayed:Connect(function(track)
		if blockedAnimations[track.Animation.AnimationId] then
			track:Stop()

			if rootPart.Velocity.Magnitude > 1 and currentTrack and not currentTrack.IsPlaying then
				currentTrack.Looped = true
				currentTrack:Play()
			end
		end
	end)
end

-- Para a animação quando parar de andar
RunService.RenderStepped:Connect(function()
	if currentTrack and currentTrack.IsPlaying and rootPart and rootPart.Velocity.Magnitude <= 1 then
		currentTrack:Stop()
	end
end)

-- Detectar respawn
player.CharacterAdded:Connect(setupCharacter)
if player.Character then
	setupCharacter(player.Character)
end

-- Botão padrão
Tabs.Animations:AddButton({
	Title = "Default",
	Description = "",
	Callback = function()
		blockedAnimations["rbxassetid://7815618175"] = nil
		blockedAnimations["rbxassetid://7807831448"] = nil
		updateReplacementAnimation(nil)
	end
})

-- Botões customizados
local function addCustomAnimButton(title, id)
	Tabs.Animations:AddButton({
		Title = title,
		Description = "",
		Callback = function()
			blockedAnimations["rbxassetid://7815618175"] = true
			blockedAnimations["rbxassetid://7807831448"] = true
			updateReplacementAnimation(id)
		end
	})
end

addCustomAnimButton("Helicopter", 17862998594)
addCustomAnimButton("Hunter", 15962326593)
addCustomAnimButton("March", 15962443652)
addCustomAnimButton("Gojo", 18897115785)
addCustomAnimButton("wtf", 17122254184)
addCustomAnimButton("Girl", 17861862787)
addCustomAnimButton("Girl 2", 17861893094)
addCustomAnimButton("Sword", 17120635926)
addCustomAnimButton("Runner", 18897724289)
addCustomAnimButton("Runner 2", 95575238948327)


-- [[ Idle ]]

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:WaitForChild("Animator")

local currentAnimationId = "rbxassetid://0" -- Idle padrão
local animationTrack = nil

-- Função para tocar a animação
local function playAnimation(id)
	if animationTrack then
		animationTrack:Stop()
	end

	local animation = Instance.new("Animation")
	animation.AnimationId = id

	animationTrack = animator:LoadAnimation(animation)
	animationTrack:Play()
end

-- Verifica se está se movendo
local function isMoving()
	return humanoid.MoveDirection.Magnitude > 0
end

-- Atualiza referência ao renascer
local function setupCharacter(char)
	character = char
	humanoid = character:WaitForChild("Humanoid")
	animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:WaitForChild("Animator")
	animationTrack = nil
end

-- Detecta respawn
player.CharacterAdded:Connect(setupCharacter)

-- Loop da idle
task.spawn(function()
	while true do
		if not isMoving() then
			if currentAnimationId ~= "rbxassetid://0" and (not animationTrack or not animationTrack.IsPlaying) then
				playAnimation(currentAnimationId)
			end
		else
			if animationTrack and animationTrack.IsPlaying then
				animationTrack:Stop()
			end
		end
		task.wait(0.1)
	end
end)

-- UI
Tabs.Animations:AddSection("Idle")

-- Função para criar botões
local function addIdleButton(name, assetId)
	Tabs.Animations:AddButton({
		Title = name,
		Description = "",
		Callback = function()
			currentAnimationId = assetId
			if animationTrack then
				animationTrack:Stop()
			end
		end
	})
end

-- Adiciona os botões com animações
addIdleButton("Default", "rbxassetid://0")
addIdleButton("Fly", "rbxassetid://17124061663")
addIdleButton("Fly 2", "rbxassetid://18897538537")
addIdleButton("Fly 3", "rbxassetid://14840458512")
addIdleButton("Unknown", "rbxassetid://18897713456")
addIdleButton("Watch", "rbxassetid://18897733312")
addIdleButton("confident", "rbxassetid://17109012516")
addIdleButton("Aka Stance", "rbxassetid://118383042869348")
addIdleButton("Ao Stance", "rbxassetid://113201609340793")
addIdleButton("Helicopter", "rbxassetid://17862998594")
addIdleButton("Perfect Concentration", "rbxassetid://102959457211902")
addIdleButton("Sit", "rbxassetid://114499085231058")
addIdleButton("Sit 2", "rbxassetid://18450698238")
addIdleButton("wtf", "rbxassetid://17122254184")
addIdleButton("Insane", "rbxassetid://104862750267967")
addIdleButton("Insane 2", "rbxassetid://127234845846317")

-- M1 
Tabs.Animations:AddSection("M1 Attack Animations")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- Tabela de animações M1
local v3 = {}
v3.BaseM1 = {
	["Fist"] = {
		10469493270,
		10469630950,
		10469639222,
		10469643643
	},
	["Bat"] = {
		14004222985,
		13997092940,
		14001963401,
		14136436157
	},
	["Ninjato"] = {
		13370310513,
		13390230973,
		13378751717,
		13378708199
	},
	["Katana"] = {
		15259161390,
		15240216931,
		15240176873,
		15162694192
	},
	["LightningFist"] = {
		89044067797964,
		74334194837918,
		94353845974131,
		80601239139774
	},
	["HunterFist"] = {
		13532562418,
		13532600125,
		13532604085,
		13294471966
	},
	["CyborgFist"] = {
		13491635433,
		13296577783,
		13295919399,
		13295936866
	},
	["EsperFist"] = {
		16515503507,
		16515520431,
		16515448089,
		16552234590
	},
	["KJFist"] = {
		17325510002,
		17325513870,
		17325522388,
		17325537719
	},
	["PurpleFist"] = {
		17889458563,
		17889461810,
		17889471098,
		17889290569
	}
}

-- Variáveis globais
local originalToReplacement = {}
local selectedCharacterType = "Fist" -- Padrão
local selectedCustomSet = nil
local humanoid, rootPart

-- Converte IDs para formato rbxassetid
local function formatAnimId(id)
	return "rbxassetid://" .. tostring(id)
end

-- Dropdown para selecionar o tipo de personagem atual
local CharacterDropdown = Tabs.Animations:AddDropdown("CharacterType", {
	Title = "Set your current Character Type",
	Description = "Select your current character type",
	Values = {"Fist", "Bat", "Ninjato", "Katana", "LightningFist", "HunterFist", "CyborgFist", "EsperFist", "KJFist", "PurpleFist"},
	Multi = false,
	Default = 1,
})

-- Atualiza o tipo de personagem selecionado
CharacterDropdown:OnChanged(function(value)
	selectedCharacterType = value
	
	-- Reaplica as substituições se houver alguma ativa
	if selectedCustomSet then
		setM1Replacement(v3.BaseM1[selectedCustomSet])
	end
end)

-- Define qual conjunto de animações usar
local function setM1Replacement(newSet)
	originalToReplacement = {}
	
	if newSet and selectedCharacterType then
		-- Usa as animações do tipo de personagem selecionado como base
		local originalSet = v3.BaseM1[selectedCharacterType]
		
		-- Mapeia cada animação original para a nova
		for i = 1, #originalSet do
			if newSet[i] then
				originalToReplacement[formatAnimId(originalSet[i])] = formatAnimId(newSet[i])
			end
		end
	end
end

-- Limpa todas as substituições
local function clearM1Replacement()
	originalToReplacement = {}
	selectedCustomSet = nil
end

-- Configura o personagem
local function setupCharacter(char)
	humanoid = char:WaitForChild("Humanoid")
	rootPart = char:WaitForChild("HumanoidRootPart")
	
	-- Intercepta animações M1 e substitui
	local connection
	connection = humanoid.AnimationPlayed:Connect(function(track)
		local animId = track.Animation.AnimationId
		local replacementId = originalToReplacement[animId]
		
		if replacementId then
			track:Stop()
			
			-- Reproduz a animação de substituição
			task.spawn(function()
				task.wait(0.1) -- Pequeno delay para evitar conflitos
				
				local anim = Instance.new("Animation")
				anim.AnimationId = replacementId
				
				local newTrack = humanoid:LoadAnimation(anim)
				newTrack:Play()
			end)
		end
	end)
	
	-- Limpa a conexão quando o personagem for removido
	char.AncestryChanged:Connect(function()
		if not char.Parent then
			connection:Disconnect()
		end
	end)
	
	-- Reaplica as animações após respawn
	if selectedCustomSet then
		task.spawn(function()
			task.wait(1) -- Aguarda o personagem carregar completamente
			setM1Replacement(v3.BaseM1[selectedCustomSet])
		end)
	end
end

-- Detectar respawn
player.CharacterAdded:Connect(setupCharacter)
if player.Character then
	setupCharacter(player.Character)
end

-- Botão para restaurar animações padrão
Tabs.Animations:AddButton({
	Title = "Default M1",
	Description = "",
	Callback = function()
		clearM1Replacement()
	end
})

-- Função para adicionar botões de M1 customizados
local function addM1AnimButton(title, setName)
	Tabs.Animations:AddButton({
		Title = title,
		Description = "",
		Callback = function()
			selectedCustomSet = setName
			setM1Replacement(v3.BaseM1[setName])
		end
	})
end

-- Adiciona botões para cada conjunto de animações M1
addM1AnimButton("Fist M1", "Fist")
addM1AnimButton("Bat M1", "Bat")
addM1AnimButton("Ninjato M1", "Ninjato")
addM1AnimButton("Katana M1", "Katana")
addM1AnimButton("Lightning Fist M1", "LightningFist")
addM1AnimButton("Hunter Fist M1", "HunterFist")
addM1AnimButton("Cyborg Fist M1", "CyborgFist")
addM1AnimButton("Esper Fist M1", "EsperFist")
addM1AnimButton("KJ Fist M1", "KJFist")
addM1AnimButton("Purple Fist M1", "PurpleFist")


----------------------------------------------------------------------------------
------------------------- // Interface Settings \\ -------------------------------
----------------------------------------------------------------------------------

-------------------------- // Botão toggle para mobile \-------------------------
if isMobile then
    local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    local holder = (gethui and gethui()) or playerGui

    local screen = Instance.new("ScreenGui")
    screen.Name = "VeldaTSB_MobileToggle"
    screen.ResetOnSpawn = false
    screen.IgnoreGuiInset = true
    screen.Parent = holder

    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(138, 38)
    button.Position = UDim2.new(0, 12, 0, 12)
    button.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 14
    button.Text = "☰ " .. CONFIG.Brand
    button.Parent = screen

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = button

    local minimized = false
    button.MouseButton1Click:Connect(function()
        minimized = not minimized
        local ok = pcall(function()
            if minimized then Window:Minimize() else Window:Maximize() end
        end)
        if not ok then
            for _, g in ipairs(holder:GetChildren()) do
                if g:IsA("ScreenGui") and string.find(string.lower(g.Name), "fluent") then
                    g.Enabled = not minimized
                end
            end
        end
        button.Text = (minimized and "▣ " or "☰ ") .. CONFIG.Brand
    end)
end

-------------------------- // Interface Settings Fluent \-------------------------
SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({})
InterfaceManager:SetFolder("VeldaTSB")
SaveManager:SetFolder("VeldaTSB/specific-game")
InterfaceManager:BuildInterfaceSection(Tabs.Settings)
SaveManager:BuildConfigSection(Tabs.Settings)
Window:SelectTab(1)
SaveManager:LoadAutoloadConfig()
