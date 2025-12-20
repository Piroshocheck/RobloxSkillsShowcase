-- CODE SHOWCASE - https://youtu.be/02Y8eayRsIQ
local AS = game:GetService("BadgeService") -- Инициализация сервиса выдачи достижений
local RS = game:GetService("ReplicatedStorage")
local  updateEvent = game.ReplicatedStorage.UpdateBadgeList
local achivementInfo = require(RS:WaitForChild("AchivementsInfo"))
local module = {}

-- При вызове функции вернется лист достижений.
-- Запись нового достижение производится как achivementX = BadgeId

-- Выдача достижения игроку.
function module:GiveAchivement(plr:Player,achivementName:string,data)
	local list = achivementInfo -- получаем лист достижений.
	local badgeInfo -- Переменная для информации о достижении.
	local badgeTable = list[achivementName]
	if list[achivementName] then -- Если находим достижение с таким именем в таблице, то продолжаем проверку.
		local success,Aerror = pcall(function()
			badgeInfo = AS:GetBadgeInfoAsync(list[achivementName].ID) -- С помощью защищеной функции pcall пытаемся получить информацию о достижении.
		end)
		-- Если произошла ошибка то выводим её в оутпут, и выходим из функции.
		if success and badgeInfo.IsEnabled ~= nil then
			local playerHadAchivement = AS:UserHasBadgeAsync(plr.UserId,list[achivementName].ID) -- true если у игрока есть данное достижение и false если его нет
			if success and  badgeInfo.IsEnabled == true then -- Если такое достижение включено, то выдаем достижение.
				if table[achivementName] then
					warn("Уже выданно.")
				end
				AS:AwardBadge(plr.UserId,list[achivementName].ID) -- Выдаем достижение.
				print("Достижение было выданно.") -- Оповещаем о том, что достижение выдано.
				plr:WaitForChild("leaderstats"):WaitForChild("Cash").Value += badgeTable.Reward
				updateEvent:FireClient(plr,data,achivementInfo,achivementName)
				return true
			else
				-- Если достижение выключенно, то оповещаем о том, что оно не доступно для выдачи.
				print(badgeInfo.IsEnabled,success)
				warn("При выполнении функции произошла ошибка. Достижение не включено. Для большей информации по ошибке, ознакомьтесь с топиком.")
				return false
			end
		else
			warn("Возникла ошибка при получении информации о достижении. Перепроверьте ID достижения и его название. Если ошибка не исчезла, ознакомьтесь с топиком.")
			warn(Aerror)
			return false
		end
	else
		-- Если при попытке получить достижение из списка система его не обнаруживает, то оповещаем о том, что система не нашла такое достижение.
		warn("Ошибка в имени достижения. Такого достиженя в базе данных нет. Для большей информации по ошибке, ознакомьтесь с топиком.")
		return false

	end


end

-- Вернет true если у игрока есть это достежние и false если нет.
function module:UserHasBadge(player:Player,achivementName:string)
	local list = achivementInfo -- Получаем лист достижений.
	if list[achivementName] then -- Если находим данное достижение в списке то начинаем проверять
		local success,Aerror = pcall(function()
			local badge = AS:GetBadgeInfoAsync(list[achivementName].ID) -- С помощью защищеной функции pcall пытаемся получить информацию о достижении.
		end)
		if success == true then
			local badgeStatus = AS:UserHasBadgeAsync(player.UserId,list[achivementName].ID) -- Проверяем, есть ли у игрока достижение
			return badgeStatus -- Возвращаем значение.
		else
			warn(Aerror)
			return nil
		end

	end
end

function module:GetAchivementInfo(achivementName:string)
	local badgeInfo
	local list = achivementInfo
	if list[achivementName] then
		local success,Aerror = pcall(function()
			badgeInfo = AS:GetBadgeInfoAsync(list[achivementName].ID)
		end)
		if success == true then
			local badgeInfoTable = {
				Name = badgeInfo.Name,
				Desc = badgeInfo.Description,
				Image = badgeInfo.IconImageId,
			}
			if badgeInfoTable.Desc == "" then badgeInfoTable.Desc = "У данного достижения нету описания." end
			return badgeInfoTable
		else
			warn(Aerror)
		end
	end
end

function module:UpdateAcivementProgress(plr:Player,achivementName:string,data,value)
	local debounce = 0
	local achivement = data["Progress"][achivementName]
	local achInfo = achivementInfo[achivementName]
	if data["Progress"][achivementName] then
		print(1)
		data["Progress"][achivementName] += value
	else
		data["Progress"][achivementName] = value
		print(data["Progress"][achivementName])
end

		warn(data["Progress"][achivementName])

		if achInfo.Goal <= data["Progress"][achivementName] then
			module:GiveAchivement(plr,achivementName,data)
			data["Progress"][achivementName] = nil
			updateEvent:FireClient(plr,data,achivementInfo)
			table.insert(data["Achivements"],achInfo.Name)
		else
			print("Недостаточно")
		end
		updateEvent:FireClient(plr,data,achivementInfo)
		return data

	end


return module

