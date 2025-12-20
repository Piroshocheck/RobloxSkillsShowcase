
--[[
		|||||||||||||||||||||||| CMS LEGEND ALPHA ||||||||||||||||||||||||
Sorry about that comments. This is cause by IS0-8859-1 that github is not support.
Showcase on devforum - https://devforum.roblox.com/t/cms-legend-%D1%87%D0%B0%D1%82-%D0%B0%D0%B4%D0%BC%D0%B8%D0%BD-%D0%BA%D0%BE%D0%BC%D0%B0%D0%BD%D0%B4%D1%8B-%D0%B1%D0%B5%D0%B7-%D0%B7%D0%B0%D0%BC%D0%B0%D1%80%D0%BE%D1%87%D0%B5%D0%BA/4166327



]]

local Players = game:GetService('Players') -- Ñåðâèñ èãðîêîâ
local RS = game:GetService('ReplicatedStorage') -- Ñëóæáà õðàíåíèÿ
local sendRemote = RS:WaitForChild('ChatDisplay') -- Ðåìîóò ñîîáùåíèé â ÷àòå èãðîêîâ
local TCS = game:GetService('TextChatService') -- 	Ñåðâèñ ÷àòà
local PS = require(script.ProfileStore) -- Áàçà äàííûõ
local admLevels = require(script.AdminLevels) -- Àäìèí óðîâíè è êîìàíäû äîñòïóíûå èì
local admCommands = require(script.AdminCommands) -- Àäìèí êîìàíäû

-- Øàáëîí ñîîõðàíÿåìûõ äàííûõ îá èãðîêå
local teamplate = {
	IsMuted = 0, -- Îñòàâøååñÿ âðåìÿ çàãëóøêè
	AdminLevel = 0, -- Àäìèí óðîâåíü
}


local id

local PlayerStore = PS.New("ModerationStore", teamplate)
local Profiles: {[player]: typeof(PlayerStore:StartSessionAsync())} = {}

-- Çàãðóçêà è íàòñðîéêà èãðîêà êîãäà îí çàõîäèò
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
			player:Kick(`Îøèáêà çàãðóçêè áàçû äàííûõ. Ïîæàëóéñòà, ïåðåçàéäèòå`)
		end)

		if player.Parent == Players then
			Profiles[player] = profile
		else
			profile:EndSession()
		end

	else
		player:Kick(`Îøèáêà çàãðóçêè áàçû äàííûõ. Ïîæàëóéñòà, ïåðåçàéäèòå.`)
	end
-- Âûäà÷à èãðîêó àéäè ïðè çàõîäå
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

	--Íàñòðîéêà çíà÷åíèé
	
	--Ïàïêà, â êîòîðîé õðàíèòñÿ èíôîðìàöèÿ î èãðîêå. Åãî àéäè, àäìèí óðîâåíü è ñòàòóñ çàãëóøêè
	local statFolder = Instance.new('Folder')
	statFolder.Name = 'CMSPlayerStat'
	statFolder.Parent = player
	
	--Èíäèôèêàòîð èãðîêà
	local idValue = Instance.new('IntValue')
	idValue.Name = 'ID'
	idValue.Value = id
	idValue.Parent = statFolder
	
	--Ñòàòóñ çàãëóøêè èãðîêà.
	local isMuted = Instance.new('IntValue')
	isMuted.Name = 'IsMuted'
	isMuted.Value = profile.Data.IsMuted or 0
	isMuted.Parent = statFolder
	
	--Àäìèí óðîâåíü èãðîêà
	local admLevel = Instance.new('IntValue')
	admLevel.Name = 'AdminLevel'
	admLevel.Value = profile.Data.AdminLevel
	admLevel.Parent = statFolder
	
	-- Çàïóñê  îñòàâøåãîñÿ âðåìåíè çàãëóøêè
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






-- Ôóíêöèÿ çàïóñêà êîìàíäû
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



-- Ïîäêëþ÷åíèå ôóíêöèè âûøå ê êàæäîé êîìàíäå â TCS
for i,v in TCS:FindFirstChild('Commands'):GetChildren() do
	if v:IsA('TextChatCommand') then
		v.Triggered:Connect(function(origin,unfiltered)
			task.spawn(function()
				Command(origin,unfiltered)
			end)
		end)
	end
end

-- Êàê òîëüêî ïîÿâëÿåòñÿ TextSoutce èãðîêà, ìóòèì åãî åñëè íà èãðîêå åñòü çàãëóøêà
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

-- Ñîõðàíÿåì äàííûå èãðîêà.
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
-- Ïîäêëþ÷åíèå ôóíêöèè íàñòðîéêè èãðîêà ê âûçîâó î ïîÿâëåíèè èãðîêà â èãðå
Players.PlayerAdded:Connect(PlayerAdded)


