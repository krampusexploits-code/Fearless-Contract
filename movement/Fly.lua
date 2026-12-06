-- movement/Fly.lua
-- CFrame fly. Warns once before first enable (ban risk).

local Services = (_G.__kasbah_req("core/Services"))
local Character = (_G.__kasbah_req("core/Character"))

local Fly = {
	Enabled = false,
	Settings = {
		Speed = 50,
	},
	BindMode = "Toggle",
	BoundKey = Enum.KeyCode.F,
	Active = false,
	Warned = false,
}

local function isActive()
	if not Fly.Enabled then return false end
	if Fly.BindMode == "Always" then return true end
	if Fly.BindMode == "Toggle" then return Fly.Active end
	return Services.UserInputService:IsKeyDown(Fly.BoundKey)
end

function Fly.warnOnce()
	if Fly.Warned then return end
	Fly.Warned = true
	warn("[Kasbah] Fly can get you banned. Use at your own risk.")
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "Fly",
			Text = "May get you banned. Enabled at your own risk.",
			Duration = 6,
		})
	end)
end

function Fly.step(dt)
	if not isActive() then return end
	local char = Services.LocalPlayer.Character
	local root = Character.getRoot(char)
	local hum = Character.getHumanoid(char)
	if not root or not hum or hum.Health <= 0 then return end

	local cam = Services.Camera
	if not cam then return end

	local dir = Vector3.zero
	local uis = Services.UserInputService
	if uis:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
	if uis:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
	if uis:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
	if uis:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
	if uis:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.yAxis end
	if uis:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.yAxis end

	if dir.Magnitude > 0 then
		dir = dir.Unit * (Fly.Settings.Speed or 50)
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = root.CFrame + dir * dt
	else
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

function Fly.onInput(input, gp)
	if gp then return end
	if Fly.BindMode ~= "Toggle" then return end
	if input.KeyCode == Fly.BoundKey and input.UserInputState == Enum.UserInputState.Begin then
		Fly.Active = not Fly.Active
		if Fly.Active then Fly.warnOnce() end
	end
end

function Fly.setEnabled(v)
	Fly.Enabled = v and true or false
	if Fly.Enabled then Fly.warnOnce() end
	if not Fly.Enabled then Fly.Active = false end
end

function Fly.start()
	Services.RunService.Heartbeat:Connect(function(dt)
		Fly.step(dt)
	end)
	Services.UserInputService.InputBegan:Connect(Fly.onInput)
end

return Fly
