--[[
THIS IS OLD CODE. LIKE 2023-2024. I THINK THAT THIS CODE IS LOW SKILL. BUT WHY NOT?
Showcases
https://youtu.be/GnChiROjljs
https://youtu.be/HooWKIueYNY
]]
local globalfunctions = require(script.Parent.Parent.ModuleScripts.MainFunctions)
local CarsInfo = require(game.ServerScriptService.ModuleScripts.CarsInfo)
local RanksModule = require(game.ServerScriptService.ModuleScripts.CarRanksModule)
print(RanksModule)

game.Players.PlayerAdded:Connect(function(plr)
	globalfunctions.Load(plr)
	wait(2)

	for index, rank in RanksModule do
		for i,Car in CarsInfo do
			if Car["Rank"] == rank["Rank"] then
				local example = game.ReplicatedStorage.Examples.DealershipCarCard:Clone()
				example.Name = i
				local PlayerGui = plr.PlayerGui
				local GUI = PlayerGui:WaitForChild("Dealership")
				local Sections = GUI.Background:WaitForChild("Content"):WaitForChild("Sections")
				example.Parent = Sections:WaitForChild(Car["Category"])
				example.Rank.Text = Car["Rank"]
				example.Rank.BackgroundColor3 = rank["Color"]
				example.Rank.CarName.Text = i
				example.Rank.CarPrice.Text = Car["Price"]
			end
		end
	end

	
end)

game.Players.PlayerRemoving:Connect(function(plr)
	globalfunctions.Save(plr)
end)


game.ReplicatedStorage.DealershipRemotes.SendPurchaseRequest.OnServerEvent:Connect(function(player,CarName,Color)
	local PlayerCash = player.leaderstats["Рублей"]
	local CarInfo = CarsInfo[CarName]
	if PlayerCash.Value >= CarInfo["Price"] then
		local Car = Instance.new("StringValue",player.PlayerCars)
		Car.Value = CarName
		Car.Name = CarName
		Car:SetAttribute("Color",Color)
		PlayerCash.Value -= CarInfo["Price"]
		
		game.ReplicatedStorage.DealershipRemotes.PurchaseAnswer:FireClient(player,"success")
		game.ReplicatedStorage.Garage.UpdateCarList:FireClient(player,player:FindFirstChild("PlayerCars"):GetChildren())
	else
		game.ReplicatedStorage.DealershipRemotes.PurchaseAnswer:FireClient(player,"no money")
	end
end)

game.ReplicatedStorage.Garage.SpawnCar.OnServerEvent:Connect(function(plr,CarName,Color)
	if plr:FindFirstChild("PlayerCars"):FindFirstChild(CarName) then
		if workspace:FindFirstChild(plr.Name.."Car") then workspace:FindFirstChild(plr.Name.."Car"):Destroy() end
		Color = plr:FindFirstChild("PlayerCars"):FindFirstChild(CarName):GetAttribute("Color")
		globalfunctions.SpawnCar(plr,CarName,Color)
	end
end)

game.ReplicatedStorage.CarMarketRemotes.ServerSellRemote.OnServerEvent:Connect(function(plr,Ammount,ParkName)
	local Cars = workspace.PlayersCars:GetChildren()
	for i,v in Cars do
		if v:FindFirstChild("Owner") and v:FindFirstChild("Owner").Value == plr.Name then
			
			globalfunctions.CarSell(plr,v,ParkName,Ammount)
			print("Обнаружена машина. Запускаю функцию...")	
		else
			print('Не найдено. Перехожу к след.')
		end
	end
end)

game.ReplicatedStorage.CarMarketRemotes.BuyRemote.OnServerEvent:Connect(function(plr,seller)
	local Ammount
	local SellerPlayer:Player
	local CarName
	local Sign
	for i,v in workspace.Signs:GetChildren() do
		local Frame = v:FindFirstChild("Display"):FindFirstChild("SurfaceGui"):FindFirstChild("Frame")
		if Frame:FindFirstChild("TheSeller").Text == seller then
			Ammount = tonumber(Frame:FindFirstChild("CarPrice").Text)
			SellerPlayer = game.Players:FindFirstChild(seller)
			CarName = Frame:FindFirstChild("CarName").Text
			Sign = Frame
		end
	end
	if plr:FindFirstChild("leaderstats"):FindFirstChild("Рублей").Value >= Ammount then
		SellerPlayer:FindFirstChild("leaderstats"):FindFirstChild("Рублей").Value += Ammount
		plr:FindFirstChild("leaderstats"):FindFirstChild("Рублей").Value -= Ammount
		local Car = SellerPlayer:FindFirstChild("PlayerCars"):FindFirstChild(CarName)
		Car.Parent = plr:FindFirstChild("PlayerCars")
		local CarModel = globalfunctions.FindCarModel(SellerPlayer,CarName)
		if CarModel ~= nil then
			SellerPlayer.Character:FindFirstChild("Humanoid").Jump = true
			SellerPlayer.Character:PivotTo(Sign.Parent.Parent.Parent:GetPivot()+ Vector3.new(0,2,3))
			wait(1)
			CarModel:Destroy()
		end
		local NewCarsTablePlayer = {}
		local NewCarsTableSeller = {}
		for i,v in plr:FindFirstChild("PlayerCars"):GetChildren() do
			table.insert(NewCarsTablePlayer,v.Name)
		end
		for i,v in SellerPlayer:FindFirstChild("PlayerCars"):GetChildren() do
			table.insert(NewCarsTableSeller,v.Name)
		end
		game.ReplicatedStorage.Garage.UpdateCarList:FireClient(plr,NewCarsTablePlayer)
		game.ReplicatedStorage.Garage.UpdateCarList:FireClient(SellerPlayer,NewCarsTableSeller)
		Sign.CarName.Text = "Свободный слот"
		Sign.CarPrice.Text = ""
		Sign.TheSeller.Text = ""
		Sign.Parent.Parent.DealPromt.Enabled = false
		workspace.Parks:FindFirstChild(Sign.Parent.Parent.Parent.Name).SellPromt.Enabled = true
	end
end)

game.ReplicatedStorage.CarMarketRemotes.StopSellRemote.OnServerEvent:Connect(function(plr)
	local Sign
	for i,v in workspace.Signs:GetChildren() do
		local Frame = v:FindFirstChild("Display"):FindFirstChild("SurfaceGui"):FindFirstChild("Frame")
		if Frame:FindFirstChild("TheSeller").Text == plr.Name then
			Sign = Frame
		end
		Sign.CarName.Text = "Свободный слот"
		Sign.CarPrice.Text = ""
		Sign.TheSeller.Text = ""
		Sign.Parent.Parent.DealPromt.Enabled = false
		workspace.Parks:FindFirstChild(v.Name):FindFirstChild("SellPromt").Enabled = true
		end
end)

--MODULE SCRIPT--
local DataStoreService = game:GetService("DataStoreService")
local Http = game:GetService("HttpService")
local DataStore = DataStoreService:GetDataStore("GlobalDataStore")
local Players = game:GetService("Players")
local globalfunctions = {}

function globalfunctions.Load(plr:Player)
	local Data
	local gh = DataStore:GetAsync(tostring(plr.UserId))
	if gh or gh ~= nil then
		 Data = Http:JSONDecode(gh)
	else
		Data = {
			["Cash"] = 25000,
			["Level"] = 1,
			["XP"] = 0,
			["Card"] = false
		}
		warn("Игрок не имеет сохранения. Если это не так, то срочно предоставьте скриншот администрации")
	end
	
	local CarData
	local DSCarsData = DataStore:GetAsync(tostring(plr.UserId) .. "Cars")
	if DSCarsData ~= nil then
		CarData = Http:JSONDecode(DSCarsData)
	else
		CarData = {}
	end
	print(DataStore:GetAsync(tostring(plr.UserId)))
	print(CarData)
	local Leaderstats = Instance.new("Folder",plr)
	Leaderstats.Name = "leaderstats"
	local DataFolder = Instance.new("Folder",plr)
	DataFolder.Name = "DataFolder"
	local Cash = Instance.new("IntValue",Leaderstats)
	Cash.Name = "Рублей"
	Cash.Value = Data["Cash"]
	local Level = Instance.new("IntValue",Leaderstats)
	Level.Name = "Уровень"
	Level.Value = Data["Level"]
	local Cars = Instance.new("Folder",plr)
	Cars.Name = "PlayerCars"
	local CardInfo = Instance.new("BoolValue",DataFolder)
	CardInfo.Name = "Card"
	CardInfo.Value = Data["Card"]
	for i,v in CarData do
		local Car = Instance.new('StringValue',Cars)
		Car.Name = v[1]
		Car.Value = v[1]
		Car:SetAttribute("Color",Color3.fromRGB(v[2][1],v[2][2],v[2][3]))
		print(Car:GetAttribute("Color"))
		print("Задача загрузки сохранения машин выполнена")
	end
	print(CarData)
	local UpdateCarData = {}
	for i,v in CarData do
		table.insert(UpdateCarData,v[1])
	end
	game.ReplicatedStorage.Garage.UpdateCarList:FireClient(plr,UpdateCarData) print("Update")
	print("Debug. Данные загруженны")
	print(Data)
	return Data
	
	
end
  -- Initialize your DataStore

function globalfunctions.Save(plr:Player)
	local Cars = {}
	local Data = {
		["Cash"] = plr.leaderstats and plr.leaderstats["Рублей"] and plr.leaderstats["Рублей"].Value or 0,
		["Level"] = plr.leaderstats and plr.leaderstats["Уровень"] and plr.leaderstats["Уровень"].Value or 0,
		["Card"] = plr.DataFolder and plr.DataFolder.Card and plr.DataFolder.Card.Value or nil,
	}

	for i, v in pairs(plr:FindFirstChild('PlayerCars'):GetChildren()) do
		local CarName = v.Value
		local Color:Color3 = v:GetAttribute("Color")
		Cars[i] = {
			[1] = CarName,
			[2] = {Color.R*255, Color.G*255, Color.B*255}
		}
		if Cars[i][1] == "" or nil then
			warn("В сохранении появилась утечка. Потерянны данные. Необходимо срочное решение проблемы")
		end
	end

	print("Player Data:", Data)
	print("Cars Data:", Cars)

	local success, errorMessage = pcall(function()
		local PlayerdataJson = Http:JSONEncode(Data)
		local CarsdataJson = Http:JSONEncode(Cars)
		DataStore:SetAsync(tostring(plr.UserId), PlayerdataJson)
		DataStore:SetAsync(tostring(plr.UserId) .. "Cars", CarsdataJson)
	end)

	if success then
		print("Data Saved")
	else
		print("Data Not Saved: " .. errorMessage)
	end
end


function globalfunctions.SpawnCar(plr:Player,CarName:string,Color:Color3)
		for i,v in workspace.PlayersCars:GetChildren() do
			if v:FindFirstChild("Owner").Value == plr.Name then
				v:Destroy()
			end
		end
		local Car:Model = game.ServerStorage.Cars:FindFirstChild(CarName):Clone()
		Car.Parent = workspace.PlayersCars
		local Owner = Instance.new("StringValue",Car)
		Owner.Name = "Owner"
		Owner.Value = plr.Name
		local paintparts = Car:FindFirstChild("Body"):FindFirstChild("PAINT"):GetChildren()
		for i,v:MeshPart in paintparts do
			v.Color = Color
		end
		Car:PivotTo(plr.Character:GetPivot() + Vector3.new(2,6,15)
			
			
		)
end


function globalfunctions.CarSell(plr:Player,Car:Model,ParkName:string,Price)
	print({plr,Car.Name,ParkName,Price})
	local CarName = Car.Name
	local Stand = workspace.Signs:FindFirstChild(ParkName)
	local Frame = Stand:FindFirstChild("Display"):FindFirstChild("SurfaceGui"):FindFirstChild("Frame")
	if Stand and Frame then
		local Display = Stand:FindFirstChild("Display")
		Frame.CarName.Text = CarName
		Frame.CarPrice.Text = tostring(Price)
		Frame.TheSeller.Text = plr.Name
		Display.DealPromt.Enabled = true
		workspace:FindFirstChild("Parks"):FindFirstChild(ParkName).SellPromt.Enabled = false
	else
		print("Не найден стенд.")
	end
end


function globalfunctions.FindCarModel(plr:Player,CarName)
	local Cars = game.Workspace.PlayersCars:GetChildren()
	for i,v in Cars do
		if v.Name == CarName and v:FindFirstChild("Owner").Value == plr.Name then
			return v
			else return nil
		end
	end
	end

return globalfunctions

