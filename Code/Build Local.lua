-- CODE SHOWCASE - https://youtu.be/cUI1MdTYJWE
local TS = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local remotes = RS:WaitForChild('Remotes')
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local event = remotes:WaitForChild("Build")
local blueprintEvent = remotes:WaitForChild("Blueprint")
local positionCframe = Instance.new("CFrameValue")
local orientationCframe = Instance.new("CFrameValue")
local rotationDebounce = false
local clickCon

-- Анимация поворта чертежа
function Tween(model)
	local base = {Value = orientationCframe.Value*CFrame.Angles(0,math.rad(90),0)}
	local info = TweenInfo.new(1)
	local tween = TS:Create(orientationCframe,info,base)
	tween:Play()
	rotationDebounce = true

	orientationCframe:GetPropertyChangedSignal("Value"):Connect(function()
		local currentPivot = model:GetPivot()
		model:PivotTo(positionCframe*orientationCframe.Value)
	end)
	tween.Completed:Wait()
	rotationDebounce = false
end



-- Создание чертежа постройки
function Create(modelName)
	print(2)
	local model = RS:WaitForChild('Assets'):WaitForChild("Craft"):WaitForChild('Buildings'):WaitForChild(modelName):Clone()
	for i,v in model:GetDescendants() do
		if v:IsA("BasePart") then
			v.Color = Color3.new(0, 1, 0)
			v.Transparency = 0.5
			v.CanCollide = false
			v.CanQuery = false
		end
	end
	model.Parent = workspace
	local mouse = player:GetMouse()
	local movecon = mouse.Move:Connect(function()
		positionCframe = CFrame.new(mouse.Hit.Position)
		model:PivotTo(positionCframe*orientationCframe.Value.Rotation)
	end)
	local rotateCon = UIS.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.R and rotationDebounce == false then
			Tween(model)
		end
	end)
	
	 clickCon = mouse.Button1Down:Connect(function()
		event:InvokeServer(modelName,positionCframe*orientationCframe.Value.Rotation)
		model:Destroy()
		rotateCon:Disconnect()
		movecon:Disconnect()
		clickCon:Disconnect()
		return
	end)
	
end

blueprintEvent.OnClientEvent:Connect(Create)

