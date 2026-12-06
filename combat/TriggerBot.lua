-- combat/TriggerBot.lua
-- Shoots when camera look ray hits an enemy character.
-- Uses mouse1click / press-release; reaction delay 0–500ms.
-- Hit-part filter is a multi dropdown (all selected by default).

local Services = (_G.__kasbah_req("core/Services"))
local PlayersUtil = (_G.__kasbah_req("core/Players"))

local TriggerBot = {
	Enabled = false,
	Settings = {
		ReactionMs = 50,
		-- set of allowed zones; dropdown multi writes this
		Parts = {
			Head = true,
			Body = true,
			Root = true,
			Feet = true,
			Legs = true,
		},
		TeamCheck = true,
		MaxDistance = 500,
	},
	_pending = false,
	_lastFire = 0,
}

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local NAME_ZONE = {
	Head = "Head",
	UpperTorso = "Body",
	LowerTorso = "Body",
	Torso = "Body",
	HumanoidRootPart = "Root",
	RootPart = "Root",
	LeftFoot = "Feet",
	RightFoot = "Feet",
	["Left Leg"] = "Feet",
	["Right Leg"] = "Feet",
	LeftUpperLeg = "Legs",
	RightUpperLeg = "Legs",
	LeftLowerLeg = "Legs",
	RightLowerLeg = "Legs",
}

local function localAlive()
	local char = Services.LocalPlayer.Character
	if not char then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum ~= nil and hum.Health > 0
end

local function doClick()
	-- try several input paths; this game is picky
	local ok = false
	if type(mouse1click) == "function" then
		pcall(mouse1click)
		ok = true
	end
	if not ok and type(mouse1press) == "function" then
		pcall(mouse1press)
		task.wait(0.04)
		pcall(mouse1release)
		ok = true
	end
	pcall(function()
		local vim = game:GetService("VirtualInputManager")
		local pos = Services.UserInputService:GetMouseLocation()
		vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
		task.wait(0.04)
		vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
	end)
end

local function enemyUnderCrosshair()
	local cam = Services.Camera
	local lp = Services.LocalPlayer
	if not cam or not lp then return false end

	local filter = { lp.Character }
	rayParams.FilterDescendantsInstances = filter

	local result = Services.Workspace:Raycast(
		cam.CFrame.Position,
		cam.CFrame.LookVector * (TriggerBot.Settings.MaxDistance or 500),
		rayParams
	)
	if not result or not result.Instance then return false end

	local model = result.Instance:FindFirstAncestorOfClass("Model")
	if not model then return false end
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end

	local plr = Services.Players:GetPlayerFromCharacter(model)
	if not plr or plr == lp then return false end

	if TriggerBot.Settings.TeamCheck then
		local enemies = PlayersUtil.getEnemies({ teamCheck = true })
		local found = false
		for _, e in ipairs(enemies) do
			if e.Player == plr then found = true break end
		end
		if not found then return false end
	end

	local zone = NAME_ZONE[result.Instance.Name] or "Body"
	-- if user cleared all parts, treat as none
	local any = false
	for _, v in pairs(TriggerBot.Settings.Parts) do
		if v then any = true break end
	end
	if not any then return false end
	if not TriggerBot.Settings.Parts[zone] then return false end
	return true
end

function TriggerBot.step()
	if not TriggerBot.Enabled then return end
	if not localAlive() then return end
	if TriggerBot._pending then return end
	if Services.UserInputService:GetFocusedTextBox() then return end

	local now = os.clock()
	local minGap = math.max((TriggerBot.Settings.ReactionMs or 0) / 1000, 0.08)
	if now - TriggerBot._lastFire < minGap then return end

	if not enemyUnderCrosshair() then return end

	TriggerBot._pending = true
	local delay = (TriggerBot.Settings.ReactionMs or 0) / 1000
	task.delay(delay, function()
		if TriggerBot.Enabled and localAlive() and enemyUnderCrosshair() then
			TriggerBot._lastFire = os.clock()
			doClick()
		end
		TriggerBot._pending = false
	end)
end

function TriggerBot.start()
	Services.RunService.Heartbeat:Connect(TriggerBot.step)
end

return TriggerBot
