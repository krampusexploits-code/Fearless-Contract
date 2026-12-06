-- combat/TriggerBot.lua
-- Clicks when the crosshair ray hits a whitelisted enemy hit part.
-- Reaction delay 0–500 ms. Independent of Silent Aim.

local Services = (_G.__kasbah_req("core/Services"))
local PlayersUtil = (_G.__kasbah_req("core/Players"))
local Character = (_G.__kasbah_req("core/Character"))

local TriggerBot = {
	Enabled = false,
	Settings = {
		ReactionMs = 50,
		-- whitelist: all on by default
		Parts = {
			Head = true,
			Body = true,
			Root = true,
			Feet = true,
			Legs = true,
		},
		TeamCheck = true,
		MaxDistance = 400,
	},
	_pending = false,
	_lastFire = 0,
}

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local PART_TO_ZONE = {
	Head = "Head",
	UpperTorso = "Body",
	LowerTorso = "Body",
	Torso = "Body",
	HumanoidRootPart = "Root",
	LeftFoot = "Feet",
	RightFoot = "Feet",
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

local function click()
	pcall(function()
		if mouse1click then
			mouse1click()
			return
		end
		if mouse1press and mouse1release then
			mouse1press()
			task.wait(0.02)
			mouse1release()
			return
		end
		local vim = game:GetService("VirtualInputManager")
		if vim then
			local pos = Services.UserInputService:GetMouseLocation()
			vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
			task.wait(0.02)
			vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
		end
	end)
end

local function crosshairHit()
	local cam = Services.Camera
	local lp = Services.LocalPlayer
	if not cam or not lp then return nil end
	local char = lp.Character
	local filter = {}
	if char then table.insert(filter, char) end
	rayParams.FilterDescendantsInstances = filter

	local origin = cam.CFrame.Position
	local dir = cam.CFrame.LookVector * (TriggerBot.Settings.MaxDistance or 400)
	local result = Services.Workspace:Raycast(origin, dir, rayParams)
	if not result or not result.Instance then return nil end

	local inst = result.Instance
	local model = inst:FindFirstAncestorOfClass("Model")
	if not model then return nil end
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return nil end

	-- resolve player
	local victim = Services.Players:GetPlayerFromCharacter(model)
	if not victim or victim == lp then return nil end
	if TriggerBot.Settings.TeamCheck then
		local enemies = PlayersUtil.getEnemies({ teamCheck = true })
		local ok = false
		for _, e in ipairs(enemies) do
			if e.Player == victim then ok = true break end
		end
		if not ok then return nil end
	end

	local zone = PART_TO_ZONE[inst.Name]
	if not zone then
		-- unknown part: treat as Body if it's a BasePart on the character
		zone = "Body"
	end
	if not TriggerBot.Settings.Parts[zone] then
		return nil
	end
	return victim, zone
end

function TriggerBot.step()
	if not TriggerBot.Enabled then return end
	if not localAlive() then return end
	if TriggerBot._pending then return end
	if Services.UserInputService:GetFocusedTextBox() then return end

	local now = os.clock()
	local gap = (TriggerBot.Settings.ReactionMs or 0) / 1000
	if now - TriggerBot._lastFire < math.max(gap, 0.05) then return end

	local victim = crosshairHit()
	if not victim then return end

	TriggerBot._pending = true
	local delay = (TriggerBot.Settings.ReactionMs or 0) / 1000
	task.delay(delay, function()
		-- re-check still on target after reaction time
		if TriggerBot.Enabled and localAlive() and crosshairHit() then
			TriggerBot._lastFire = os.clock()
			click()
		end
		TriggerBot._pending = false
	end)
end

function TriggerBot.start()
	Services.RunService.Heartbeat:Connect(TriggerBot.step)
end

return TriggerBot
