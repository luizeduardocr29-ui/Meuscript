-- Script para Delta Executor - Tela Preta Bloqueante
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

-- Função para criar a tela preta bloqueante
local function createBlackScreen()
    -- Criar ScreenGui principal
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "BlackScreenGui"
    screenGui.DisplayOrder = 999999 -- Ordem máxima
    screenGui.IgnoreGuiInset = true
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    
    -- Frame preto principal
    local blackFrame = Instance.new("Frame")
    blackFrame.Name = "BlackFrame"
    blackFrame.Size = UDim2.new(1, 0, 1, 0)
    blackFrame.Position = UDim2.new(0, 0, 0, 0)
    blackFrame.BackgroundColor3 = Color3.new(0, 0, 0)
    blackFrame.BorderSizePixel = 0
    blackFrame.ZIndex = 999999
    
    -- Mensagem de aviso
    local warningLabel = Instance.new("TextLabel")
    warningLabel.Name = "WarningLabel"
    warningLabel.Size = UDim2.new(0.8, 0, 0.2, 0)
    warningLabel.Position = UDim2.new(0.1, 0, 0.4, 0)
    warningLabel.BackgroundTransparency = 1
    warningLabel.Text = "TELA BLOQUEADA\n\nScript executado com sucesso!\n\nPara remover: Execute no executor:\ngetgenv().unlockScreen = true"
    warningLabel.TextColor3 = Color3.new(1, 1, 1)
    warningLabel.TextScaled = true
    warningLabel.Font = Enum.Font.SourceSansBold
    warningLabel.ZIndex = 1000000
    warningLabel.TextStrokeTransparency = 0
    warningLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
    
    -- Botão de emergência (pode não funcionar dependendo do bloqueio)
    local emergencyButton = Instance.new("TextButton")
    emergencyButton.Name = "EmergencyButton"
    emergencyButton.Size = UDim2.new(0.3, 0, 0.1, 0)
    emergencyButton.Position = UDim2.new(0.35, 0, 0.7, 0)
    emergencyButton.BackgroundColor3 = Color3.new(0.8, 0.1, 0.1)
    emergencyButton.TextColor3 = Color3.new(1, 1, 1)
    emergencyButton.Text = "TENTAR DESBLOQUEAR"
    emergencyButton.TextScaled = true
    emergencyButton.ZIndex = 1000000
    emergencyButton.Visible = false -- Oculto por padrão
    
    -- Conectar elementos
    blackFrame.Parent = screenGui
    warningLabel.Parent = blackFrame
    emergencyButton.Parent = blackFrame
    
    -- Parenteamento em múltiplos lugares para maior eficácia
    local success, result = pcall(function()
        screenGui.Parent = player:WaitForChild("PlayerGui")
    end)
    
    if not success then
        screenGui.Parent = CoreGui
    end
    
    -- Tentar parentear em outro lugar também
    task.wait(0.1)
    local cloneGui = screenGui:Clone()
    pcall(function()
        cloneGui.Parent = CoreGui
    end)
    
    -- Bloquear entrada do usuário
    local function blockInput(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or
           input.UserInputType == Enum.UserInputType.MouseButton2 or
           input.UserInputType == Enum.UserInputType.Keyboard then
            return Enum.ContextActionResult.Sink
        end
    end
    
    -- Conectar bloqueio de input
    UserInputService.InputBegan:Connect(blockInput)
    UserInputService.InputChanged:Connect(blockInput)
    
    -- Bloquear interface do Roblox
    local function disableCoreGui()
        for _, coreGui in pairs(Enum.CoreGuiType:GetEnumItems()) do
            pcall(function()
                StarterGui:SetCoreGuiEnabled(coreGui, false)
            end)
        end
    end
    
    pcall(disableCoreGui)
    
    -- Prevenir fechamento
    local camera = workspace.CurrentCamera
    local originalCameraType = camera.CameraType
    
    pcall(function()
        camera.CameraType = Enum.CameraType.Scriptable
    end)
    
    -- Loop de proteção
    local protectionLoop
    protectionLoop = RunService.Heartbeat:Connect(function()
        -- Manter a tela preta sempre visível
        if not screenGui.Parent then
            screenGui.Parent = CoreGui
        end
        
        -- Manter camera bloqueada
        pcall(function()
            if camera.CameraType ~= Enum.CameraType.Scriptable then
                camera.CameraType = Enum.CameraType.Scriptable
            end
        end)
        
        -- Verificar comando de desbloqueio
        if getgenv().unlockScreen then
            protectionLoop:Disconnect()
            screenGui:Destroy()
            if cloneGui then
                cloneGui:Destroy()
            end
            pcall(function()
                camera.CameraType = originalCameraType
            end)
            getgenv().unlockScreen = nil
        end
    end)
    
    -- Tentativa de bloquear mais elementos
    task.spawn(function()
        while true do
            if getgenv().unlockScreen then break end
            
            -- Bloquear outros GUIs que possam aparecer
            pcall(function()
                for _, gui in pairs(player.PlayerGui:GetChildren()) do
                    if gui:IsA("ScreenGui") and gui.Name ~= "BlackScreenGui" then
                        gui.Enabled = false
                    end
                end
            end)
            
            task.wait(1)
        end
    end)
    
    return screenGui, protectionLoop
end

-- Função para mostrar contagem regressiva
local function showCountdown()
    local countdownGui = Instance.new("ScreenGui")
    local countdownLabel = Instance.new("TextLabel")
    
    countdownGui.Parent = player.PlayerGui
    countdownGui.DisplayOrder = 999998
    
    countdownLabel.Parent = countdownGui
    countdownLabel.Size = UDim2.new(1, 0, 1, 0)
    countdownLabel.BackgroundColor3 = Color3.new(0.2, 0, 0)
    countdownLabel.TextColor3 = Color3.new(1, 1, 1)
    countdownLabel.TextScaled = true
    countdownLabel.Font = Enum.Font.SourceSansBold
    countdownLabel.Text = "EXECUTANDO SCRIPT EM..."
    
    for i = 3, 1, -1 do
        countdownLabel.Text = "EXECUTANDO SCRIPT EM " .. i
        task.wait(1)
    end
    
    countdownGui:Destroy()
end

-- Execução principal
showCountdown()
createBlackScreen()

-- Mensagem no output
print("==========================================")
print("TELA BLOQUEADA POR SCRIPT")
print("Para desbloquear, execute no executor:")
print("getgenv().unlockScreen = true")
print("==========================================")

-- Backup: Também criar uma maneira alternativa de desbloquear
getgenv().unlockScreenFunction = function()
    getgenv().unlockScreen = true
    print("Tela desbloqueada!")
end
