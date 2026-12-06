-- combat/AutoFire.lua
-- When Silent Aim has a valid target (respecting FOV unless IgnoreFOV),
-- simulate attack input so the game fires through its normal path.

local Services = (_G.__kasbah_req("core/Services"))
local SilentAim = (_G.__kasbah_req("combat/SilentAim"))

local AutoFire = {
	Enabled = false,
	LastShot = 0,
	MinInterval = 0.05,
}

local function tryClick()
	-- Prefer VirtualInput-style if executor provides it
	local vim = game:GetService("VirtualInputManager")
	if vim then
		-- MouseButton1 down/up at current mouse
		local pos = Services.UserInputService:GetMouseLocation()
		vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
		task.defer(function()
			vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
		end)
		return
	end
	-- fallback: mouse button press via UIS (limited)
	pcall(function()
		mouse1press()
		task.wait(0.02)
		mouse1release()
	end)
end

function AutoFire.step()
	if not AutoFire.Enabled then return end
	if not SilentAim.Enabled then return end
	if not SilentAim.Settings.AutoFire then return end

	local now = os.clock()
	if now - AutoFire.LastShot < AutoFire.MinInterval then return end

	if SilentAim.hasValidTarget() then
		AutoFire.LastShot = now
		tryClick()
	end
end

function AutoFire.start()
	Services.RunService.RenderStepped:Connect(AutoFire.step)
end

return AutoFire
