local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- Configurações
local collecting = false
local collectionRadius = 150
local collectionCooldown = 0.4

local ballsFolderName = "World8Balls"
local sphereName = "Sphere.004"
local promptName = "BallClaimPrompt"

local collectedCount = 0
local currentTarget = "Nenhum"

-- Criar UI
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("BallCollectorUI")
if oldGui then
	oldGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BallCollectorUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 360, 0, 420)
mainFrame.Position = UDim2.new(0.5, -180, 0.5, -210)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 14)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(85, 85, 130)
mainStroke.Thickness = 1.4
mainStroke.Transparency = 0.25
mainStroke.Parent = mainFrame

local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 55)
topBar.BackgroundColor3 = Color3.fromRGB(28, 28, 40)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 14)
topCorner.Parent = topBar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -100, 0, 28)
title.Position = UDim2.new(0, 18, 0, 7)
title.BackgroundTransparency = 1
title.Text = "by eujunioofc"
title.TextColor3 = Color3.fromRGB(333, 115, 255)
title.TextSize = 19
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = topBar

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -100, 0, 18)
subtitle.Position = UDim2.new(0, 18, 0, 33)
subtitle.BackgroundTransparency = 1
subtitle.Text = "@eujunioofc"
subtitle.TextColor3 = Color3.fromRGB(145, 145, 170)
subtitle.TextSize = 12
subtitle.Font = Enum.Font.Gotham
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = topBar

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 34, 0, 34)
minimizeBtn.Position = UDim2.new(1, -78, 0, 10)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 62)
minimizeBtn.Text = "-"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.TextSize = 22
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.BorderSizePixel = 0
minimizeBtn.Parent = topBar

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 8)
minCorner.Parent = minimizeBtn

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 34, 0, 34)
closeBtn.Position = UDim2.new(1, -39, 0, 10)
closeBtn.BackgroundColor3 = Color3.fromRGB(185, 55, 70)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 15
closeBtn.Font = Enum.Font.GothamBold
closeBtn.BorderSizePixel = 0
closeBtn.Parent = topBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeBtn

local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, -28, 1, -75)
content.Position = UDim2.new(0, 14, 0, 65)
content.BackgroundTransparency = 1
content.Parent = mainFrame

local statusCard = Instance.new("Frame")
statusCard.Size = UDim2.new(1, 0, 0, 95)
statusCard.BackgroundColor3 = Color3.fromRGB(24, 24, 34)
statusCard.BorderSizePixel = 0
statusCard.Parent = content

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 12)
statusCorner.Parent = statusCard

local statusStroke = Instance.new("UIStroke")
statusStroke.Color = Color3.fromRGB(60, 60, 90)
statusStroke.Thickness = 1
statusStroke.Transparency = 0.35
statusStroke.Parent = statusCard

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0, 14, 0, 14)
statusDot.Position = UDim2.new(0, 18, 0, 18)
statusDot.BackgroundColor3 = Color3.fromRGB(220, 70, 70)
statusDot.BorderSizePixel = 0
statusDot.Parent = statusCard

local dotCorner = Instance.new("UICorner")
dotCorner.CornerRadius = UDim.new(1, 0)
dotCorner.Parent = statusDot

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -50, 0, 24)
statusLabel.Position = UDim2.new(0, 42, 0, 13)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Status: Parado"
statusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
statusLabel.TextSize = 16
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = statusCard

local countLabel = Instance.new("TextLabel")
countLabel.Size = UDim2.new(1, -36, 0, 22)
countLabel.Position = UDim2.new(0, 18, 0, 42)
countLabel.BackgroundTransparency = 1
countLabel.Text = "Bolas coletadas: 0"
countLabel.TextColor3 = Color3.fromRGB(165, 165, 190)
countLabel.TextSize = 13
countLabel.Font = Enum.Font.Gotham
countLabel.TextXAlignment = Enum.TextXAlignment.Left
countLabel.Parent = statusCard

local targetLabel = Instance.new("TextLabel")
targetLabel.Size = UDim2.new(1, -36, 0, 22)
targetLabel.Position = UDim2.new(0, 18, 0, 66)
targetLabel.BackgroundTransparency = 1
targetLabel.Text = "Alvo atual: Nenhum"
targetLabel.TextColor3 = Color3.fromRGB(130, 130, 160)
targetLabel.TextSize = 12
targetLabel.Font = Enum.Font.Gotham
targetLabel.TextXAlignment = Enum.TextXAlignment.Left
targetLabel.TextTruncate = Enum.TextTruncate.AtEnd
targetLabel.Parent = statusCard

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, 0, 0, 52)
toggleBtn.Position = UDim2.new(0, 0, 0, 112)
toggleBtn.BackgroundColor3 = Color3.fromRGB(65, 120, 255)
toggleBtn.Text = "INICIAR COLETA"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 16
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.BorderSizePixel = 0
toggleBtn.Parent = content

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 12)
toggleCorner.Parent = toggleBtn

local radiusLabel = Instance.new("TextLabel")
radiusLabel.Size = UDim2.new(1, 0, 0, 22)
radiusLabel.Position = UDim2.new(0, 0, 0, 182)
radiusLabel.BackgroundTransparency = 1
radiusLabel.Text = "Raio de busca"
radiusLabel.TextColor3 = Color3.fromRGB(215, 215, 230)
radiusLabel.TextSize = 14
radiusLabel.Font = Enum.Font.GothamBold
radiusLabel.TextXAlignment = Enum.TextXAlignment.Left
radiusLabel.Parent = content

local radiusBox = Instance.new("TextBox")
radiusBox.Size = UDim2.new(1, 0, 0, 42)
radiusBox.Position = UDim2.new(0, 0, 0, 208)
radiusBox.BackgroundColor3 = Color3.fromRGB(24, 24, 34)
radiusBox.Text = tostring(collectionRadius)
radiusBox.PlaceholderText = "Ex: 150"
radiusBox.TextColor3 = Color3.fromRGB(255, 255, 255)
radiusBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 145)
radiusBox.TextSize = 15
radiusBox.Font = Enum.Font.Gotham
radiusBox.BorderSizePixel = 0
radiusBox.Parent = content

local radiusCorner = Instance.new("UICorner")
radiusCorner.CornerRadius = UDim.new(0, 10)
radiusCorner.Parent = radiusBox

local cooldownLabel = Instance.new("TextLabel")
cooldownLabel.Size = UDim2.new(1, 0, 0, 22)
cooldownLabel.Position = UDim2.new(0, 0, 0, 262)
cooldownLabel.BackgroundTransparency = 1
cooldownLabel.Text = "Cooldown"
cooldownLabel.TextColor3 = Color3.fromRGB(215, 215, 230)
cooldownLabel.TextSize = 14
cooldownLabel.Font = Enum.Font.GothamBold
cooldownLabel.TextXAlignment = Enum.TextXAlignment.Left
cooldownLabel.Parent = content

local cooldownBox = Instance.new("TextBox")
cooldownBox.Size = UDim2.new(1, 0, 0, 42)
cooldownBox.Position = UDim2.new(0, 0, 0, 288)
cooldownBox.BackgroundColor3 = Color3.fromRGB(24, 24, 34)
cooldownBox.Text = tostring(collectionCooldown)
cooldownBox.PlaceholderText = "Ex: 0.4"
cooldownBox.TextColor3 = Color3.fromRGB(255, 255, 255)
cooldownBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 145)
cooldownBox.TextSize = 15
cooldownBox.Font = Enum.Font.Gotham
cooldownBox.BorderSizePixel = 0
cooldownBox.Parent = content

local cooldownCorner = Instance.new("UICorner")
cooldownCorner.CornerRadius = UDim.new(0, 10)
cooldownCorner.Parent = cooldownBox

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, 0, 0, 24)
footer.Position = UDim2.new(0, 0, 1, -26)
footer.BackgroundTransparency = 1
footer.Text = "Tecla F: iniciar/parar"
footer.TextColor3 = Color3.fromRGB(130, 130, 155)
footer.TextSize = 12
footer.Font = Enum.Font.Gotham
footer.Parent = content

-- Atualizar UI
local function updateUI()
	if collecting then
		statusLabel.Text = "Status: Coletando"
		statusDot.BackgroundColor3 = Color3.fromRGB(70, 220, 120)
		toggleBtn.Text = "PARAR COLETA"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(220, 70, 80)
	else
		statusLabel.Text = "Status: Parado"
		statusDot.BackgroundColor3 = Color3.fromRGB(220, 70, 70)
		toggleBtn.Text = "INICIAR COLETA"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(65, 120, 255)
	end

	countLabel.Text = "Bolas coletadas: " .. tostring(collectedCount)
	targetLabel.Text = "Alvo atual: " .. tostring(currentTarget)
end

-- Arrastar UI
local dragging = false
local dragStart
local startPos

topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position
	end
end)

topBar.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart

		mainFrame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

-- Funções
local function updateValuesFromBoxes()
	local radiusValue = tonumber(radiusBox.Text)
	local cooldownValue = tonumber(cooldownBox.Text)

	if radiusValue and radiusValue > 0 then
		collectionRadius = radiusValue
	else
		radiusBox.Text = tostring(collectionRadius)
	end

	if cooldownValue and cooldownValue >= 0 then
		collectionCooldown = cooldownValue
	else
		cooldownBox.Text = tostring(collectionCooldown)
	end
end

local function startCollecting()
	if collecting then return end

	updateValuesFromBoxes()
	collecting = true
	print("Coleta iniciada")
	updateUI()
end

local function stopCollecting()
	collecting = false
	currentTarget = "Nenhum"
	print("Coleta parada")
	updateUI()
end

local function ensureCharacterAlive()
	if not character or not character.Parent or not humanoid or humanoid.Health <= 0 then
		stopCollecting()

		character = player.CharacterAdded:Wait()
		humanoid = character:WaitForChild("Humanoid")

		return false
	end

	return true
end

-- Procurar bolas em workspace.World8Balls
local function findNearbyBalls()
	local nearbyBalls = {}

	if not character or not character.Parent then
		return nearbyBalls
	end

	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then
		return nearbyBalls
	end

	local ballsFolder = workspace:FindFirstChild(ballsFolderName)
	if not ballsFolder then
		warn("Pasta não encontrada:", ballsFolderName)
		return nearbyBalls
	end

	local characterPos = humanoidRootPart.Position

	for _, ballModel in ipairs(ballsFolder:GetChildren()) do
		local sphere = ballModel:FindFirstChild(sphereName)

		if sphere and sphere:IsA("BasePart") then
			local prompt = sphere:FindFirstChild(promptName)

			if prompt and prompt:IsA("ProximityPrompt") then
				local distance = (sphere.Position - characterPos).Magnitude

				if distance <= collectionRadius then
					table.insert(nearbyBalls, {
						model = ballModel,
						sphere = sphere,
						prompt = prompt,
						distance = distance
					})
				end
			end
		end
	end

	table.sort(nearbyBalls, function(a, b)
		return a.distance < b.distance
	end)

	return nearbyBalls
end

-- Ativar ProximityPrompt
local function holdPrompt(prompt)
	if not prompt or not prompt:IsA("ProximityPrompt") then
		return false
	end

	local holdTime = prompt.HoldDuration

	local success = pcall(function()
		prompt:InputHoldBegin()

		task.wait(holdTime + 0.15)

		prompt:InputHoldEnd()
	end)

	return success
end

-- Coletar bola
local function collectBall(ballData)
	if not ballData or not ballData.sphere or not ballData.prompt then
		return false
	end

	if not ballData.sphere.Parent or not ballData.model.Parent then
		return false
	end

	if not ensureCharacterAlive() then
		return false
	end

	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then
		return false
	end

	local sphere = ballData.sphere
	local prompt = ballData.prompt
	local ballModel = ballData.model

	local distance = (sphere.Position - humanoidRootPart.Position).Magnitude
	if distance > collectionRadius then
		return false
	end

	currentTarget = ballModel.Name
	updateUI()

	-- Ir até a bola
	local targetPosition = sphere.Position + Vector3.new(0, 2.5, 0)

	local tweenInfo = TweenInfo.new(
		0.35,
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.Out
	)

	local tween = TweenService:Create(
		humanoidRootPart,
		tweenInfo,
		{ CFrame = CFrame.new(targetPosition) }
	)

	tween:Play()
	tween.Completed:Wait()

	task.wait(0.15)

	-- Tentar acionar o BallClaimPrompt
	print("Tentando coletar:", sphere:GetFullName())
	print("Prompt:", prompt:GetFullName())
	print("HoldDuration:", prompt.HoldDuration)

	local activated = holdPrompt(prompt)

	if activated then
		local removed = false

		for _ = 1, 20 do
			if not ballModel or not ballModel.Parent then
				removed = true
				break
			end

			task.wait(0.1)
		end

		if removed then
			collectedCount += 1
			print("Bola coletada!")
			updateUI()
			return true
		else
			print("Prompt acionado, mas a bola ainda existe.")
			return false
		end
	else
		warn("Não foi possível acionar o prompt.")
		return false
	end
end

-- Loop principal
local function collectionLoop()
	while true do
		if collecting then
			if not ensureCharacterAlive() then
				task.wait(1)
				continue
			end

			local balls = findNearbyBalls()

			if #balls == 0 then
				currentTarget = "Nenhuma bola próxima"
				updateUI()
				task.wait(0.5)
				continue
			end

			for _, ballData in ipairs(balls) do
				if not collecting then
					break
				end

				if not ensureCharacterAlive() then
					break
				end

				if ballData and ballData.sphere and ballData.sphere.Parent then
					local success = collectBall(ballData)

					if success then
						task.wait(collectionCooldown)
					else
						task.wait(0.15)
					end
				end
			end
		end

		task.wait(0.1)
	end
end

-- Controles
local function setupControls()
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end

		if input.KeyCode == Enum.KeyCode.F then
			if collecting then
				stopCollecting()
			else
				startCollecting()
			end
		end
	end)
end

-- Botões da UI
toggleBtn.MouseButton1Click:Connect(function()
	if collecting then
		stopCollecting()
	else
		startCollecting()
	end
end)

minimizeBtn.MouseButton1Click:Connect(function()
	if content.Visible then
		content.Visible = false
		mainFrame.Size = UDim2.new(0, 360, 0, 55)
		minimizeBtn.Text = "+"
	else
		content.Visible = true
		mainFrame.Size = UDim2.new(0, 360, 0, 420)
		minimizeBtn.Text = "-"
	end
end)

closeBtn.MouseButton1Click:Connect(function()
	stopCollecting()
	screenGui:Destroy()
end)

radiusBox.FocusLost:Connect(updateValuesFromBoxes)
cooldownBox.FocusLost:Connect(updateValuesFromBoxes)

-- Inicialização
local function initialize()
	player.CharacterAdded:Connect(function(newChar)
		character = newChar
		humanoid = newChar:WaitForChild("Humanoid")
		stopCollecting()
	end)

	setupControls()
	task.spawn(collectionLoop)
	updateUI()

	print("Sistema de coleta inicializado!")
	print("Procurando bolas em:", "workspace." .. ballsFolderName)
	print("Peça:", sphereName)
	print("Prompt:", promptName)
	print("Pressione F para iniciar/parar")
end

initialize()
