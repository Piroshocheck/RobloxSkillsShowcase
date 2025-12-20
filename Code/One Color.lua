-- Showcase - https://youtu.be/BnMXtpV4LqM
local Players = game:GetService('Players')
local HTTP = game:GetService('HttpService')
local RS = game:GetService('ReplicatedStorage')
local remotes = RS:WaitForChild('Remotes')
local bonusFolder = RS:WaitForChild('BonusTools')
local logger = remotes:WaitForChild('Logger'):WaitForChild('remote')
local colorEvent = remotes:WaitForChild('Color')
local blocks = workspace:WaitForChild('ColorBlocks')
local ended = false
local numberToSpawnABonus = 3
-- Палитра цветов. Можно добавлять.
local colors = {
	BrickColor.new('Black'),
	BrickColor.new('Really red'),
	BrickColor.new('New Yeller'),
	BrickColor.new('Really blue'),
	BrickColor.new('Camo'),
	BrickColor.new('Reddish brown'),
	BrickColor.new('Eggplant'),
}

local colorsOnTheMap = {}
local bonusesOnTheMap = {}
local round = 0
local playersInGame = {}
local winners = {}

function CheckRegistredPlayers()
	local playersTable = {}
	for i,v in Players:GetChildren() do
		if v:FindFirstChild('MatchFlag') then
			local bool = v:FindFirstChild('MatchFlag')
			if bool.Value == true then
				table.insert(playersTable,v)
			end
		end
	end
	return playersTable
end

function BlockTrigger(object:BasePart)
	if object.Parent:FindFirstChild('Humanoid') then
		local char = object.Parent
		if Players:GetPlayerFromCharacter(char) then
			local player = Players:GetPlayerFromCharacter(char)
			if table.find(playersInGame,player) then
				local index = table.find(playersInGame,player)
				table.remove(playersInGame,index)
				if #playersInGame <= 1 then
					ended = true
				end
				if #playersInGame == 2 then
					warn(3)
					winners[player.Name] = 3
				elseif #playersInGame == 1 then
					warn(2)
					winners[player.Name] = 2
				end
				char:PivotTo(workspace.Spawns:GetChildren()[math.random(1,#workspace.Spawns:GetChildren())]:GetPivot())
			end
		end
	end
end

function NewRound()
	wait(5)
	local color

	repeat
		color = colors[math.random(1,#colors)]
	until table.find(colorsOnTheMap,color)

	warn('ЦВЕТ - ',color)
	colorEvent:FireAllClients(color,10-round)
	wait(10-round)
	for i,v in blocks:GetChildren() do
		if v.BrickColor ~= color then
			v.Transparency = 1
			v.CanCollide = false
			v.CanQuery = false
			v.CanTouch = false
		else
			local rndm = math.random(1,10)
			if rndm == numberToSpawnABonus then
				local rndmBonus = math.random(#bonusFolder:GetChildren())
				if bonusFolder:GetChildren()[rndmBonus] then
					local clone:Tool = bonusFolder:GetChildren()[rndmBonus]:Clone()
					clone.Handle.Position = v.Position+Vector3.new(0,5,0)
					clone.Parent = workspace
					clone:GetPropertyChangedSignal('Parent'):Connect(function()
						clone.Handle.Anchored = false
					end)
				end
			end
		end
	end
	wait(5)
	for i,v in blocks:GetChildren() do
		v.Transparency = 0
		v.CanCollide = true
		v.CanQuery = true
		v.CanTouch = true
	end
	if round < 9 then
		round += 1
	end
end

function StartGame()
	ended = false
	playersInGame = {}
	winners = {}
	round = 0
	local registredPlayers = CheckRegistredPlayers()
	if #registredPlayers < 1 then warn('Мало игроков. Ожидаем дальше') logger:FireAllClients('Недостаточно игроков для начала игры') wait(6) return 'LackOfPlayers' end
	for i,v:Player in registredPlayers do
		local blocksList = blocks:GetChildren()
		v.Character:PivotTo(blocksList[math.random(1,#blocksList)]:GetPivot()+Vector3.new(0,5,0))
		table.insert(playersInGame,v)
		local matchStartedLocalFlag = Instance.new('IntValue')
		matchStartedLocalFlag.Name = 'MatchStarted'
		matchStartedLocalFlag.Parent = v
	end
	while ended == false do
		if #playersInGame >= 1 then
			colorsOnTheMap = {}
			for i,v in blocks:GetChildren() do
				v.BrickColor = colors[math.random(1,#colors)]
				table.insert(colorsOnTheMap,v.BrickColor)
			end
			NewRound()
		end
	end
	if #playersInGame == 1 then
		winners[playersInGame[1].Name] = 1
		 warn('Победитель - ',playersInGame[1].Name)
		playersInGame[1].Character:PivotTo(workspace.Spawns:GetChildren()[math.random(1,#workspace.Spawns:GetChildren())]:GetPivot())
		if workspace:FindFirstChild('Triggers'):FindFirstChild('Result') then
			workspace:FindFirstChild('Triggers'):FindFirstChild('Result'):Destroy()
		end
		warn(winners)
		local trigger = Instance.new('StringValue')
		trigger.Name = 'Result'
		trigger.Value = HTTP:JSONEncode(winners)
		trigger.Parent = workspace:FindFirstChild('Triggers')
	end
end


workspace:WaitForChild('Kill').Touched:Connect(BlockTrigger)

wait(5)

while true do
	logger:FireAllClients('Матч начнется через 15 секунд. Приготовьтесь!')
	wait(15)
	StartGame()	
end

