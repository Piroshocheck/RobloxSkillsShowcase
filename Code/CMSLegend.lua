
--[[
		|||||||||||||||||||||||| CMS LEGEND ALPHA ||||||||||||||||||||||||
		Перед использованием ознакомьтесь как с этой подсказкой так и с топиком
		
		CMS LEGEND - это ультра доступная и кастомизированная ультилита команд, которая помогает облегчить
		повседневные проблемы путем чата и команд внутри него.
		Сам CMS LEGEND сейчас настроен на режим администрирования. Т.е. здесь есть команды мьюта, бана, разбана,
		размута.
		Но никто вам не запрещает кастомизировать CMS LEGEND и делать нужные вам команды!
		Это пока раняя вермия CMS LEGEND которая ищет фидбек. Если есть что предложить - смело пишите в топик!
		
		Как разархивировать?
		- Этот скрипт поместить в ServerScriptService
		- Скрипты AdminLevels и AdminCommands оставить в нем же
		- RemoteEvent ChatDisplay переместить в RS
		- Папку Commands переместить в TextChatService
		
		Настройка завершена!
		Приятного пользования!


]]

local Players = game:GetService('Players') -- Сервис игроков
local RS = game:GetService('ReplicatedStorage') -- Служба хранения
local sendRemote = RS:WaitForChild('ChatDisplay') -- Ремоут сообщений в чате игроков
local TCS = game:GetService('TextChatService') -- 	Сервис чата
local PS = require(script.ProfileStore) -- База данных
local admLevels = require(script.AdminLevels) -- Админ уровни и команды достпуные им
local admCommands = require(script.AdminCommands) -- Админ команды

-- Шаблон соохраняемых данных об игроке
local teamplate = {
	IsMuted = 0, -- Оставшееся время заглушки
	AdminLevel = 0, -- Админ уровень
}


local id

local PlayerStore = PS.New("ModerationStore", teamplate)
local Profiles: {[player]: typeof(PlayerStore:StartSessionAsync())} = {}

-- Загрузка и натсройка игрока когда он заходит
function PlayerAdded(player)
	local profile = PlayerStore:StartSessionAsync(`{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})
	if profile ~= nil then

		profile:AddUserId(player.UserId) 
		profile:Reconcile() 

		profile.OnSessionEnd:Connect(function()
			Profiles[player] = nil
			player:Kick(`Ошибка загрузки базы данных. Пожалуйста, перезайдите`)
		end)

		if player.Parent == Players then
			Profiles[player] = profile
		else
			profile:EndSession()
		end

	else
		player:Kick(`Ошибка загрузки базы данных. Пожалуйста, перезайдите.`)
	end
-- Выдача игроку айди при заходе
	repeat
		id = math.random(Players.MaxPlayers)
		for i,v in Players:GetChildren() do
			if v:FindFirstChild('ID') then
				if v:FindFirstChild('ID').Value == id then
					id = nil
				end
			end
		end
	until id ~= nil

	--Настройка значений
	
	--Папка, в которой хранится информация о игроке. Его айди, админ уровень и статус заглушки
	local statFolder = Instance.new('Folder')
	statFolder.Name = 'CMSPlayerStat'
	statFolder.Parent = player
	
	--Индификатор игрока
	local idValue = Instance.new('IntValue')
	idValue.Name = 'ID'
	idValue.Value = id
	idValue.Parent = statFolder
	
	--Статус заглушки игрока.
	local isMuted = Instance.new('IntValue')
	isMuted.Name = 'IsMuted'
	isMuted.Value = profile.Data.IsMuted or 0
	isMuted.Parent = statFolder
	
	--Админ уровень игрока
	local admLevel = Instance.new('IntValue')
	admLevel.Name = 'AdminLevel'
	admLevel.Value = profile.Data.AdminLevel
	admLevel.Parent = statFolder
	
	-- Запуск  оставшегося времени заглушки
	while isMuted.Value > 0 do
		wait(1)
		isMuted.Value -= 1
	end
	for i,v in TCS:GetDescendants() do
		if v:IsA('TextSource') and v.UserId == player.UserId then
			v.CanSend = true
		end
	end
end






-- Функция запуска команды
function Command(textSource:TextSource,fullCommand:string)
	local commandTable = fullCommand:split(' ')
	local player = 	Players:GetPlayerByUserId(textSource.UserId)
	if player then
		for i,v in admCommands do
			if i == commandTable[1] then
				task.spawn(function()
					admCommands[i](player,commandTable)
				end)
			end
		end
	end
end



-- Подключение функции выше к каждой команде в TCS
for i,v in TCS:FindFirstChild('Commands'):GetChildren() do
	if v:IsA('TextChatCommand') then
		v.Triggered:Connect(function(origin,unfiltered)
			task.spawn(function()
				Command(origin,unfiltered)
			end)
		end)
	end
end

-- Как только появляется TextSoutce игрока, мутим его если на игроке есть заглушка
TCS.DescendantAdded:Connect(function(child)
	if child:IsA("TextSource") then
		if Players:GetPlayerByUserId(child.UserId) then
			local player = Players:GetPlayerByUserId(child.UserId)
			local isMuted = player:WaitForChild('CMSPlayerStat'):FindFirstChild('IsMuted')
			if isMuted then
				if isMuted.Value >= 0 then
					child.CanSend = false
				end
			end
		end
	end
end)

-- Сохраняем данные игрока.
Players.PlayerRemoving:Connect(function(player)
	local profile = Profiles[player]
	if profile ~= nil then
		for i,v in player:FindFirstChild('CMSPlayerStat'):GetChildren() do
			if profile.Data[v.Name] then
				profile.Data[v.Name] = v.Value
			end
		end
		profile:EndSession()
		warn('CMS data saved')
	end
end)
-- Подключение функции настройки игрока к вызову о появлении игрока в игре
Players.PlayerAdded:Connect(PlayerAdded)

