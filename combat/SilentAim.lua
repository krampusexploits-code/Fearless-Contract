-- combat/SilentAim.lua
-- Potassium-friendly: namecall gated to Remotes.Fire only.
-- TeamCheck off by default so targets actually resolve in this title.

local Services = (_G.__kasbah_req("core/Services"))
local Target = (_G.__kasbah_req("combat/Target"))

local SilentAim = {
	Enabled = false,
	Settings = {
		FOV = 180,
		ShowFOV = true,
		FOVColor = Color3.fromRGB(255, 80, 80),
		HitPart = "Head",
		HitChance = 100,
		IgnoreFOV = false,
		AutoFire = false,
		VisibleCheck = false,
		RecoilComp = 0,
		TeamCheck = false,
	},
}

local hooked = false
local fireRemote

local function getFire()
	if fireRemote and fireRemote.Parent then return fireRemote end
	local remotes = Services.ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then return nil end
	fireRemote = remotes:FindFirstChild("Fire")
	return fireRemote
end

local function isGunFire(tbl)
	return typeof(tbl) == "table"
		and tbl.weaponId ~= nil
		and typeof(tbl.aimDir) == "Vector3"
		and typeof(tbl.origin) == "Vector3"
end

local function apply(payload)
	Target.Settings.FOV = SilentAim.Settings.FOV
	Target.Settings.IgnoreFOV = SilentAim.Settings.IgnoreFOV
	Target.Settings.HitPart = SilentAim.Settings.HitPart
	Target.Settings.VisibleCheck = SilentAim.Settings.VisibleCheck
	Target.Settings.TeamCheck = SilentAim.Settings.TeamCheck
	Target.Settings.HitChance = 100

	if not Target.rollHitChance() then return end

	local best = Target.getBest({
		FOV = SilentAim.Settings.FOV,
		IgnoreFOV = SilentAim.Settings.IgnoreFOV,
		HitPart = SilentAim.Settings.HitPart,
	})
	if not best then return end

	local origin = payload.origin
	local aimPos = best.Position
	local comp = SilentAim.Settings.RecoilComp or 0
	if comp > 0 then
		local dist = (aimPos - origin).Magnitude
		aimPos = aimPos - Vector3.new(0, math.rad(comp) * dist, 0)
	end
	local dir = aimPos - origin
	if dir.Magnitude < 0.05 then return end
	payload.aimDir = dir.Unit
end

function SilentAim.hook()
	if hooked then return end
	if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then
		warn("[SilentAim] need hookmetamethod")
		return
	end
	hooked = true
	local newcc = newcclosure or function(f) return f end
	local old
	old = hookmetamethod(game, "__namecall", newcc(function(self, ...)
		local method = getnamecallmethod()
		if method == "FireServer" and SilentAim.Enabled then
			local fire = getFire()
			-- compare by name+parent too (proxy instances)
			local isFire = fire and (self == fire or (typeof(self) == "Instance" and self.Name == "Fire" and self.Parent and self.Parent.Name == "Remotes"))
			if isFire then
				local payload = ...
				if isGunFire(payload) then
					pcall(apply, payload)
				end
			end
		end
		return old(self, ...)
	end))
end

function SilentAim.setEnabled(v)
	SilentAim.Enabled = v and true or false
	if SilentAim.Enabled then SilentAim.hook() end
end

function SilentAim.hasValidTarget()
	local char = Services.LocalPlayer.Character
	if not char then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	Target.Settings.FOV = SilentAim.Settings.FOV
	Target.Settings.IgnoreFOV = SilentAim.Settings.IgnoreFOV
	Target.Settings.HitPart = SilentAim.Settings.HitPart
	Target.Settings.VisibleCheck = SilentAim.Settings.VisibleCheck
	Target.Settings.TeamCheck = SilentAim.Settings.TeamCheck
	return Target.getBest({
		FOV = SilentAim.Settings.FOV,
		IgnoreFOV = SilentAim.Settings.IgnoreFOV,
		HitPart = SilentAim.Settings.HitPart,
	}) ~= nil
end

return SilentAim
