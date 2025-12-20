-- showcase - https://youtu.be/9ZY_2D1Cv_U
local RS = game:GetService("ReplicatedStorage")
local module = {}

function module:AddBuff(player:Player,assetName)
	print(1)
	local asset = RS.Accessories:WaitForChild(assetName)
	if asset then
		local clone = asset:Clone()
		clone.Parent = workspace:WaitForChild(player.Name)
	else
		warn("Ñèñòåìà íå íàøëà òàêîãî àêñåññóàðà.")
		return
	end
	local buff = asset:GetAttribute("Buff")
	if buff == "Health" then
		local chacracter = workspace:WaitForChild(player.Name)
		local humanoid = chacracter:WaitForChild("Humanoid")
		if humanoid then
			local inscare = asset:GetAttribute("Inscare")
			local multiplier = asset:GetAttribute("Multiplier")
			if multiplier then
				local newHealth = humanoid.MaxHealth * multiplier
				humanoid.MaxHealth = newHealth
			end
			if inscare then
				local newHealth = humanoid.MaxHealth + inscare
				humanoid.MaxHealth = newHealth
			end
		end
	end
	if buff == "Speed" then
		local chacracter = workspace:WaitForChild(player.Name)
		local humanoid = chacracter:FindFirstChildWhichIsA("Humanoid")
		if humanoid then
			local inscare = asset:GetAttribute("Inscare")
			local multiplier = asset:GetAttribute("Multiplier")
			if multiplier then
				local newSpeed = humanoid.WalkSpeed * multiplier
				humanoid.WalkSpeed = newSpeed
			end
			if inscare then
				local newSpeed = humanoid.WalkSpeed + inscare
				humanoid.WalkSpeed = newSpeed
			end
		end
	end
	if buff == "Jump" then
		local chacracter = workspace:WaitForChild(player.Name)
		local humanoid = chacracter:FindFirstChildWhichIsA("Humanoid")
		if humanoid then
			local inscare = asset:GetAttribute("Inscare")
			local multiplier = asset:GetAttribute("Multiplier")
			if multiplier then
				local newJumpHeight = humanoid.JumpHeight * multiplier
				humanoid.JumpHeight = newJumpHeight
			end
			if inscare then
				local newJumpHeight = humanoid.JumpHeight + inscare
				humanoid.JumpHeight = newJumpHeight
			end
		end
	end
end

function module:RemoveBuff(player:Player,assetName)
	if workspace:WaitForChild(player.Name):FindFirstChild(assetName) then
		local asset = RS.Accessories:WaitForChild(assetName)
		workspace:WaitForChild(player.Name):FindFirstChild(assetName):Destroy()
	local buff = asset:GetAttribute("Buff")
	if buff == "Health" then
		local chacracter = workspace:WaitForChild(player.Name)
		local humanoid = chacracter:FindFirstChildWhichIsA("Humanoid")
		if humanoid then
			local inscare = asset:GetAttribute("Inscare")
			local multiplier = asset:GetAttribute("Multiplier")
			if multiplier then
				local newHealth = humanoid.MaxHealth / multiplier
				humanoid.MaxHealth = newHealth
			end
			if inscare then
				local newHealth = humanoid.MaxHealth - inscare
				humanoid.MaxHealth = newHealth
			end
		end
	end
	if buff == "Speed" then
		local chacracter = workspace:WaitForChild(player.Name)
		local humanoid = chacracter:FindFirstChildWhichIsA("Humanoid")
		if humanoid then
			local inscare = asset:GetAttribute("Inscare")
			local multiplier = asset:GetAttribute("Multiplier")
			if multiplier then
				local newSpeed = humanoid.WalkSpeed / multiplier
				humanoid.WalkSpeed = newSpeed
			end
			if inscare then
				local newSpeed = humanoid.WalkSpeed - inscare
				humanoid.WalkSpeed = newSpeed
			end
		end
	end
	if buff == "Jump" then
		local chacracter = workspace:WaitForChild(player.Name)
		local humanoid = chacracter:FindFirstChildWhichIsA("Humanoid")
		if humanoid then
			local inscare = asset:GetAttribute("Inscare")
			local multiplier = asset:GetAttribute("Multiplier")
			if multiplier then
				local newJumpHeight = humanoid.JumpHeight / multiplier
				humanoid.JumpHeight = newJumpHeight
			end
			if inscare then
				local newJumpHeight = humanoid.JumpHeight - inscare
				humanoid.JumpHeight = newJumpHeight
			end
		end
	end
	end
end

return module

