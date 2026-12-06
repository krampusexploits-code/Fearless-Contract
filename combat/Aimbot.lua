-- combat/Aimbot.lua
-- Camera smoothing toward selected hit part (hold default: RightMouse)
-- Skips when local character is dead or missing (loading / restart).

local Services = (_G.__kasbah_req("core/Services"))
local Target = (_G.__kasbah_req("combat/Target"))

local Aimbot = {
	Enabled = false,
	Settings = {
		FOV = 150,
		ShowFOV = true,
		FOVColor = Color3.fromRGB(80, 180, 255),
		HitPart = "Head",
		Smoothing = 0.25,
		TeamCheck = true,
		VisibleCheck = false,
	},
	BindMode = "Hold",
	BoundKey = Enum.UserInputType.MouseButton2,
	Active = false,
}

local function localAlive()
	local char = Services.LocalPlayer.Character
	if not char then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum ~= nil and hum.Health > 0
end

local function isBindDown()
	local mode = Aimbot.BindMode
	if mode == "Always" then return true end
	if mode == "Toggle" then return Aimbot.Active end
	local key = Aimbot.BoundKey
	if typeof(key) == "EnumItem" and key.EnumType == Enum.UserInputType then
		return Services.UserInputService:IsMouseButtonPressed(key)
	end
	if typeof(key) == "EnumItem" and key.EnumType == Enum.KeyCode then
		return Services.UserInputService:IsKeyDown(key)
	end
	return false
end

function Aimbot.step(dt)
	if not Aimbot.Enabled then return end
	if not localAlive() then return end
	if not isBindDown() then return end

	local cam = Services.Camera
	if not cam then return end

	Target.Settings.FOV = Aimbot.Settings.FOV
	Target.Settings.IgnoreFOV = false
	Target.Settings.HitPart = Aimbot.Settings.HitPart
	Target.Settings.TeamCheck = Aimbot.Settings.TeamCheck
	Target.Settings.VisibleCheck = Aimbot.Settings.VisibleCheck

	local best = Target.getBest({
		FOV = Aimbot.Settings.FOV,
		IgnoreFOV = false,
		HitPart = Aimbot.Settings.HitPart,
	})
	if not best then return end

	local origin = cam.CFrame.Position
	local targetCF = CFrame.lookAt(origin, best.Position)
	local smooth = math.clamp(Aimbot.Settings.Smoothing or 0.25, 0, 0.95)
	if smooth <= 0.001 then
		cam.CFrame = targetCF
	else
		local alpha = 1 - math.pow(smooth, math.max(dt, 0.001) * 60)
		cam.CFrame = cam.CFrame:Lerp(targetCF, alpha)
	end
end

function Aimbot.onInput(input, gp)
	if gp then return end
	if Aimbot.BindMode ~= "Toggle" then return end
	local key = Aimbot.BoundKey
	if input.UserInputType == key or input.KeyCode == key then
		if input.UserInputState == Enum.UserInputState.Begin then
			Aimbot.Active = not Aimbot.Active
		end
	end
end

function Aimbot.start()
	Services.RunService.RenderStepped:Connect(function(dt)
		Aimbot.step(dt)
	end)
	Services.UserInputService.InputBegan:Connect(Aimbot.onInput)
end

return Aimbot
