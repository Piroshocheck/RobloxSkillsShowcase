-- Showcase - https://youtu.be/ZTqOr5eDvis
MsgService:SubscribeAsync("AcrossBan", function(Ban)
	if game.Players:FindFirstChild(Ban.Data) then
		game.Players:FindFirstChild(Ban.Data):Kick("Вы были забанены. Узнать причину можно связавшись с itsmylifes(дискорд).")
	end

end)

game.ReplicatedStorage.AdminSystem.Ban.OnServerEvent:Connect(function(plr,BanNickName,Reason)
	if plr:GetRankInGroup(9564939) >= 253 or plr.Name == "Player1" or plr.Name == "Player2" then
		local BansData = DS:GetDataStore("Bans")
		local Bans = BansData:GetAsync("Bans") or {}
		local BanPlayer = Players:FindFirstChild(BanNickName)
		local ID = Players:GetUserIdFromNameAsync(BanNickName)
		for i,v in Bans do
			if v[1] == ID then
				print("Уже заблокирован.")
				return
			end
		end
		if BanPlayer then
			table.insert(Bans,{BanPlayer.UserId,Reason})
			BansData:SetAsync("Bans", Bans)
			BanPlayer:Kick("Вы забанены по причине "..Reason)
			LoadServer()

		else
			local BanID = game.Players:GetUserIdFromNameAsync(BanNickName)
			table.insert(Bans,{BanID,Reason})
			BansData:SetAsync("Bans",Bans)
			MsgService:PublishAsync("AcrossBan",BanNickName)
			LoadServer()
		end
		LoadServer()
		print(Bans)
	else
		local BansData = DS:GetDataStore("Bans")
		local Bans = BansData:GetAsync("Bans") or {}
		Bans[plr.UserId] = "Попытка заблокировать игрока используя постороние программы."
		BansData:SetAsync("Bans",Bans)
		plr:Kick("Ты забанен за то, что пытался с помощью посторних программ забанить игрока.")
	end
end)

game.ReplicatedStorage.AdminSystem.Unban.OnServerEvent:Connect(function(plr,BanNickName,Reason)
	print('Принял. Начинаю обработку')
	if plr:GetRankInGroup(9564939) >= 253 or plr.Name == "Player1" or plr.Name == "Player2" then
		local BansData = DS:GetDataStore("Bans")
		local Bans = BansData:GetAsync("Bans") or {}
		local ID = game.Players:GetUserIdFromNameAsync(BanNickName)
		for i,v in Bans do
			if v[1] == ID then
				table.remove(Bans,i)
			end
		end
		BansData:SetAsync("Bans", Bans)
		print(Bans)
		LoadServer()
	else
		local BansData = DS:GetDataStore("Bans")
		local Bans = BansData:GetAsync("Bans") or {}
		Bans[plr.UserId] = "Попытка разблокировать игрока используя постороние программы."
		BansData:SetAsync("Bans",Bans)
		plr:Kick("Ты забанен за то, что пытался с помощью посторних программ разбанить игрока.")
		LoadServer()
	end

	print('Закончил обработку')
end)

MsgService:SubscribeAsync("AcrossKick", function(kick)
	local KicKPlayer = game.Players:FindFirstChild(kick.Data)
	if KicKPlayer then
		KicKPlayer:Kick("Вы были отключены от игры.")
	end
end)

game.ReplicatedStorage.AdminSystem.Kick.OnServerEvent:Connect(function(plr,KickNickname)
	if game.Players:FindFirstChild(KickNickname) then
		if plr:GetRankInGroup(9564939) >= 253 or plr.Name == "Player1" or plr.Name == "Player2" then
			local KicKPlayer = game.Players:FindFirstChild(KickNickname)
			if KicKPlayer then
				KicKPlayer:Kick("Вы были отключены от игры.")
			end
		else
			local BansData = DS:GetDataStore("Bans")
			local Bans = BansData:GetAsync("Bans") or {}
			Bans[plr.UserId] = "Попытка отключить игрока используя постороние программы."
			BansData:SetAsync("Bans",Bans)
			plr:Kick("Ты забанен за то, что пытался с помощью посторних программ отключить игрока.")
		end
	else
		if plr:GetRankInGroup(9564939) >= 253 or plr.Name == "Player1" or plr.Name == "Player2" then
			MsgService:PublishAsync("AcrossKick",KickNickname)
		end
	end

end)

