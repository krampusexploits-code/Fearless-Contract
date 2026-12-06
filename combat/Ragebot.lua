-- combat/Ragebot.lua
-- No remote hooks (those break this game's gun path).
-- Visible target -> camera lock + emulate MB1 + force autostop.

local Services = (_G.__kasbah_req("core/Services"))
local Target = (_G.__kasbah_req("combat/Target"))

local Ragebot = {
	Enabled = false,
	Settings = {
		HitPart = "Head",
		TeamCheck = false,
		MaxDistance = 800,
		FireInterval = 0.1,
		Autostop = true,
	},
	_lastFire = 0,
	_savedWalk = nil,
	_stopUntil = 0,
}

local function localChar()
	return Services.LocalPlayer.Character
end

local function localAlive()
	local char = localChar()
	if not char then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum ~= nil and hum.Health > 0
end

local function bestVisible()
	Target.Settings.FOV = 9999
	Target.Settings.IgnoreFOV = true
	Target.Settings.HitPart = Ragebot.Settings.HitPart
	Target.Settings.VisibleCheck = true
	Target.Settings.TeamCheck = Ragebot.Settings.TeamCheck
	Target.Settings.MaxDistance = Ragebot.Settings.MaxDistance
	return Target.getBest({
		FOV = 9999,
		IgnoreFOV = true,
		HitPart = Ragebot.Settings.HitPart,
	})
end

local function emulateMB1()
	-- hardware-style click; no FireServer touch
	pcall(function()
		if type(mouse1click) == "function" then
			mouse1click()
			return
		end
	end)
	pcall(function()
		if type(mouse1press) == "function" and type(mouse1release) == "function" then
			mouse1press()
			task.wait(0.035)
			mouse1release()
			return
		end
	end)
	pcall(function()
		local vim = game:GetService("VirtualInputManager")
		local pos = Services.UserInputService:GetMouseLocation()
		vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, nil, 0)
		task.wait(0.035)
		vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, nil, 0)
	end)
end

local function forceStop()
	local char = localChar()
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hrp then
		local v = hrp.AssemblyLinearVelocity
		hrp.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
		-- also kill shift-vector on assembly
		pcall(function()
			hrp.AssemblyAngularVelocity = Vector3.zero
		end)
	end
	if hum then
		if Ragebot._savedWalk == nil and hum.WalkSpeed > 0 then
			Ragebot._savedWalk = hum.WalkSpeed
		end
		hum.WalkSpeed = 0
		-- cancel move direction if exposed
		pcall(function()
			hum:Move(Vector3.zero, false)
		end)
	end
end

local function restoreMove()
	local char = localChar()
	if not char then
		Ragebot._savedWalk = nil
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and Ragebot._savedWalk then
		hum.WalkSpeed = Ragebot._savedWalk
	end
	Ragebot._savedWalk = nil
end

function Ragebot.step(dt)
	if not Ragebot.Enabled then
		if Ragebot._savedWalk then restoreMove() end
		return
	end
	if not localAlive() then
		if Ragebot._savedWalk then restoreMove() end
		return
	end
	if Services.UserInputService:GetFocusedTextBox() then return end

	local best = bestVisible()
	if not best then
		if Ragebot._savedWalk then restoreMove() end
		return
	end

	-- camera lock onto hit part
	local cam = Services.Camera
	if cam then
		local origin = cam.CFrame.Position
		cam.CFrame = CFrame.lookAt(origin, best.Position)
	end

	-- autostop every frame while we have a target
	if Ragebot.Settings.Autostop then
		forceStop()
		Ragebot._stopUntil = os.clock() + 0.15
	end

	local now = os.clock()
	if now - Ragebot._lastFire < (Ragebot.Settings.FireInterval or 0.1) then
		return
	end
	Ragebot._lastFire = now
	task.spawn(emulateMB1)
end

function Ragebot.setEnabled(v)
	Ragebot.Enabled = v and true or false
	if not Ragebot.Enabled then
		restoreMove()
	end
end

function Ragebot.start()
	-- Heartbeat for autostop (physics); RenderStepped for camera + click timing
	Services.RunService.RenderStepped:Connect(function(dt)
		Ragebot.step(dt)
	end)
	Services.RunService.Heartbeat:Connect(function()
		if not Ragebot.Enabled or not Ragebot.Settings.Autostop then return end
		if os.clock() <= (Ragebot._stopUntil or 0) then
			forceStop()
		end
	end)
end

return Ragebot
