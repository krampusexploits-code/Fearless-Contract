-- combat/Ragebot.lua
-- Single toggle: lock on any visible enemy, shoot, autostop for spread.

local Services = (_G.__kasbah_req("core/Services"))
local Target = (_G.__kasbah_req("combat/Target"))

local Ragebot = {
	Enabled = false,
	Settings = {
		HitPart = "Head",
		TeamCheck = false,
		MaxDistance = 800,
		FireInterval = 0.08,
		Autostop = true,
		AutostopTime = 0.12,
	},
	_lastFire = 0,
	_stopping = false,
	_hooked = false,
}

local fireRemote
local oldNamecall

local function getFire()
	if fireRemote and fireRemote.Parent then return fireRemote end
	local remotes = Services.ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then return nil end
	fireRemote = remotes:FindFirstChild("Fire")
	return fireRemote
end

local function localChar()
	return Services.LocalPlayer.Character
end

local function localAlive()
	local char = localChar()
	if not char then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum ~= nil and hum.Health > 0
end

local function isGunFire(tbl)
	return typeof(tbl) == "table"
		and tbl.weaponId ~= nil
		and typeof(tbl.aimDir) == "Vector3"
		and typeof(tbl.origin) == "Vector3"
end

local function bestVisible()
	Target.Settings.FOV = 9999
	Target.Settings.IgnoreFOV = true
	Target.Settings.HitPart = Ragebot.Settings.HitPart
	Target.Settings.VisibleCheck = true -- rage: only visible
	Target.Settings.TeamCheck = Ragebot.Settings.TeamCheck
	Target.Settings.MaxDistance = Ragebot.Settings.MaxDistance
	return Target.getBest({
		FOV = 9999,
		IgnoreFOV = true,
		HitPart = Ragebot.Settings.HitPart,
	})
end

local function autostop()
	if not Ragebot.Settings.Autostop then return end
	if Ragebot._stopping then return end
	local char = localChar()
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hrp then return end

	Ragebot._stopping = true
	local t = Ragebot.Settings.AutostopTime or 0.12
	local endAt = os.clock() + t
	local conn
	conn = Services.RunService.Heartbeat:Connect(function()
		if not Ragebot.Enabled or os.clock() > endAt then
			if conn then conn:Disconnect() end
			Ragebot._stopping = false
			return
		end
		-- kill horizontal velocity; keep Y for gravity
		local v = hrp.AssemblyLinearVelocity
		hrp.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
		if hum then
			hum.WalkSpeed = 0
		end
	end)
	-- restore walkspeed after
	task.delay(t + 0.02, function()
		if hum and hum.Parent then
			-- game will reset walkspeed from its own state; nudge default if stuck at 0
			if hum.WalkSpeed == 0 then
				hum.WalkSpeed = 16
			end
		end
		Ragebot._stopping = false
	end)
end

local function doClick()
	pcall(function()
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
		local pos = Services.UserInputService:GetMouseLocation()
		vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
		task.wait(0.03)
		vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
	end)
end

local function applyRage(payload)
	local best = bestVisible()
	if not best then return false end
	local origin = payload.origin
	local dir = best.Position - origin
	if dir.Magnitude < 0.05 then return false end
	payload.aimDir = dir.Unit
	return true
end

function Ragebot.hook()
	if Ragebot._hooked then return end
	if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then
		warn("[Ragebot] need hookmetamethod")
		return
	end
	Ragebot._hooked = true
	local newcc = newcclosure or function(f) return f end
	oldNamecall = hookmetamethod(game, "__namecall", newcc(function(self, ...)
		local method = getnamecallmethod()
		if method == "FireServer" and Ragebot.Enabled then
			local fire = getFire()
			local isFire = fire and (
				self == fire
				or (typeof(self) == "Instance" and self.Name == "Fire"
					and self.Parent and self.Parent.Name == "Remotes")
			)
			if isFire then
				local payload = ...
				if isGunFire(payload) then
					pcall(applyRage, payload)
				end
			end
		end
		return oldNamecall(self, ...)
	end))
end

function Ragebot.step()
	if not Ragebot.Enabled then return end
	if not localAlive() then return end
	if Services.UserInputService:GetFocusedTextBox() then return end

	local best = bestVisible()
	if not best then return end

	-- lock camera toward target (rage feel)
	local cam = Services.Camera
	if cam then
		local origin = cam.CFrame.Position
		cam.CFrame = CFrame.lookAt(origin, best.Position)
	end

	local now = os.clock()
	if now - Ragebot._lastFire < (Ragebot.Settings.FireInterval or 0.08) then
		return
	end

	autostop()
	Ragebot._lastFire = now
	task.spawn(doClick)
end

function Ragebot.setEnabled(v)
	Ragebot.Enabled = v and true or false
	if Ragebot.Enabled then
		Ragebot.hook()
	end
end

function Ragebot.start()
	Services.RunService.RenderStepped:Connect(function()
		Ragebot.step()
	end)
end

return Ragebot
