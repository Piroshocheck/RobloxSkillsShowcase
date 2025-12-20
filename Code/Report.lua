-- Showcase - https://youtu.be/JU4Y1kjWeBI
local HTTP = game:GetService('HTTPService')
game.ReplicatedStorage.HTTP.SendReport.OnServerInvoke = function(plr,Scammer,Communicate,Reason)
	local webhook = "https://webhook.newstargeted.com/api/webhooks/1203044600596529202/WT8DyziJ_0c3cwIKCyEvfy4nJgfK9n34w0OGSHZb4E52yMLwiPbkAsctUaYt_I-t_07w"
	local plrname = plr.Name
	local payload = HTTP:JSONEncode({		name = "Полиция",
		content = tostring("Репорт от **"..plrname.."**: "..Reason..". Для связи с потерпевшим используйте предоставленные данные:"..Communicate..". Никнейм скамера:".."**"..Scammer.."**")
	})
	HTTP:PostAsync(webhook,payload)
	game.ReplicatedStorage.HTTP.ReportSended:FireClient(plr)
end

