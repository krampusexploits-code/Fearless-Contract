-- movement/Speed.lua
-- CFrame-based speed (keybind: Toggle / Always / Hold)

local Services = (_G.__kasbah_req("core/Services"))
local Character = (_G.__kasbah_req("core/Character"))

local Speed = {
	Enabled = false,
	Settings = {
		Multiplier = 2.0,
	},
	BindMode = "Toggle",
	BoundKey = Enum.KeyCode.V,
	Active = false,
}

local function isActive()
	if not Speed.Enabled then return false end
	local mode = Speed.BindMode
	if mode == "Always" then return true end
	if mode == "Toggle" then return Speed.Active end
	local key = Speed.BoundKey
	if typeof(key) == "EnumItem" and key.EnumType == Enum.KeyCode then
		return Services.UserInputService:IsKeyDown(key)
	end
	return false
end

function Speed.step(dt)
	if not isActive() then return end
	local char = Services.LocalPlayer.Character
	local root = Character.getRoot(char)
	local hum = Character.getHumanoid(char)
	if not root or not hum or hum.Health <= 0 then return end

	local move = hum.MoveDirection
	if move.Magnitude < 0.05 then return end

	local mult = math.clamp(Speed.Settings.Multiplier or 1, 1, 10)
	-- CFrame displacement along move vector
	local delta = move.Unit * (16 * (mult - 1)) * dt
	root.CFrame = root.CFrame + Vector3.new(delta.X, 0, delta.Z)
end

function Speed.onInput(input, gp)
	if gp then return end
	if Speed.BindMode ~= "Toggle" then return end
	if input.KeyCode == Speed.BoundKey and input.UserInputState == Enum.UserInputState.Begin then
		Speed.Active = not Speed.Active
	end
end

function Speed.start()
	Services.RunService.Heartbeat:Connect(function(dt)
		Speed.step(dt)
	end)
	Services.UserInputService.InputBegan:Connect(Speed.onInput)
end

return Speed
