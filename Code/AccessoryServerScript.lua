-- Show case - https://youtu.be/9ZY_2D1Cv_U
local DS = game:GetService("DataStoreService")
local RS = game:GetService("ReplicatedStorage")
local HTTP = game:GetService("HttpService")
local Players = game:GetService("Players")
local event = RS.Remotes:WaitForChild("AccessoryFunction")
local buffModule = require(script.Parent.BuffModule)
local accessoryData = DS:GetDataStore("PlayersAccessories")
local accessoryDetector = workspace.gameDetectors:WaitForChild("accessories")
local accesories = {}

function Update(player:Player)
	local accessoryValue = Instance.new("StringValue")
	wait(1)
	accessoryValue.Name = "Accessory"
	accessoryValue.Value = HTTP:JSONEncode(accesories[player.UserId]["AllAccessories"])
	accessoryValue.Parent = player
end

function Load(player:Player)
	local dataBase = accessoryData:GetAsync(tostring(player.UserId).."Data") or {
		["AllAccessories"] = {},
		["Equiped"] = {}
	}
	print(dataBase)
	accesories[player.UserId] = dataBase
	for i,v in accesories[player.UserId]["Equiped"] do
		EquipAccessory(player,v)
	end
	local accesoriesFolder = Instance.new("Folder")
	accesoriesFolder.Name = "AccesoriesFolder"
	accesoriesFolder.Parent = player
	local accessoryValue = Instance.new("StringValue")
	wait(1)
	accessoryValue.Name = "Accessory"
	accessoryValue.Value = HTTP:JSONEncode(dataBase["AllAccessories"])
	accessoryValue.Parent = player
end


function Save(player:Player)
	local playerData = accesories[player.UserId]
	if accessoryData then
		accessoryData:SetAsync(tostring(player.UserId).."Data",playerData)
	end
	warn(playerData)
end
Players.PlayerAdded:Connect(Load)
Players.PlayerRemoving:Connect(Save)

function EquipAccessory(player:Player,accesoryName)
	if table.find(accesories[player.UserId]["AllAccessories"],accesoryName) then
		for i,v in RS:WaitForChild("Accessories"):GetChildren() do
			if table.find(accesories[player.UserId]["Equiped"],v.Name) then
				UnequipAccessory(player,v.Name)
			end
		end
		buffModule:AddBuff(player,accesoryName)
		
		print(1)
	end

end



function UnequipAccessory(player:Player,accesoryName)
	print(0)
	local asset = RS.Accessories:FindFirstChild(accesoryName)
	if asset then
		if table.find(accesories[player.UserId]["Equiped"], accesoryName) then			
			buffModule:RemoveBuff(player,accesoryName)
		else
			warn("Â áàçå äàííûõ òàêîãî àêñåññóàðà íåòó.",accesoryName)
		end

	end
end

function AccesoryFunction(plr:Player,accesoryName,arg1,arg2,arg3)
	print(plr,accesoryName)
	if plr.Character:FindFirstChild(accesoryName) then
		UnequipAccessory(plr,accesoryName)
		local needle = table.find(accesories[plr.UserId]["Equiped"],accesoryName)
		table.remove(accesories[plr.UserId]["Equiped"],needle)
	elseif  table.find(accesories[plr.UserId]["AllAccessories"],accesoryName) then
		EquipAccessory(plr,accesoryName)
		table.insert(accesories[plr.UserId]["Equiped"],accesoryName)
	end
end

function AddAccessory(child)
	local player:Player = Players:FindFirstChild(child.Name)
	if not table.find(accesories[player.UserId]["AllAccessories"],child.Value) then
		table.insert(accesories[player.UserId]["AllAccessories"],child.Value)
		print(accesories[player.UserId])
	end
	child:Destroy()
	Update(player)
end

accessoryDetector.ChildAdded:Connect(AddAccessory)

event.OnServerInvoke = AccesoryFunction
