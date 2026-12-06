-- combat/AutoFire.lua
-- Only fires when Silent Aim is on, AutoFire toggle is on, and a valid
-- living target exists. Uses a longer interval and never holds M1 down.

local Services = (_G.__kasbah_req("core/Services"))
local SilentAim = (_G.__kasbah_req("combat/SilentAim"))

local AutoFire = {
	Enabled = false,
	LastShot = 0,
	MinInterval = 0.12, -- was 0.05 — too aggressive, caused weapon spam
	Busy = false,
}

local function localAlive()
	local char = Services.LocalPlayer.Character
	if not char then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum ~= nil and hum.Health > 0
end

local function tryClick()
	if AutoFire.Busy then return end
	AutoFire.Busy = true

	local ok, err = pcall(function()
		-- Prefer executor mouse helpers if present (cleaner than VIM)
		if mouse1click then
			mouse1click()
			return
		end
		if mouse1press and mouse1release then
			mouse1press()
			task.wait(0.03)
			mouse1release()
			return
		end
		local vim = game:GetService("VirtualInputManager")
		if vim then
			local pos = Services.UserInputService:GetMouseLocation()
			vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
			task.wait(0.03)
			vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
		end
	end)
	if not ok then
		warn("[AutoFire] click error:", err)
	end
	AutoFire.Busy = false
end

function AutoFire.step()
	if not AutoFire.Enabled then return end
	if not SilentAim.Enabled then return end
	if not SilentAim.Settings.AutoFire then return end
	if not localAlive() then return end
	-- don't click while menu has the cursor unlocked / typing
	if Services.UserInputService:GetFocusedTextBox() then return end

	local now = os.clock()
	if now - AutoFire.LastShot < AutoFire.MinInterval then return end
	if AutoFire.Busy then return end

	if SilentAim.hasValidTarget() then
		AutoFire.LastShot = now
		task.spawn(tryClick)
	end
end

function AutoFire.start()
	Services.RunService.Heartbeat:Connect(AutoFire.step) -- Heartbeat, not RenderStepped
end

return AutoFire
