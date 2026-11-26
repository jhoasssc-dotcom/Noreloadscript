local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

-- CONFIGURATION
local SOUND_ID = "rbxassetid://6968135315"
local TARGET_TOOL_NAME = "Gun"
local COOLDOWN_DURATION = 2 -- Segundos para continuar bloqueando apos desequipar

-- ÍCONE DA BOLINHA (troque pelo ID de imagem da arma que preferir; se falhar, mostra "MM2")
local GUN_ICON_ID = "rbxassetid://12447205344"

-- POSIÇÃO FIXA DA BOLINHA (barra superior, perto do ícone de som)
-- Ajusta X e Y em pixels se quiseres afinar ligeiramente para a esquerda/direita/cima/baixo
local FIXED_REOPEN_POS = UDim2.new(0, 363, 0, 14)

-- ESTADO DO SCRIPT
local isEnabled = true
local showCoords = false

-- SETUP SOUND
local actionSound = Instance.new("Sound")
actionSound.SoundId = SOUND_ID
actionSound.Volume = 1
actionSound.Parent = SoundService

--------------------------------------------------
-- UI MÓVEL (ARRASTÁVEL)
--------------------------------------------------

local guiParent = (gethui and gethui()) or CoreGui or player:WaitForChild("PlayerGui")

-- Remove versão anterior se reexecutar
local oldGui = guiParent:FindFirstChild("MM2NoReloadUI")
if oldGui then
	oldGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MM2NoReloadUI"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = guiParent

-- Painel Principal
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 200, 0, 128)
mainFrame.Position = UDim2.new(0.5, -100, 0.25, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 32)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = mainFrame

-- Barra Superior (Arrastável)
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 30)
topBar.BackgroundColor3 = Color3.fromRGB(38, 38, 44)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 10)
topCorner.Parent = topBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -35, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Sem Reload (MM2)"
titleLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
titleLabel.TextSize = 13
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

-- Botão Fechar Painel (X) - fecha só a janela, mantém o script ativo
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseButton"
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -27, 0, 3)
closeBtn.BackgroundColor3 = Color3.fromRGB(190, 55, 55)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 13
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = topBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closeBtn

-- Botão Liga / Desliga
local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "ToggleButton"
toggleBtn.Size = UDim2.new(1, -20, 0, 38)
toggleBtn.Position = UDim2.new(0, 10, 0, 38)
toggleBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 67)
toggleBtn.Text = "LIGADO"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 14
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Parent = mainFrame

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 8)
toggleCorner.Parent = toggleBtn

-- Botão Ativar / Desativar Coordenadas
local coordsToggleBtn = Instance.new("TextButton")
coordsToggleBtn.Name = "CoordsToggleButton"
coordsToggleBtn.Size = UDim2.new(1, -20, 0, 32)
coordsToggleBtn.Position = UDim2.new(0, 10, 0, 84)
coordsToggleBtn.BackgroundColor3 = Color3.fromRGB(52, 58, 70)
coordsToggleBtn.Text = "COORDS: OFF"
coordsToggleBtn.TextColor3 = Color3.fromRGB(235, 240, 245)
coordsToggleBtn.TextSize = 12
coordsToggleBtn.Font = Enum.Font.GothamBold
coordsToggleBtn.Parent = mainFrame

local coordsBtnCorner = Instance.new("UICorner")
coordsBtnCorner.CornerRadius = UDim.new(0, 8)
coordsBtnCorner.Parent = coordsToggleBtn

-- Bolinha fixa para reabrir o painel (não arrastável)
local reopenBtn = Instance.new("TextButton")
reopenBtn.Name = "ReopenButton"
reopenBtn.Size = UDim2.new(0, 36, 0, 36)
reopenBtn.Position = FIXED_REOPEN_POS
reopenBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 44)
reopenBtn.Text = "MM2"
reopenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
reopenBtn.TextSize = 10
reopenBtn.Font = Enum.Font.GothamBold
reopenBtn.AutoButtonColor = true
reopenBtn.Visible = false
reopenBtn.Parent = screenGui

local reopenCorner = Instance.new("UICorner")
reopenCorner.CornerRadius = UDim.new(1, 0)
reopenCorner.Parent = reopenBtn

local gunIcon = Instance.new("ImageLabel")
gunIcon.Name = "GunIcon"
gunIcon.AnchorPoint = Vector2.new(0.5, 0.5)
gunIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
gunIcon.Size = UDim2.new(0.68, 0, 0.68, 0)
gunIcon.BackgroundTransparency = 1
gunIcon.Image = GUN_ICON_ID
gunIcon.ScaleType = Enum.ScaleType.Fit
gunIcon.Parent = reopenBtn

gunIcon:GetPropertyChangedSignal("IsLoaded"):Connect(function()
	if gunIcon.IsLoaded then
		reopenBtn.Text = ""
	end
end)

if gunIcon.IsLoaded then
	reopenBtn.Text = ""
end

-- Coordenadas opcionais (controladas pelo botão COORDS: ON/OFF no painel)
local coordLabel = Instance.new("TextLabel")
coordLabel.Name = "CoordLabel"
coordLabel.AnchorPoint = Vector2.new(0.5, 0)
coordLabel.Size = UDim2.new(0, 120, 0, 18)
coordLabel.Position = UDim2.new(0.5, 0, 1, 4)
coordLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
coordLabel.BackgroundTransparency = 0.25
coordLabel.Text = "X: 363 | Y: 14"
coordLabel.TextColor3 = Color3.fromRGB(210, 220, 230)
coordLabel.TextSize = 10
coordLabel.Font = Enum.Font.GothamMedium
coordLabel.Visible = false
coordLabel.Parent = reopenBtn

local coordCorner = Instance.new("UICorner")
coordCorner.CornerRadius = UDim.new(0, 5)
coordCorner.Parent = coordLabel

local function refreshCoordsDisplay()
	coordLabel.Visible = showCoords and reopenBtn.Visible
	if coordLabel.Visible then
		local absPos = reopenBtn.AbsolutePosition
		coordLabel.Text = string.format("X: %d | Y: %d", math.round(absPos.X), math.round(absPos.Y))
	end
end

-- Função para tornar o painel principal arrastável no Mobile e PC
local function makeDraggable(dragHandle, targetObject)
	local dragging = false
	local dragInput, dragStart, startPos

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = targetObject.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			targetObject.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

makeDraggable(topBar, mainFrame)

-- Eventos dos botões
toggleBtn.MouseButton1Click:Connect(function()
	isEnabled = not isEnabled
	if isEnabled then
		toggleBtn.Text = "LIGADO"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 67)
	else
		toggleBtn.Text = "DESLIGADO"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(165, 55, 55)
	end
end)

coordsToggleBtn.MouseButton1Click:Connect(function()
	showCoords = not showCoords
	if showCoords then
		coordsToggleBtn.Text = "COORDS: ON"
		coordsToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 115, 185)
	else
		coordsToggleBtn.Text = "COORDS: OFF"
		coordsToggleBtn.BackgroundColor3 = Color3.fromRGB(52, 58, 70)
	end
	refreshCoordsDisplay()
end)

closeBtn.MouseButton1Click:Connect(function()
	-- Fecha apenas o painel visual; isEnabled continua intacto rodando
	mainFrame.Visible = false
	reopenBtn.Position = FIXED_REOPEN_POS
	reopenBtn.Visible = true
	task.defer(refreshCoordsDisplay)
end)

reopenBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = true
	reopenBtn.Visible = false
	refreshCoordsDisplay()
end)

--------------------------------------------------
-- CORE LOGIC (SEU SCRIPT BASE)
--------------------------------------------------

local function setupGunSystem(character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	local animator = humanoid and humanoid:WaitForChild("Animator", 10)

	local lastUnequippedTime = -math.huge

	-- 1. ANIMATION STOPPER LOGIC
	if animator then
		animator.AnimationPlayed:Connect(function(track)
			if not isEnabled then return end

			local tool = character:FindFirstChildOfClass("Tool")
			local isHoldingGun = (tool and tool.Name == TARGET_TOOL_NAME)

			local timeSinceUnequip = os.clock() - lastUnequippedTime
			local withinCooldown = timeSinceUnequip <= COOLDOWN_DURATION

			if isHoldingGun or withinCooldown then
				if track.Priority == Enum.AnimationPriority.Action then
					track:Stop()
				end
			end
		end)
	end

	-- 2. SOUND EFFECT & TIMESTAMP LOGIC
	character.ChildAdded:Connect(function(child)
		if not isEnabled then return end
		if child:IsA("Tool") and child.Name == TARGET_TOOL_NAME then
			actionSound:Play()
		end
	end)

	character.ChildRemoved:Connect(function(child)
		if not isEnabled then return end
		if child:IsA("Tool") and child.Name == TARGET_TOOL_NAME then
			actionSound:Play()
			lastUnequippedTime = os.clock()
		end
	end)
end

--------------------------------------------------
-- INITIALIZATION
--------------------------------------------------

if player.Character then
	setupGunSystem(player.Character)
end

player.CharacterAdded:Connect(setupGunSystem)
