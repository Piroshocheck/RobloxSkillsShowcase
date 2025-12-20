-- CODE SHOWCASE - https://youtu.be/cUI1MdTYJWE
local RS = game:GetService("ReplicatedStorage")
local remotes = RS:WaitForChild('Remotes')
local event = remotes:WaitForChild("Build")
local craft = require(RS:WaitForChild("CraftReceipts"))


function Build(player:Player,buildingName,BuildingCframe)
	if RS:WaitForChild("Assets"):WaitForChild("Craft"):WaitForChild("Buildings"):FindFirstChild(buildingName) and BuildingCframe and craft[buildingName] then
		local receipt = craft[buildingName]
		local playerInventory = player:FindFirstChild("PlayerData"):FindFirstChild("Inventory")
		for i,v in receipt do
			if i ~= "Type" and i ~= "Name" then
			if not playerInventory:FindFirstChild(i) or playerInventory:FindFirstChild(i).Value < v then
				warn("Предмета недостаточно для крафта")
				print(">>>",i,playerInventory:FindFirstChild(i).Value)
				return
			end 
			end
		end
		for i,v in receipt do
			if i ~= "Type" and i~= "Name" then
				playerInventory:FindFirstChild(i).Value -= v
				if playerInventory:FindFirstChild(i).Value <= 0 then
					playerInventory:FindFirstChild(i):Destroy()
				end
			end
		end
		local newBuilding = RS:WaitForChild("Assets"):WaitForChild("Craft"):WaitForChild("Buildings"):FindFirstChild(buildingName):Clone()
		newBuilding:PivotTo(BuildingCframe)
		newBuilding.Parent = workspace
		print(newBuilding)
	end
end

event.OnServerInvoke = function(player:Player,buildingName,BuildingCframe)
	warn('222')
	Build(player,buildingName,BuildingCframe)
end

