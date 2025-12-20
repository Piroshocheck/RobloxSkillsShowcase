-- Showcase - https://youtu.be/cUI1MdTYJWE
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local craftTable = require(RS:WaitForChild('CraftReceipts'))
local remotes = RS:WaitForChild('Remotes')
local buildEvent = remotes:WaitForChild("Build")
local chestEvent = remotes:WaitForChild("ItemChestAction")
local blueprintEvent = remotes:WaitForChild("Blueprint")
local module = {}

function module:Craft(player:Player,craftName)
	local craftReceipt = craftTable[craftName]
	if craftTable[craftName] then
		local model
		for i,v in RS:WaitForChild("Assets"):WaitForChild("Craft"):GetDescendants() do
			if v.Name == craftName then
				model = v
			end
		end

		if model == nil then
			return
		end

		local playerInventory = player:FindFirstChild("PlayerData"):FindFirstChild("Inventory")
		for i,v in craftReceipt do
			if i ~= "Type" and i ~= "Name" then
				local playerResource = playerInventory:FindFirstChild(i)
				if playerResource then
					if playerResource.Value < v then
						warn("Нехватает "..v-playerResource.Value.." "..i)
						warn(playerResource.Value,v)
						return	
					end
				else
					warn("У игрока нету ресурса ",i)
					return
				end
			end
		end


		if craftReceipt.Type == "Building" then

			blueprintEvent:FireClient(player,craftName)	
			return true
		end

		local folder
		if RS:FindFirstChild("Assets"):FindFirstChild("Craft"):FindFirstChild(craftReceipt.Type) then
			folder = RS:FindFirstChild("Assets"):FindFirstChild("Craft"):FindFirstChild(craftReceipt.Type)
		else
			warn("Такой дирректории предметов нет")
		end

		local tool = folder:FindFirstChild(craftName)
		if tool then
			for i,v in craftReceipt do
				if i ~= "Type" and i ~= "Name" then
					local resource = playerInventory:FindFirstChild(i)
					if resource and resource.Value >= v then
						resource.Value -= v
						if resource.Value <= 0 then
							resource:Destroy()
						end
					else
						return
					end
				end
			end
			if not playerInventory:FindFirstChild(tool.Name) then
				local value = Instance.new("IntValue")
				value.Name = tool.Name
				value.Value = 1
				value.Parent = playerInventory
			else
				playerInventory:FindFirstChild(tool.Name).Value += 1
			end
			return true
		end
	end

end

function EquipItem(player:Player,itemName)
	for i,v in RS.Assets.Craft:GetDescendants() do
		if v.Name == itemName and v:IsA("Tool") then
			if player:FindFirstChild("PlayerData"):FindFirstChild("Inventory"):FindFirstChild(v.Name) then
				player:FindFirstChild("PlayerData"):FindFirstChild("Inventory"):FindFirstChild(v.Name).Value -= 1
				if player:FindFirstChild("PlayerData"):FindFirstChild("Inventory"):FindFirstChild(v.Name).Value <= 0 then
					player:FindFirstChild("PlayerData"):FindFirstChild("Inventory"):FindFirstChild(v.Name):Destroy()
				end
				local clone = v:Clone()
				clone.Parent = player.Backpack
			end
		end
	end
end

function UnequipItem(player:Player,itemName)
	if player.Backpack:FindFirstChild(itemName) or player.Character:FindFirstChild(itemName) then
		if player:FindFirstChild("PlayerData"):FindFirstChild("Inventory"):FindFirstChild(itemName) then
			local item = player:FindFirstChild("PlayerData"):FindFirstChild("Inventory"):FindFirstChild(itemName)
			item.Value += 1
		else
			local item = Instance.new("IntValue")
			item.Name = itemName
			item.Value = 1
			item.Parent = player:FindFirstChild("PlayerData"):FindFirstChild("Inventory")
		end
		if player.Backpack:FindFirstChild(itemName) then
			player.Backpack:FindFirstChild(itemName):Destroy()
		else
			player.Character:FindFirstChild(itemName):Destroy()
		end
	end
end

function module:ItemAction(player:Player,itemName)
	if player.Backpack:FindFirstChild(itemName) or player.Character:FindFirstChild(itemName) then
		UnequipItem(player,itemName)
	elseif player:FindFirstChild("PlayerData"):FindFirstChild("Inventory"):FindFirstChild(itemName) then
		EquipItem(player,itemName)
	end

end

function module:DropItem(player:Player,itemName)
	if player:FindFirstChild("PlayerData"):FindFirstChild("Inventory"):FindFirstChild(itemName) then
		local item = player:FindFirstChild("PlayerData"):FindFirstChild("Inventory"):FindFirstChild(itemName)
		local model = RS:WaitForChild("Assets"):FindFirstChild("Resources"):FindFirstChild(itemName)
		if model then
			item.Value -= 1
			if item.Value <= 0 then
				item:Destroy()
			end
			local clone = model:Clone()
			clone.Parent = workspace:WaitForChild("DroppedResources")
			clone:PivotTo(player.Character:GetPivot()+Vector3.new(3,5,0))
		end
	end
end

function module:ChestItem(player:Player,itemName,chest,action)
	local lootFolder
	for i,v in workspace:GetDescendants() do
		if v == chest then
			for y,x in v:GetDescendants() do
				if x.Name == "Loot" then
					lootFolder = x
					break
				end
			end
		end
	end
	if lootFolder then
		if action == "Put" then
			if player:FindFirstChild("PlayerData"):FindFirstChild("Inventory"):FindFirstChild(itemName) then
				local item = player:FindFirstChild("PlayerData"):FindFirstChild("Inventory"):FindFirstChild(itemName)
				local value = Instance.new("IntValue")
				value.Name = itemName
				value.Value = item.Value
				value.Parent = lootFolder
				item:Destroy()
				return true
			end
		end

		if action == "Take" then
			if lootFolder:FindFirstChild(itemName) then
				local item = lootFolder:FindFirstChild(itemName)
				local value = Instance.new("IntValue")
				value.Name = item.Name
				value.Value = item.Value
				value.Parent = player:FindFirstChild("PlayerData"):FindFirstChild("Inventory")
				item:Destroy()
				return true
			end
		end
	end
end

return module

