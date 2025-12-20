-- In WIP. Nowadys i work on Point Of Interes generation Showcase - https://youtu.be/xy22NIGBTl4
local Players = game:GetService("Players")  
local RS = game:GetService("ReplicatedStorage")
local gameConfig = require(script.Parent.Config)
local assetLibrary = RS:WaitForChild("Assets")
local SIZE = 100     
local HEIGHT = 20      
local BASE = 0    
local SEED = math.random()  
local SCALE = 60      
local GRID = 4

local POI

local pointMN

local timer = workspace:GetServerTimeNow()
local chunk = {}      
local position = {}      
local positionn = {}

local rnd = Random.new()
local Tree_Scale = 0.6

local locationsLibrary = assetLibrary:WaitForChild("Locations")
local trees = assetLibrary:WaitForChild("MapResources"):WaitForChild("Trees")
local rocks = assetLibrary:WaitForChild("MapResources"):WaitForChild("Rocks")

function ThinkAboutPOI()
	local chance = rnd:NextInteger(1,10000)
	if chance >= 100 then
		local poi
		repeat
			local randomPoi = math.random(#gameConfig.POI)
			if gameConfig.POI[randomPoi] and gameConfig.POI[randomPoi].Type ~= 'Special' then
				poi = gameConfig.POI[randomPoi]
				return poi
			end
		until poi
	else
		return false
	end
end

function EntitySpawn(CFramePos:CFrame,material,y)
	local pos = CFramePos.Position
	local model
	if rnd:NextInteger(1,10000) <= Tree_Scale*100 then
		--warn(material)
		if material == Enum.Material.Grass then
			local treeArray = trees:GetChildren()
			local random = math.random(1,#treeArray)
			local newTree:Model = treeArray[random]:Clone()
			model = newTree
			local cx=pos.X
			local cz=pos.Z
			local cy=pos.y

			newTree:PivotTo(CFrame.new(cx, cy+newTree.PrimaryPart.Size.Y/1.7 , cz)) -- переместить
			newTree.Parent = workspace:WaitForChild("Trees")
		end

		if material == Enum.Material.Ground then
			local rocksArray = rocks:GetChildren()
			local random = math.random(1,#rocksArray)
			local newRock:Model = rocksArray[random]:Clone()
			model = newRock
			local cx=pos.X
			local cz=pos.Z
			local cy=pos.y

			newRock:PivotTo(CFrame.new(cx, cy+newRock.PrimaryPart.Size.Y*2.4, cz)) -- переместить
			newRock.Parent = workspace:WaitForChild("Rocks")
		end
	end
	--warn(model)
end

--[[
center - ЦЕНТР ТОЧКИ ИНТЕРЕСА 
position - КООРДИНАТА ЧАНКА НА КОТОРЫЙ РАСПОСТРАНЯЕТСЯ ЭТА ФУНКЦИЯ
R1 - НУ ТИПО ГДЕ БУДЕТ РАВНИНА
R2 - ЭТО ТАМ ГДЕ БУДЕТ СГЛАЖИВАНИЕ ДО ГЕНЕРИРУЕМОГО Y
Y2 - РАССЧЕТНЫЙ Y  КОТОРВЫЙ ТИПО ГЕНЕРИРУЕМОГО Y
Y0 - НУ ЭТО  РАВНИНА ДЛЯ ТОЧКИ 
]]
function NormalizeY(center: Vector3, position: Vector3, R1, R2)

	--warn({center}, {position})

	local Y1 = center.Y -- Y равнины. Типо где в мире будет. Типо это Y равнины
	local Y2 = position.Y -- Это генерируемый Y.

	local Y = Y1  -- возвращаемое значение

	local distPosition = Vector3.new(position.X,0,position.Z)
	local distCenter = Vector3.new(center.X,0,center.Z)


	local dist = (distPosition-distCenter).Magnitude -- ЭТО R 

	if dist <  R1 then
		--warn(R1,dist,R2)
		-- Игрок на точке
		-- ничего не делаем, мы его уже назначили
	elseif dist > R2 then
		--print(R1,dist,R2)
		-- Игрок отдаляется от точки
		Y = Y2
	else  -- а вот тут будем считать
		--warn(dist-R1)
		-- Игрок приближается к точке. Делаем сглажиивание
		Y = Y1   -- базовый уровень 
			+ (Y2-Y1)    -- разница высот 
			* (dist - R1)  -- удаление от R1
			/ (R2 - R1)   -- максимальное удаление
		--print('>>> ',R1,R2)

	end
	-- warn(dist, Y)

	return Y
end

-- дистанция на плоскости между двумя векторами
function PlaneDistance(x1: Vector3, x2: Vector3)
	local v1 = Vector3.new(x1.X, 0, x1.Z )
	local v2 = Vector3.new(x2.X, 0, x2.Z)

	-- разница между векторами в проекции на плоскость
	return (v1-v2).Magnitude  
end





function CreateChunk(x, z)
	local y = math.noise(SEED, x/SCALE, z/SCALE)  -- получаем координату
	local material = Enum.Material.Ground
	if y > 0.5 then
		material = Enum.Material.Glacier
	elseif y > 0.4 then
		material = Enum.Material.Snow
	elseif y > 0.2 then
		material = Enum.Material.LeafyGrass
	elseif y > 0 then
		material = Enum.Material.Grass
	elseif y < -0.2 then
		material = Enum.Material.Mud
	end


	y = BASE + HEIGHT * y  -- получаем координату

	local nearestPoint
	local previousPoint
	local point


	local generatedVector = Vector3.new(x,0,z)
	for i,v in workspace:WaitForChild('Spiral'):GetChildren() do
		if nearestPoint and   (generatedVector-v.Position).Magnitude  <= (generatedVector-nearestPoint).Magnitude   then
			nearestPoint = v.Position
			point = v
			
		elseif nearestPoint == nil then
			--warn('Я 3.14tooh')
			nearestPoint = v.Position
			point = v
		end
	end
	
	if previousPoint ~= point then
		--warn(point)
		previousPoint = point
	end
	
	y = NormalizeY(nearestPoint,Vector3.new(x,y,z),gameConfig.POI[1].R1,gameConfig.POI[1].R2)
	
	
	local dist = PlaneDistance(nearestPoint, Vector3.new(x,y,z))
	local noRes = false  -- не генерировать ресурсы
	if dist < gameConfig.POI[1].R1 then
		-- нормализация с учётом деревни	
		-- в деревне не генерируем ресурсы
		noRes = true
		material = Enum.Material.Asphalt

	end
	local success,aerror = pcall(function()
		-- создание ландшафта
		workspace.Terrain:FillBlock(
			CFrame.new(x*GRID, y*GRID, z*GRID),  -- где располагаем 
			Vector3.new(GRID,GRID,GRID),  -- какого размера
			material      -- что именно
		)
	end)

	if success == false then
		warn(x,y,z)
	end

	-- анти фриз (60 кадров в секунду)
	if workspace:GetServerTimeNow() - timer > 5/60 then
		timer = workspace:GetServerTimeNow()
		task.wait()
	end

	if noRes == false then
		-- генерация ресурсов  
		EntitySpawn(CFrame.new(x*GRID, y*GRID, z*GRID),material,y)
	end  
end


function CheckChunk(newPos)
	-- берём только целые координаты
	local posX = math.floor( newPos.X /GRID)
	local posZ = math.floor( newPos.Z /GRID)
	for x = posX - SIZE, posX + SIZE do
		for z = posZ - SIZE, posZ + SIZE do    
			if chunk[x] == nil then
				chunk[x] = {}
			end
			if chunk[x][z] == nil then
				chunk[x][z] = true
				CreateChunk(x, z)
			end
		end
	end 
end

local points = 500 -- Количество точек
local spiralFolder = Instance.new('Folder')
spiralFolder.Name = 'Spiral'
spiralFolder.Parent = workspace
local position = Vector3.new(0,0,0)

for i = 1, points do
	if #spiralFolder:GetChildren() >= 1000 then return end
	local t = i * 1.6  -- Параметр угла
	local x, y, z
	local isNormalDistance = true
		-- Архимедова спираль в 3D
		local r =  t*200 -- Радиус увеличивается линейно
		x = position.X + r * math.cos(t)
		y = position.Y  -- Добавляем высоту
		z = position.Z + r * math.sin(t)
		
		local previousPoint = 0
		local lastPoint
		
		for i,v in spiralFolder:GetChildren() do
		local number =tonumber( string.match(v.Name,"Point(%d+)"))
			if number and previousPoint < number then
				lastPoint = v
				previousPoint = number
			end
		end
		
		
		if lastPoint then
			if Vector3.new(x,y,z).Magnitude - lastPoint.Position.Magnitude < 600 then
				isNormalDistance = false
			end	
		end
	if isNormalDistance == true then
		local part = Instance.new('Part')
		part.Name = 'Point'..tostring(i)
		part.Material = Enum.Material.Neon
		part.Anchored = true
		part.Size = Vector3.new(10,10,10)
		part.Position = Vector3.new(x, y, z)
		part.BrickColor = BrickColor.new('Cyan')
		part.Parent = spiralFolder
	end
end


while true do  -- бесконечный цикл отрисовки мира
	for _, player in pairs(Players:GetPlayers()) do
		local character = player.Character
		if character and character.Parent then
			local pos = character:GetPivot()
			if positionn[character] ~= pos then  -- только для новой позиции 
				positionn[character] = pos
				CheckChunk( pos.Position )
			end
		end
	end
	task.wait(1)
end

