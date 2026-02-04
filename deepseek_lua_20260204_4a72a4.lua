--// CAI HUB UI - VERSÃO FINAL LARANJA (COM AUTO INTERACT)
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

pcall(function() CoreGui.CAI_HUB:Destroy() end)

-- =============================================================
-- [ VARIÁVEIS GLOBAIS ]
-- =============================================================
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = Workspace.CurrentCamera
getgenv().CAI_VALUE = 50  -- Valor padrão

-- =============================================================
-- [ FUNÇÃO AUTO INTERACT - INTERAÇÃO AUTOMÁTICA ]
-- =============================================================
local AutoInteractModule = {
    Enabled = false,
    Connections = {},
    InteractRange = 15,
    CurrentPrompt = nil,
    HoldDuration = 0,
    MaxHoldDuration = 3,
    LastInteraction = 0,
    InteractionCooldown = 0.5,
    
    FindNearestPrompt = function(self)
        if not self.Enabled then return nil end
        
        local character = LocalPlayer.Character
        if not character then return nil end
        
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp then return nil end
        
        local nearestPrompt = nil
        local nearestDistance = math.huge
        
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") then
                if obj.Enabled and obj.Visible then
                    local distance = (hrp.Position - obj.Parent.Position).Magnitude
                    if distance <= self.InteractRange and distance < nearestDistance then
                        nearestPrompt = obj
                        nearestDistance = distance
                    end
                end
            end
            
            if obj:IsA("ClickDetector") then
                local distance = (hrp.Position - obj.Parent.Position).Magnitude
                if distance <= self.InteractRange and distance < nearestDistance then
                    nearestPrompt = obj
                    nearestDistance = distance
                end
            end
        end
        
        return nearestPrompt, nearestDistance
    end,
    
    InteractWithPrompt = function(self, prompt)
        if not prompt or not self.Enabled then return end
        
        local currentTime = tick()
        if currentTime - self.LastInteraction < self.InteractionCooldown then
            return
        end
        
        self.LastInteraction = currentTime
        
        if prompt:IsA("ProximityPrompt") then
            if prompt.HoldDuration > 0 then
                prompt:InputHoldBegin()
                task.wait(prompt.HoldDuration)
                prompt:InputHoldEnd()
            else
                prompt:InputHoldBegin()
                task.wait(0.1)
                prompt:InputHoldEnd()
            end
            prompt.Triggered:Fire()
            
        elseif prompt:IsA("ClickDetector") then
            local character = LocalPlayer.Character
            if character then
                prompt:FireServer("MouseClick", character)
                prompt.MouseClick:Fire()
            end
        end
        
        print("[Auto Interact] ✅ Interagiu com:", prompt.Name)
    end,
    
    UpdateInteractions = function(self)
        if not self.Enabled then return end
        
        local prompt, distance = self:FindNearestPrompt()
        if prompt then
            if self.CurrentPrompt ~= prompt then
                self.CurrentPrompt = prompt
                self.HoldDuration = 0
                print("[Auto Interact] 🎯 Novo alvo:", prompt.Name, "Distância:", math.floor(distance))
            end
            
            if distance <= self.InteractRange then
                self:InteractWithPrompt(prompt)
            end
        else
            if self.CurrentPrompt then
                self.CurrentPrompt = nil
                self.HoldDuration = 0
            end
        end
    end,
    
    EnableAutoInteract = function(self)
        if self.Enabled then return end
        
        self.Enabled = true
        print("[Auto Interact] 🤖 Iniciando interação automática...")
        print("[Auto Interact] 📏 Alcance:", self.InteractRange, "studs")
        print("[Auto Interact] ⚡ Cooldown:", self.InteractionCooldown, "segundos")
        
        self.Connections.MainLoop = RunService.Heartbeat:Connect(function()
            if self.Enabled then
                self:UpdateInteractions()
            else
                self.Connections.MainLoop:Disconnect()
            end
        end)
        
        self.Connections.CharacterAdded = LocalPlayer.CharacterAdded:Connect(function()
            task.wait(2)
            self.CurrentPrompt = nil
            self.HoldDuration = 0
        end)
        
        print("[Auto Interact] ✅ Ativado! Interagindo automaticamente com objetos próximos")
    end,
    
    DisableAutoInteract = function(self)
        if not self.Enabled then return end
        
        self.Enabled = false
        self.CurrentPrompt = nil
        self.HoldDuration = 0
        
        for _, connection in pairs(self.Connections) do
            if connection then
                connection:Disconnect()
            end
        end
        self.Connections = {}
        
        print("[Auto Interact] ❌ Desativado")
    end,
    
    SetRange = function(self, newRange)
        self.InteractRange = newRange
        print("[Auto Interact] 📏 Novo alcance:", newRange, "studs")
    end,
    
    Initialize = function(self)
        print("[Auto Interact] 🔄 Módulo carregado (sem auto-ativação)")
    end
}

AutoInteractModule:Initialize()

-- =============================================================
-- [ TABELA DE SCRIPTS REORGANIZADA ]
-- =============================================================
local Scripts = {}

-- =============================================================
-- [ FUNÇÃO SPEED BOOST AVANÇADA ]
-- =============================================================
local SpeedBoostModule = {
    Enabled = false,
    Connections = {},
    OriginalWalkSpeed = 16,
    ForceEnabled = false,
    
    EnableSpeedBoost = function(self)
        if self.Enabled then return end
        self.Enabled = true
        print("[Speed Boost] 🚀 Ativando velocidade avançada...")
        
        self.Connections.heartbeat = RunService.Heartbeat:Connect(function()
            if not self.Enabled then
                self.Connections.heartbeat:Disconnect()
                return
            end
            
            local character = LocalPlayer.Character
            if not character then return end
            
            local humanoid = character:FindFirstChild("Humanoid")
            if not humanoid then return end
            
            local newSpeed = math.clamp(getgenv().CAI_VALUE or 16, 16, 2000)
            
            -- Método 1: Alterar WalkSpeed diretamente
            humanoid.WalkSpeed = newSpeed
            
            -- Método 2: Remover limitadores de velocidade
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BodyVelocity") then
                    if part.Velocity.Magnitude < newSpeed * 0.5 then
                        part:Destroy()
                    end
                end
            end
            
            -- Método 3: Aplicar força extra se necessário
            local hrp = character:FindFirstChild("HumanoidRootPart")
            if hrp and humanoid.MoveDirection.Magnitude > 0 then
                local moveDir = humanoid.MoveDirection
                local currentVel = hrp.AssemblyLinearVelocity
                
                if currentVel.Magnitude < newSpeed then
                    local extraForce = (moveDir * newSpeed * 0.1)
                    hrp.AssemblyLinearVelocity = Vector3.new(
                        currentVel.X + extraForce.X,
                        currentVel.Y,
                        currentVel.Z + extraForce.Z
                    )
                end
            end
        end)
        
        self.Connections.characterAdded = LocalPlayer.CharacterAdded:Connect(function()
            if self.Enabled then
                task.wait(1)
                print("[Speed Boost] 🔄 Personagem novo detectado, reaplicando velocidade...")
            end
        end)
        
        print("[Speed Boost] ✅ Ativado - Velocidade: " .. (getgenv().CAI_VALUE or 16))
    end,
    
    DisableSpeedBoost = function(self)
        if not self.Enabled then return end
        self.Enabled = false
        
        if self.Connections.heartbeat then
            self.Connections.heartbeat:Disconnect()
        end
        if self.Connections.characterAdded then
            self.Connections.characterAdded:Disconnect()
        end
        
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.WalkSpeed = self.OriginalWalkSpeed
            end
        end
        
        print("[Speed Boost] ❌ Desativado")
    end
}

Scripts["Speed Boost"] = {
    On = function() SpeedBoostModule:EnableSpeedBoost() end,
    Off = function() SpeedBoostModule:DisableSpeedBoost() end
}

-- =============================================================
-- [ FUNÇÃO INFINITE JUMP ]
-- =============================================================
local InfiniteJumpModule = {
    jumpEnabled = false,
    defaultJumpPower = 50,
    customJumpPower = getgenv().CAI_VALUE or 50,
    connections = {},
    
    EnableInfiniteJump = function(self)
        if self.jumpEnabled then return end
        self.jumpEnabled = true
        print("[Infinite Jump] 🦘 Ativando...")
        
        self.connections.heartbeat = RunService.Heartbeat:Connect(function()
            if not self.jumpEnabled then
                self.connections.heartbeat:Disconnect()
                return
            end
            
            if getgenv().CAI_VALUE and getgenv().CAI_VALUE ~= self.customJumpPower then
                self.customJumpPower = getgenv().CAI_VALUE
            end
            
            local character = LocalPlayer.Character
            if not character then return end
            
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.JumpPower = self.customJumpPower
            end
        end)
        
        self.connections.jumpInput = UserInputService.JumpRequest:Connect(function()
            if self.jumpEnabled then
                local character = LocalPlayer.Character
                if character then
                    local humanoid = character:FindFirstChild("Humanoid")
                    if humanoid then
                        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end
            end
        end)
        
        print("[Infinite Jump] ✅ Ativado! Poder:", self.customJumpPower)
    end,
    
    DisableInfiniteJump = function(self)
        if not self.jumpEnabled then return end
        self.jumpEnabled = false
        
        for _, conn in pairs(self.connections) do
            if conn then conn:Disconnect() end
        end
        self.connections = {}
        
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.JumpPower = self.defaultJumpPower
            end
        end
        
        print("[Infinite Jump] ❌ Desativado")
    end
}

Scripts["Infinite Jump"] = {
    On = function() InfiniteJumpModule:EnableInfiniteJump() end,
    Off = function() InfiniteJumpModule:DisableInfiniteJump() end
}

-- =============================================================
-- [ FUNÇÃO FLY INTEGRADA ]
-- =============================================================
local FlyModule = {
    isActive = false,
    config = {
        applyVel = true,
        applyRot = true,
        platstand = true,
        applyCFRot = true,
        useBody = false,
        useAnims = true,
        flyAnimR6 = 130025294780390,
        flyAnimR15 = 121812367375506
    },
    connections = {},
    att = nil,
    LV = nil,
    AV = nil,
    FlyTrack = nil,
    char = nil,
    hum = nil,
    root = nil,
    
    CreatePhysics = function(self)
        pcall(function()
            if self.att then self.att:Destroy() end
            if self.LV then self.LV:Destroy() end
            if self.AV then self.AV:Destroy() end
        end)
        
        if not self.root then return end
        
        if self.config.useBody then
            self.LV = Instance.new("BodyVelocity", self.root)
            self.LV.MaxForce = Vector3.zero
            self.LV.Velocity = Vector3.zero
            self.AV = Instance.new("BodyAngularVelocity", self.root)
            self.AV.MaxTorque = Vector3.zero
            self.AV.AngularVelocity = Vector3.zero
        else
            self.att = Instance.new("Attachment", self.root)
            self.att.Name = "CAI_FlyAttachment"
            self.LV = Instance.new("LinearVelocity", self.root)
            self.LV.Name = "CAI_LinearVelocity"
            self.LV.Attachment0 = self.att
            self.LV.ForceLimitMode = Enum.ForceLimitMode.Magnitude
            self.LV.MaxForce = 0
            self.LV.VectorVelocity = Vector3.zero
            self.LV.RelativeTo = Enum.ActuatorRelativeTo.World
            self.AV = Instance.new("AngularVelocity", self.root)
            self.AV.Name = "CAI_AngularVelocity"
            self.AV.Attachment0 = self.att
            self.AV.MaxTorque = 0
            self.AV.AngularVelocity = Vector3.zero
            self.AV.RelativeTo = Enum.ActuatorRelativeTo.World
        end
    end,
    
    PlayFlyAnimation = function(self)
        pcall(function()
            if self.FlyTrack then 
                self.FlyTrack:Stop() 
                self.FlyTrack:Destroy()
                self.FlyTrack = nil
            end
            if not self.config.useAnims or not self.hum then return end
            local anim = Instance.new("Animation")
            anim.AnimationId = "rbxassetid://" .. (self.hum.RigType == Enum.HumanoidRigType.R6 and self.config.flyAnimR6 or self.config.flyAnimR15)
            self.FlyTrack = self.hum:LoadAnimation(anim)
            self.FlyTrack.Priority = Enum.AnimationPriority.Action4
            self.FlyTrack.Looped = true
            self.FlyTrack:Play()
        end)
    end,
    
    StopFlyAnimation = function(self)
        pcall(function()
            if self.FlyTrack then
                self.FlyTrack:Stop()
                self.FlyTrack:Destroy()
                self.FlyTrack = nil
            end
        end)
    end,
    
    EnableFly = function(self)
        if self.isActive then return end
        
        self.char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        self.hum = self.char:WaitForChild("Humanoid")
        self.root = self.char:WaitForChild("HumanoidRootPart")
        
        self:CreatePhysics()
        if not self.LV or not self.AV then 
            warn("[Fly] ✗ Falha ao criar física!")
            return 
        end
        
        if self.config.useBody then
            self.LV.MaxForce = Vector3.new(1,1,1) * math.huge
            self.AV.MaxTorque = Vector3.new(1,1,1) * math.huge
        else
            self.LV.MaxForce = math.huge
            self.AV.MaxTorque = math.huge
        end
        
        self:PlayFlyAnimation()
        self.isActive = true
        
        self.connections.heartbeat = RunService.Heartbeat:Connect(function(dt)
            if not self.isActive or not self.root or not self.hum or not self.LV or not self.AV then return end
            
            if self.config.platstand then
                self.hum.PlatformStand = true
            end
            
            local camCF = CurrentCamera.CFrame
            local move = self.hum.MoveDirection
            local moveVec = Vector3.zero
            
            if move.Magnitude > 0 then
                local direction = (camCF.LookVector * move.Z * -1) + (camCF.RightVector * move.X)
                moveVec = move
                
                if math.abs(camCF.LookVector.Y) > 0.1 then
                    local verticalMove = camCF.LookVector * (move.Z > 0 and 1 or 0)
                    moveVec = (move + Vector3.new(0, camCF.LookVector.Y * 1.5, 0)).Unit
                end
            end
            
            local currentVel = getgenv().CAI_VALUE or 50
            
            if move.Magnitude > 0 then
                if self.config.applyVel then
                    if self.config.useBody then
                        self.LV.Velocity = moveVec * currentVel
                    else
                        self.LV.VectorVelocity = moveVec * currentVel
                    end
                else
                    if self.config.useBody then 
                        self.LV.Velocity = Vector3.zero 
                    else 
                        self.LV.VectorVelocity = Vector3.zero 
                    end
                    self.root.CFrame = CFrame.new(self.root.Position + moveVec * currentVel * dt) * (self.root.CFrame - self.root.Position)
                end
            else
                if self.config.useBody then
                    self.LV.Velocity = Vector3.zero
                else
                    self.LV.VectorVelocity = Vector3.zero
                end
            end
            
            if self.config.applyRot then
                if self.config.useBody then
                    self.AV.MaxTorque = Vector3.new(1,1,1) * math.huge
                    self.AV.AngularVelocity = Vector3.zero
                else
                    self.AV.MaxTorque = math.huge
                    self.AV.AngularVelocity = Vector3.zero
                end
            end
            
            if self.config.applyCFRot then
                self.root.CFrame = CFrame.new(self.root.Position, self.root.Position + camCF.LookVector)
            end
        end)
        
        self.connections.charAdded = LocalPlayer.CharacterAdded:Connect(function(newChar)
            if self.isActive then
                self:DisableFly()
                task.wait(0.5)
                self.char = newChar
                self.hum = newChar:WaitForChild("Humanoid")
                self.root = newChar:WaitForChild("HumanoidRootPart")
                task.wait(0.3)
                self:EnableFly()
            end
        end)
        
        print("[Fly] ✅ Ativado! Velocidade:", getgenv().CAI_VALUE)
    end,
    
    DisableFly = function(self)
        if not self.isActive then return end
        self.isActive = false
        self:StopFlyAnimation()
        for _, conn in pairs(self.connections) do
            if conn then conn:Disconnect() end
        end
        self.connections = {}
        pcall(function()
            if self.att then self.att:Destroy() end
            if self.LV then self.LV:Destroy() end
            if self.AV then self.AV:Destroy() end
        end)
        if self.hum then self.hum.PlatformStand = false end
        print("[Fly] ❌ Desativado")
    end,
    
    Initialize = function(self)
        print("[Fly] 🔄 Sistema carregado")
    end
}

FlyModule:Initialize()
Scripts["Fly"] = {
    On = function() FlyModule:EnableFly() end,
    Off = function() FlyModule:DisableFly() end
}

-- =============================================================
-- [ FUNÇÃO FLY CAR ]
-- =============================================================
local FlyCarModule = {
    isActive = false,
    connections = {},
    
    EnableFlyCar = function(self)
        if self.isActive then return end
        self.isActive = true
        print("[Fly Car] 🚗 Ativando...")
        print("[Fly Car] ⚠️ Função simplificada - Use o Fly normal para veículos")
        print("[Fly Car] ✅ Ativado (modo simplificado)")
    end,
    
    DisableFlyCar = function(self)
        if not self.isActive then return end
        self.isActive = false
        for _, conn in pairs(self.connections) do
            if conn then conn:Disconnect() end
        end
        self.connections = {}
        print("[Fly Car] ❌ Desativado")
    end
}

Scripts["Fly Car"] = {
    On = function() FlyCarModule:EnableFlyCar() end,
    Off = function() FlyCarModule:DisableFlyCar() end
}

-- =============================================================
-- [ FUNÇÃO TOUCH FLING INTEGRADA ]
-- =============================================================
local TouchFlingModule = {
    flingEnabled = false,
    connections = {},
    hiddenfling = false,
    ownFlingActive = false,
    movel = 0.1,
    FLING_DISTANCE = 10,
    
    flingLoop = function(self)
        self.ownFlingActive = true
        while self.hiddenfling and self.flingEnabled do
            RunService.Heartbeat:Wait()
            pcall(function()
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    local hrp = char.HumanoidRootPart
                    local vel = hrp.Velocity
                    local horizontalForce = Vector3.new(vel.X * 20000, 0, vel.Z * 20000)
                    local verticalForce = Vector3.new(0, 5, 0)
                    hrp.Velocity = horizontalForce + verticalForce
                    RunService.RenderStepped:Wait()
                    hrp.Velocity = vel
                    RunService.Stepped:Wait()
                    hrp.Velocity = vel + Vector3.new(0, self.movel, 0)
                    self.movel = -self.movel
                end
            end)
        end
        self.ownFlingActive = false
    end,
    
    EnableFling = function(self)
        if self.flingEnabled then return end
        
        print("[TOUCH FLING] 🚀 Iniciando Touch Fling...")
        self.flingEnabled = true
        
        self.connections.heartbeat = RunService.Heartbeat:Connect(function()
            if not self.flingEnabled then return end
            pcall(function()
                local lpChar = LocalPlayer.Character
                if not lpChar or not lpChar:FindFirstChild("HumanoidRootPart") then return end
                local hrp = lpChar.HumanoidRootPart
                local near = false
                for _, player in pairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                        local targetHRP = player.Character.HumanoidRootPart
                        if (hrp.Position - targetHRP.Position).Magnitude <= self.FLING_DISTANCE then
                            near = true
                            break
                        end
                    end
                end
                if near and not self.hiddenfling then
                    self.hiddenfling = true
                    coroutine.wrap(function() self:flingLoop() end)()
                elseif not near and self.hiddenfling then
                    self.hiddenfling = false
                end
            end)
        end)
        
        print("[TOUCH FLING] ✅ Ativado!")
    end,
    
    DisableFling = function(self)
        if not self.flingEnabled then return end
        
        print("[TOUCH FLING] 🔄 Desativando...")
        self.flingEnabled = false
        self.hiddenfling = false
        
        for _, connection in pairs(self.connections) do
            if connection and connection.Connected then
                connection:Disconnect()
            end
        end
        
        local timeout = 0
        while self.ownFlingActive and timeout < 50 do
            task.wait(0.1)
            timeout = timeout + 1
        end
        
        pcall(function()
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local hrp = char.HumanoidRootPart
                hrp.Velocity = Vector3.new(0, 0, 0)
                hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            end
        end)
        
        self.connections = {}
        print("[TOUCH FLING] ✅ Desativado!")
    end,
    
    Initialize = function(self)
        print("[TOUCH FLING] 🔄 Módulo carregado")
    end
}

TouchFlingModule:Initialize()
Scripts["Touch Fling"] = {
    On = function() TouchFlingModule:EnableFling() end,
    Off = function() TouchFlingModule:DisableFling() end
}

-- =============================================================
-- [ FUNÇÃO ANTI-FLING INTEGRADA ]
-- =============================================================
local AntiFlingModule = {
    antiFlingEnabled = false,
    MAX_VEL = 50,
    connections = {},
    
    EnableAntiFling = function(self)
        if self.antiFlingEnabled then return end
        
        print("[ANTI-FLING] 🛡️ Iniciando proteção...")
        self.antiFlingEnabled = true
        
        self.connections.heartbeat = RunService.Heartbeat:Connect(function()
            if not self.antiFlingEnabled then return end
            
            local char = LocalPlayer.Character
            if not char then return end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            
            pcall(function()
                if math.abs(hrp.Velocity.X) > self.MAX_VEL or math.abs(hrp.Velocity.Z) > self.MAX_VEL then
                    hrp.Velocity = Vector3.new(0, hrp.Velocity.Y, 0)
                end
                
                if math.abs(hrp.AssemblyLinearVelocity.X) > self.MAX_VEL or math.abs(hrp.AssemblyLinearVelocity.Z) > self.MAX_VEL then
                    hrp.AssemblyLinearVelocity = Vector3.new(0, hrp.AssemblyLinearVelocity.Y, 0)
                end
                
                for _, obj in pairs(hrp:GetChildren()) do
                    if obj:IsA("BodyVelocity") or obj:IsA("VectorForce") or obj:IsA("BodyForce") then
                        obj:Destroy()
                    end
                end
                
                local pos = hrp.Position
                hrp.CFrame = CFrame.new(pos.X, hrp.Position.Y, pos.Z)
            end)
        end)
        
        print("[ANTI-FLING] ✅ Proteção ativada!")
    end,
    
    DisableAntiFling = function(self)
        if not self.antiFlingEnabled then return end
        
        print("[ANTI-FLING] 🔄 Desativando proteção...")
        self.antiFlingEnabled = false
        
        for _, connection in pairs(self.connections) do
            if connection and connection.Connected then
                connection:Disconnect()
            end
        end
        self.connections = {}
        
        print("[ANTI-FLING] ✅ Proteção desativada!")
    end,
    
    Initialize = function(self)
        print("[ANTI-FLING] 🔄 Módulo carregado")
    end
}

AntiFlingModule:Initialize()
Scripts["Anti Fling"] = {
    On = function() AntiFlingModule:EnableAntiFling() end,
    Off = function() AntiFlingModule:DisableAntiFling() end
}

-- =============================================================
-- [ MÓDULO ÁUREA ESP - BRANCO COM BORDAS PRETAS ]
-- =============================================================
local AureaESP = {
    Enabled = false,
    ESPData = {},
    Connections = {},
    
    CreateAurea = function(self, player)
        if self.ESPData[player] then return end
        if player == LocalPlayer then return end
        local character = player.Character
        if not character then
            player.CharacterAdded:Wait()
            character = player.Character
        end
        local highlight = Instance.new("Highlight")
        highlight.Name = "AUREA_Highlight"
        highlight.FillColor = Color3.fromRGB(255, 255, 255)
        highlight.OutlineColor = Color3.fromRGB(0, 0, 0)
        highlight.FillTransparency = 0.2
        highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = character
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "AUREA_Name"
        billboard.Size = UDim2.new(0, 200, 0, 40)
        billboard.StudsOffset = Vector3.new(0, 3.5, 0)
        billboard.AlwaysOnTop = true
        billboard.Adornee = character:WaitForChild("Head", 5)
        billboard.Parent = CoreGui
        billboard.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        local nameLabel = Instance.new("TextLabel", billboard)
        nameLabel.Size = UDim2.new(1, 0, 1, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = player.Name
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.TextScaled = true
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 16
        nameLabel.TextStrokeTransparency = 0.3
        nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        nameLabel.TextXAlignment = Enum.TextXAlignment.Center
        self.ESPData[player] = {
            Highlight = highlight,
            Billboard = billboard,
            Character = character
        }
        player.CharacterAdded:Connect(function(newChar)
            if self.ESPData[player] then
                self:RemoveAurea(player)
            end
            task.wait(1)
            if self.Enabled then
                self:CreateAurea(player)
            end
        end)
        print("[Áurea] ✅ Criado para: " .. player.Name)
    end,
    
    RemoveAurea = function(self, player)
        if self.ESPData[player] then
            if self.ESPData[player].Highlight then
                self.ESPData[player].Highlight:Destroy()
            end
            if self.ESPData[player].Billboard then
                self.ESPData[player].Billboard:Destroy()
            end
            self.ESPData[player] = nil
        end
    end,
    
    EnableAurea = function(self)
        if self.Enabled then return end
        self.Enabled = true
        print("[Áurea] 🌟 ATIVANDO AURA BRANCA...")
        print("[Áurea] 👻 Todos os jogadores ficarão BRANCOS com bordas PRETAS!")
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                task.spawn(function()
                    self:CreateAurea(player)
                end)
            end
        end
        self.Connections.PlayerAdded = Players.PlayerAdded:Connect(function(player)
            task.wait(1)
            if self.Enabled and player ~= LocalPlayer then
                self:CreateAurea(player)
            end
        end)
        self.Connections.PlayerRemoving = Players.PlayerRemoving:Connect(function(player)
            self:RemoveAurea(player)
        end)
        print("[Áurea] ✅ ATIVADO!")
    end,
    
    DisableAurea = function(self)
        if not self.Enabled then return end
        self.Enabled = false
        for player, _ in pairs(self.ESPData) do
            self:RemoveAurea(player)
        end
        for name, connection in pairs(self.Connections) do
            if connection then connection:Disconnect() end
        end
        self.ESPData = {}
        self.Connections = {}
        print("[Áurea] ❌ DESATIVADO!")
    end
}

Scripts["Áurea"] = {
    On = function() AureaESP:EnableAurea() end,
    Off = function() AureaESP:DisableAurea() end
}

-- =============================================================
-- [ FUNÇÃO INVISIBILIDADE ]
-- =============================================================
local InvisibilityModule = {
    invisOn = false,
    charAddedConnection = nil,
    currentSeat = nil,
    invis_transparency = 0.75,
    voidLevelYThreshold = -50,
    
    setCharacterTransparency = function(self, transparency)
        pcall(function()
            local character = LocalPlayer.Character
            if character then
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                        part.Transparency = transparency
                    end
                end
            end
        end)
    end,
    
    ForceCleanup = function(self)
        pcall(function()
            if self.currentSeat and self.currentSeat.Parent then
                self.currentSeat:Destroy()
            end
            self.currentSeat = nil
            for _, obj in pairs(Workspace:GetChildren()) do
                if obj.Name == "CAI_InvisChair" then
                    obj:Destroy()
                end
            end
            self:setCharacterTransparency(0)
            local character = LocalPlayer.Character
            if character then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    humanoid.Sit = false
                    humanoid:ChangeState(Enum.HumanoidStateType.Running)
                end
            end
        end)
    end,
    
    EnableInvis = function(self)
        if self.invisOn then return end
        self.invisOn = true
        self:ForceCleanup()
        local character = LocalPlayer.Character
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not hrp or not humanoid then return end
        local savedPos = hrp.CFrame
        self:setCharacterTransparency(self.invis_transparency)
        task.wait(0.05)
        local camera = Workspace.CurrentCamera
        local oldCameraType = camera.CameraType
        local oldCameraCFrame = camera.CFrame
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = oldCameraCFrame
        local underMapPos = Vector3.new(hrp.Position.X, -30, hrp.Position.Z)
        character:MoveTo(underMapPos)
        task.wait(0.12)
        if hrp.Position.Y < self.voidLevelYThreshold then
            hrp.CFrame = savedPos
            self.invisOn = false
            self:setCharacterTransparency(0)
            camera.CameraType = oldCameraType
            return
        end
        local Seat = Instance.new("Seat")
        Seat.Name = "CAI_InvisChair"
        Seat.Size = Vector3.new(2, 0.2, 2)
        Seat.Transparency = 1
        Seat.CanCollide = false
        Seat.Anchored = false
        Seat.Parent = Workspace
        Seat.CFrame = hrp.CFrame
        self.currentSeat = Seat
        local torso = character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
        if not torso then
            self:ForceCleanup()
            self.invisOn = false
            camera.CameraType = oldCameraType
            return
        end
        local Weld = Instance.new("Weld")
        Weld.Part0 = Seat
        Weld.Part1 = torso
        Weld.Parent = Seat
        task.wait(0.05)
        Seat.CFrame = savedPos
        task.wait(0.03)
        humanoid:ChangeState(Enum.HumanoidStateType.Seated)
        camera.CameraType = oldCameraType
        print("[Invisível] ✅ Ativado - Você está invisível!")
    end,
    
    DisableInvis = function(self)
        if not self.invisOn then return end
        self.invisOn = false
        self:ForceCleanup()
        print("[Invisível] ❌ Desativado - Você está visível novamente!")
    end,
    
    Initialize = function(self)
        print("[Invisível] 🔄 Script carregado")
        self.charAddedConnection = LocalPlayer.CharacterAdded:Connect(function(newChar)
            self.invisOn = false
            self:ForceCleanup()
        end)
    end
}

InvisibilityModule:Initialize()
Scripts["Invisível"] = {
    On = function() InvisibilityModule:EnableInvis() end,
    Off = function() InvisibilityModule:DisableInvis() end
}

-- =============================================================
-- [ FUNÇÃO RAIOS-X ]
-- =============================================================
local XrayModule = {
    xrayEnabled = false,
    originalTransparencies = {},
    connections = {},
    excludedParts = {}
}

local function shouldExclude(part)
    if part:IsA("Terrain") then return true end
    if part.Name == "Baseplate" then return true end
    if part.Name == "Base" then return true end
    if part.Parent and part.Parent.Name == "Camera" then return true end
    for _, player in pairs(Players:GetPlayers()) do
        if player.Character and part:IsDescendantOf(player.Character) then
            return true
        end
    end
    return false
end

local function applyXRay(part)
    if not part:IsA("BasePart") then return end
    if shouldExclude(part) then return end
    if not XrayModule.originalTransparencies[part] then
        XrayModule.originalTransparencies[part] = part.Transparency
    end
    part.Transparency = 0.7
    for _, child in pairs(part:GetChildren()) do
        if child:IsA("Decal") or child:IsA("Texture") then
            if not XrayModule.originalTransparencies[child] then
                XrayModule.originalTransparencies[child] = child.Transparency
            end
            child.Transparency = 0.7
        end
    end
end

local function removeXRay(part)
    if not part:IsA("BasePart") then return end
    if XrayModule.originalTransparencies[part] then
        part.Transparency = XrayModule.originalTransparencies[part]
        XrayModule.originalTransparencies[part] = nil
    end
    for _, child in pairs(part:GetChildren()) do
        if child:IsA("Decal") or child:IsA("Texture") then
            if XrayModule.originalTransparencies[child] then
                child.Transparency = XrayModule.originalTransparencies[child]
                XrayModule.originalTransparencies[child] = nil
            end
        end
    end
end

local function applyXRayToAll()
    for _, obj in pairs(Workspace:GetDescendants()) do
        if XrayModule.xrayEnabled and obj:IsA("BasePart") then
            applyXRay(obj)
        end
    end
end

Scripts["Raio-X"] = {
    On = function()
        XrayModule.xrayEnabled = true
        print("[Raio-X] 🔍 Iniciando X-Ray...")
        applyXRayToAll()
        XrayModule.connections.descendantAdded = Workspace.DescendantAdded:Connect(function(descendant)
            if not XrayModule.xrayEnabled then return end
            task.wait(0.1)
            if descendant:IsA("BasePart") then
                applyXRay(descendant)
            end
        end)
        XrayModule.connections.playerAdded = Players.PlayerAdded:Connect(function(player)
            player.CharacterAdded:Connect(function(character)
                task.wait(0.5)
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        removeXRay(part)
                    end
                end
            end)
        end)
        XrayModule.connections.characterAdded = LocalPlayer.CharacterAdded:Connect(function(character)
            task.wait(0.5)
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    removeXRay(part)
                end
            end
        end)
        print("[Raio-X] ✅ X-Ray ativado!")
    end,
    
    Off = function()
        print("[Raio-X] 🔄 Desativando X-Ray...")
        XrayModule.xrayEnabled = false
        for _, connection in pairs(XrayModule.connections) do
            if connection and connection.Connected then
                connection:Disconnect()
            end
        end
        for obj, originalTransparency in pairs(XrayModule.originalTransparencies) do
            pcall(function()
                if obj and obj.Parent then
                    obj.Transparency = originalTransparency
                end
            end)
        end
        XrayModule.originalTransparencies = {}
        XrayModule.connections = {}
        print("[Raio-X] ✅ X-Ray desativado e paredes restauradas!")
    end
}

-- =============================================================
-- [ FUNÇÃO GOD MODE ]
-- =============================================================
local GodModeModule = {
    enabled = false,
    connections = {},
    savedStats = { saved = false },
    config = {
        MaxHealth = 100,
        RegenSpeed = 1,
        AntiKnockback = true
    },
    
    SaveOriginalStats = function(self, character)
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid and not self.savedStats.saved then
            self.savedStats.MaxHealth = humanoid.MaxHealth
            self.savedStats.Health = humanoid.Health
            self.savedStats.saved = true
            print("[GOOD Mod] 💾 Valores salvos")
        end
    end,
    
    RestoreOriginalStats = function(self, character)
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid and self.savedStats.saved then
            humanoid.MaxHealth = self.savedStats.MaxHealth
            humanoid.Health = self.savedStats.Health
            self.savedStats.saved = false
            print("[GOOD Mod] 🔄 Valores restaurados")
        end
    end,
    
    KeepMaxHealth = function(self, character)
        if not self.enabled then return end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        if humanoid.Health < humanoid.MaxHealth then
            humanoid.Health = humanoid.MaxHealth
        end
    end,
    
    AntiKnockback = function(self, character)
        if not self.enabled then return end
        if not self.config.AntiKnockback then return end
        
        local hrp = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not hrp or not humanoid then return end
        
        local isJumping = humanoid:GetState() == Enum.HumanoidStateType.Jumping or 
                         humanoid:GetState() == Enum.HumanoidStateType.Freefall
        if not isJumping then
            local velocity = hrp.AssemblyLinearVelocity
            if velocity.Magnitude > 60 then
                hrp.AssemblyLinearVelocity = Vector3.new(
                    math.clamp(velocity.X, -30, 30),
                    velocity.Y,
                    math.clamp(velocity.Z, -30, 30)
                )
            end
        end
    end,
    
    RemoveFireSmoke = function(self, character)
        if not self.enabled then return end
        for _, obj in ipairs(character:GetDescendants()) do
            if obj:IsA("Fire") or obj:IsA("Smoke") then
                obj:Destroy()
            end
        end
    end,
    
    AntiVoid = function(self, character)
        if not self.enabled then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        if hrp.Position.Y < -100 then
            hrp.CFrame = CFrame.new(0, 50, 0)
            print("[GOOD Mod] 🚁 Salvo do void!")
        end
    end,
    
    SetupDeathProtection = function(self, character)
        if not self.enabled then return end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        
        self.connections.HealthChanged = humanoid.HealthChanged:Connect(function(health)
            if not self.enabled then
                if self.connections.HealthChanged then
                    self.connections.HealthChanged:Disconnect()
                end
                return
            end
            
            if health <= 0 then
                humanoid.Health = humanoid.MaxHealth
                print("[GOOD Mod] 🛡️ Bloqueou morte!")
            end
            
            if health < humanoid.MaxHealth * 0.3 then
                humanoid.Health = humanoid.MaxHealth
            end
        end)
        
        self.connections.Died = humanoid.Died:Connect(function()
            if not self.enabled then
                if self.connections.Died then
                    self.connections.Died:Disconnect()
                end
                return
            end
            
            task.wait(0.1)
            if humanoid.Health <= 0 then
                humanoid.Health = humanoid.MaxHealth
                print("[GOOD Mod] 💚 Revivido!")
            end
        end)
    end,
    
    SetupRegeneration = function(self, character)
        if not self.enabled then return end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        
        self.connections.RegenLoop = RunService.Heartbeat:Connect(function(dt)
            if not self.enabled then
                if self.connections.RegenLoop then
                    self.connections.RegenLoop:Disconnect()
                end
                return
            end
            
            if humanoid.Health < humanoid.MaxHealth then
                local regenAmount = self.config.RegenSpeed * dt
                humanoid.Health = math.min(humanoid.Health + regenAmount, humanoid.MaxHealth)
            end
        end)
    end,
    
    SetupCharacterProtections = function(self, character)
        if not character then return end
        if not self.enabled then return end
        
        if not character:FindFirstChildOfClass("Humanoid") then
            character:WaitForChild("Humanoid", 5)
        end
        
        if not character:FindFirstChild("HumanoidRootPart") then
            character:WaitForChild("HumanoidRootPart", 5)
        end
        
        self:SaveOriginalStats(character)
        self:SetupDeathProtection(character)
        self:SetupRegeneration(character)
        
        print("[GOOD Mod] 🛡️ Proteções ativadas!")
    end,
    
    StartMainLoop = function(self)
        self.connections.MainLoop = RunService.Heartbeat:Connect(function()
            if not self.enabled then
                if self.connections.MainLoop then
                    self.connections.MainLoop:Disconnect()
                end
                return
            end
            
            if not LocalPlayer.Character then return end
            local character = LocalPlayer.Character
            
            self:KeepMaxHealth(character)
            self:AntiKnockback(character)
            self:RemoveFireSmoke(character)
            self:AntiVoid(character)
        end)
    end,
    
    CleanupConnections = function(self)
        for name, connection in pairs(self.connections) do
            if connection and connection.Connected then
                connection:Disconnect()
            end
        end
        self.connections = {}
    end,
    
    EnableGodMode = function(self)
        if self.enabled then return end
        
        self.enabled = true
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        print("[GOOD Mod] ✅ GOD MODE ATIVADO!")
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        print("[GOOD Mod] 🛡️ Proteções:")
        print("  ✅ HP sempre máximo")
        print("  ✅ Anti Knockback")
        print("  ✅ Anti Morte")
        print("  ✅ Regeneração Auto")
        print("  ✅ Anti Void")
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        
        if LocalPlayer.Character then
            self:SetupCharacterProtections(LocalPlayer.Character)
        end
        
        self.connections.CharacterAdded = LocalPlayer.CharacterAdded:Connect(function(character)
            if not self.enabled then
                if self.connections.CharacterAdded then
                    self.connections.CharacterAdded:Disconnect()
                end
                return
            end
            
            task.wait(0.5)
            self:SetupCharacterProtections(character)
        end)
        
        self:StartMainLoop()
        print("[GOOD Mod] 💚 Você é IMORTAL!")
    end,
    
    DisableGodMode = function(self)
        if not self.enabled then return end
        
        self.enabled = false
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        print("[GOOD Mod] ❌ GOD MODE DESATIVADO!")
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        
        self:CleanupConnections()
        
        if LocalPlayer.Character then
            self:RestoreOriginalStats(LocalPlayer.Character)
        end
        
        print("[GOOD Mod] ⚠️ Valores restaurados")
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    end,
    
    Initialize = function(self)
        print("[GOOD Mod] 🔄 Módulo carregado (sem auto-ativação)")
    end
}

GodModeModule:Initialize()
Scripts["God Mode"] = {
    On = function() GodModeModule:EnableGodMode() end,
    Off = function() GodModeModule:DisableGodMode() end
}

-- =============================================================
-- [ AUTO INTERACT ADICIONADO ]
-- =============================================================
Scripts["Auto Interact"] = {
    On = function() AutoInteractModule:EnableAutoInteract() end,
    Off = function() AutoInteractModule:DisableAutoInteract() end
}

-- =============================================================
-- [ FUNÇÕES ADICIONAIS (No Clip, Full Bright) ]
-- =============================================================
local NoClipModule = {
    Enabled = false,
    Connection = nil,
    OriginalCollisions = {},
    
    EnableNoClip = function(self)
        if self.Enabled then return end
        self.Enabled = true
        print("[No Clip] 👻 Ativando...")
        self.Connection = RunService.Heartbeat:Connect(function()
            if not self.Enabled then
                self.Connection:Disconnect()
                return
            end
            local character = LocalPlayer.Character
            if not character then return end
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    if not self.OriginalCollisions[part] then
                        self.OriginalCollisions[part] = {
                            CanCollide = part.CanCollide,
                            CanQuery = part.CanQuery
                        }
                    end
                    part.CanCollide = false
                    part.CanQuery = false
                end
            end
        end)
        print("[No Clip] ✅ Ativado - Atravesse paredes!")
    end,
    
    DisableNoClip = function(self)
        if not self.Enabled then return end
        self.Enabled = false
        if self.Connection then
            self.Connection:Disconnect()
        end
        for part, originalProps in pairs(self.OriginalCollisions) do
            if part.Parent then
                part.CanCollide = originalProps.CanCollide
                part.CanQuery = originalProps.CanQuery
            end
        end
        self.OriginalCollisions = {}
        print("[No Clip] ❌ Desativado")
    end
}

local FullBrightModule = {
    Enabled = false,
    
    On = function()
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        print("[Full Bright] ✅ Ativado")
    end,
    
    Off = function()
        Lighting.Brightness = 1
        Lighting.ClockTime = 14
        Lighting.FogEnd = 10000
        print("[Full Bright] ❌ Desativado")
    end
}

-- Adicionando ao Scripts
Scripts["No Clip"] = {
    On = function() NoClipModule:EnableNoClip() end,
    Off = function() NoClipModule:DisableNoClip() end
}

Scripts["Full Bright"] = {
    On = FullBrightModule.On,
    Off = FullBrightModule.Off
}

-- =============================================================
-- [ CONFIGURAÇÕES DE TEMA ]
-- =============================================================
local ThemeColor = Color3.fromRGB(255, 140, 0)
local DarkOrange = Color3.fromRGB(130, 60, 0)

-- ================= GUI BASE =================
local gui = Instance.new("ScreenGui", CoreGui)
gui.Name = "CAI_HUB"
gui.ResetOnSpawn = false

-- ================= JANELA PRINCIPAL =================
local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 240, 0, 400)  -- Aumentado para caber mais botões
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
main.BorderSizePixel = 0
main.Visible = false
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local border = Instance.new("UIStroke", main)
border.Thickness = 2.5
border.Color = ThemeColor
local borderGradient = Instance.new("UIGradient", border)
borderGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, DarkOrange),
    ColorSequenceKeypoint.new(0.5, ThemeColor),
    ColorSequenceKeypoint.new(1, DarkOrange)
}

local header = Instance.new("Frame", main)
header.Size = UDim2.new(1, 0, 0, 40)
header.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel", header)
title.Size = UDim2.new(1, 0, 1, 0)
title.BackgroundTransparency = 1
title.Text = "CAI HUB v2.0"
title.Font = Enum.Font.GothamBlack
title.TextSize = 16
title.TextColor3 = ThemeColor

-- Lógica de Arrastar
local dragging, dragStart, startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function() dragging = false end)

-- ================= CONTEÚDO =================
local content = Instance.new("ScrollingFrame", main)
content.Position = UDim2.new(0, 10, 0, 50)
content.Size = UDim2.new(1, -20, 1, -60)
content.CanvasSize = UDim2.new(0, 0, 0, 0)
content.ScrollBarThickness = 2
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarImageColor3 = ThemeColor

local contentLayout = Instance.new("UIListLayout", content)
contentLayout.Padding = UDim.new(0, 6)
contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    content.CanvasSize = UDim2.new(0, 0, 0, contentLayout.AbsoluteContentSize.Y + 10)
end)

-- ================= BOTÃO FLUTUANTE =================
local floatButton = Instance.new("TextButton", gui)
floatButton.Size = UDim2.new(0, 60, 0, 60)
floatButton.Position = UDim2.new(0, 20, 0.5, -30)
floatButton.BackgroundTransparency = 1
floatButton.Text = "⚒️"
floatButton.Font = Enum.Font.GothamBlack
floatButton.TextSize = 40
floatButton.TextColor3 = Color3.fromRGB(255, 255, 255)
floatButton.ZIndex = 1000

local f_dragging, f_dragStart, f_startPos, movedFloat = false, nil, nil, false
floatButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        f_dragging = true
        f_dragStart = input.Position
        f_startPos = floatButton.Position
        movedFloat = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if f_dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - f_dragStart
        if delta.Magnitude > 5 then movedFloat = true end
        floatButton.Position = UDim2.new(f_startPos.X.Scale, f_startPos.X.Offset + delta.X, f_startPos.Y.Scale, f_startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function() f_dragging = false end)

-- ================= WIDGETS =================
local function CreateSlider(parent, placeholder)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1, 0, 0, 36)
    card.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    local sStroke = Instance.new("UIStroke", card)
    sStroke.Color = DarkOrange
    sStroke.Thickness = 1.5

    local box = Instance.new("TextBox", card)
    box.Size = UDim2.new(1, -20, 1, 0)
    box.Position = UDim2.new(0, 10, 0, 0)
    box.BackgroundTransparency = 1
    box.PlaceholderText = placeholder
    box.Text = tostring(getgenv().CAI_VALUE or 50)
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.Font = Enum.Font.GothamBold
    box.TextSize = 12
    box.ClearTextOnFocus = false
    box.FocusLost:Connect(function()
        local num = tonumber(box.Text)
        if num then
            num = math.clamp(num, 16, 2000)
            getgenv().CAI_VALUE = num
            box.Text = tostring(num)
            print("[Slider] Valor ajustado para: " .. num)
        else
            box.Text = tostring(getgenv().CAI_VALUE or 50)
        end
    end)
end

local function CreateToggle(parent, text)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1, 0, 0, 34)
    card.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    local tStroke = Instance.new("UIStroke", card)
    tStroke.Color = Color3.fromRGB(40, 40, 40)
    
    local label = Instance.new("TextLabel", card)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.Size = UDim2.new(1, -60, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.Font = Enum.Font.GothamBold
    label.TextSize = 11
    label.TextColor3 = Color3.fromRGB(200, 200, 200)
    label.TextXAlignment = Enum.TextXAlignment.Left

    local switch = Instance.new("Frame", card)
    switch.Size = UDim2.new(0, 30, 0, 14)
    switch.Position = UDim2.new(1, -40, 0.5, 0)
    switch.AnchorPoint = Vector2.new(0, 0.5)
    switch.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Instance.new("UICorner", switch).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame", switch)
    knob.Size = UDim2.new(0, 10, 0, 10)
    knob.Position = UDim2.new(0, 2, 0.5, 0)
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local state = false
    local sP, sT
    card.InputBegan:Connect(function(i) 
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then 
            sP, sT = i.Position, tick() 
        end 
    end)
    
    card.InputEnded:Connect(function(i)
        if sP and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
            if (i.Position - sP).Magnitude < 10 and (tick() - sT) < 0.3 then
                state = not state
                TweenService:Create(switch, TweenInfo.new(0.2), {BackgroundColor3 = state and ThemeColor or Color3.fromRGB(35, 35, 35)}):Play()
                TweenService:Create(tStroke, TweenInfo.new(0.2), {Color = state and ThemeColor or Color3.fromRGB(40, 40, 40)}):Play()
                knob:TweenPosition(state and UDim2.new(1, -12, 0.5, 0) or UDim2.new(0, 2, 0.5, 0), "Out", "Quad", 0.15, true)
                if Scripts[text] then 
                    if state then 
                        Scripts[text].On() 
                    else 
                        Scripts[text].Off() 
                    end 
                end
            end
            sP = nil
        end
    end)
end

-- ================= MONTAGEM NA ORDEM SOLICITADA =================
CreateSlider(content, "Valor Speed/Jump (16-2000)")

-- Lista ordenada dos toggles na sequência solicitada
local toggleOrder = {
    "Speed Boost",
    "Infinite Jump", 
    "Fly",
    "Fly Car",
    "Touch Fling",
    "Anti Fling",
    "Áurea",
    "Invisível",
    "Raio-X",
    "God Mode",
    "Auto Interact"
}

for _, toggleName in ipairs(toggleOrder) do
    if Scripts[toggleName] then
        CreateToggle(content, toggleName)
    end
end

-- ================= ABRIR/FECHAR =================
local isOpen = false
local originalSize = main.Size

floatButton.MouseButton1Click:Connect(function()
    if movedFloat then return end
    
    isOpen = not isOpen
    if isOpen then
        main.Visible = true
        main.Size = UDim2.new(0, 0, 0, 0)
        TweenService:Create(main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = originalSize}):Play()
    else
        local tw = TweenService:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0)})
        tw:Play()
        tw.Completed:Connect(function() if not isOpen then main.Visible = false end end)
    end
end)

-- ================= ANIMAÇÃO DO GRADIENTE =================
task.spawn(function()
    local r = 0
    while task.wait(0.04) do
        r = (r + 1) % 360
        borderGradient.Rotation = r
    end
end)

-- ================= LIMPEZA AUTOMÁTICA =================
Players.LocalPlayer.CharacterAdded:Connect(function()
    if AureaESP.Enabled then
        task.wait(2)
        AureaESP:DisableAurea()
        task.wait(0.5)
        AureaESP:EnableAurea()
    end
end)

print("=========================================")
print("[CAI HUB v2.0] ✅ Script carregado!")
print("[📊 ORGANIZAÇÃO]")
print("  1. Speed Boost (Avançado)")
print("  2. Infinite Jump")
print("  3. Fly")
print("  4. Fly Car")
print("  5. Touch Fling")
print("  6. Anti Fling")
print("  7. Áurea")
print("  8. Invisível")
print("  9. Raio-X")
print(" 10. God Mode")
print(" 11. Auto Interact")
print("[✨ FUNCIONALIDADES]")
print("  🚀 Speed Boost avançado (funciona na maioria dos jogos)")
print("  🤖 Auto Interact: Interage automaticamente com objetos")
print("  📈 Limite: 16-2000 de velocidade/pulo")
print("[⚡ PERFORMANCE]")
print("  🔄 Sistema otimizado")
print("  🛡️ Proteções aprimoradas")
print("=========================================")