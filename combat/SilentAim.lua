-- combat/SilentAim.lua
-- Redirects Remotes.Fire aimDir toward target.
-- Mutates the payload table in-place (same reference the game passed)
-- so the server still receives a valid Fire call.
-- VisibleCheck defaults OFF so walls don't zero your fire rate.

local Services = (_G.__kasbah_req("core/Services"))
local Target = (_G.__kasbah_req("combat/Target"))

local SilentAim = {
	Enabled = false,
	Settings = {
		FOV = 120,
		ShowFOV = true,
		FOVColor = Color3.fromRGB(255, 80, 80),
		HitPart = "Head",
		HitChance = 100,
		IgnoreFOV = false,
		AutoFire = false,
		VisibleCheck = false, -- default off per request
		RecoilComp = 0, -- degrees pitch bias toward ground
	},
}

local hooked = false
local oldNamecall
local fireRemote

local function resolveFireRemote()
	if fireRemote and fireRemote.Parent then
		return fireRemote
	end
	local remotes = Services.ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then return nil end
	fireRemote = remotes:FindFirstChild("Fire")
	return fireRemote
end

local function isFirePayload(tbl)
	if typeof(tbl) ~= "table" then return false end
	-- real gun Fire always has weaponId; Melee does not
	return tbl.weaponId ~= nil
		and typeof(tbl.aimDir) == "Vector3"
		and typeof(tbl.origin) == "Vector3"
end

local function applySilent(payload)
	if not SilentAim.Enabled then return end
	if not Target.rollHitChance() then return end

	Target.Settings.FOV = SilentAim.Settings.FOV
	Target.Settings.IgnoreFOV = SilentAim.Settings.IgnoreFOV
	Target.Settings.HitPart = SilentAim.Settings.HitPart
	Target.Settings.VisibleCheck = SilentAim.Settings.VisibleCheck
	Target.Settings.HitChance = 100

	local best = Target.getBest({
		FOV = SilentAim.Settings.FOV,
		IgnoreFOV = SilentAim.Settings.IgnoreFOV,
		HitPart = SilentAim.Settings.HitPart,
	})
	if not best then return end

	local origin = payload.origin
	local aimPos = best.Position
	-- Recoil compensation: bias aim point downward so server-applied
	-- vertical climb still lands near the target.
	local comp = SilentAim.Settings.RecoilComp or 0
	if comp > 0 then
		local dist = (aimPos - origin).Magnitude
		aimPos = aimPos - Vector3.new(0, math.rad(comp) * dist, 0)
	end
	local dir = aimPos - origin
	local mag = dir.Magnitude
	if mag < 0.05 then return end

	-- Replace aimDir in-place on the same table the game constructed.
	-- Centering the shot axis on the target is the only reliable way
	-- to counter server-side spread (mean of the cone sits on target).
	payload.aimDir = dir.Unit
end

function SilentAim.hook()
	if hooked then return end
	if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then
		warn("[SilentAim] executor missing hookmetamethod")
		return
	end
	hooked = true

	local newcc = newcclosure or function(f) return f end

	oldNamecall = hookmetamethod(game, "__namecall", newcc(function(self, ...)
		local method = getnamecallmethod()
		if method == "FireServer" and SilentAim.Enabled then
			local fire = resolveFireRemote()
			if fire and rawequal(self, fire) then
				local a1 = ...
				if isFirePayload(a1) then
					-- mutate the same table reference the game built
					pcall(applySilent, a1)
				end
			end
		end
		return oldNamecall(self, ...)
	end))
end

function SilentAim.setEnabled(v)
	SilentAim.Enabled = v and true or false
	if SilentAim.Enabled then
		SilentAim.hook()
	end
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

	return Target.getBest({
		FOV = SilentAim.Settings.FOV,
		IgnoreFOV = SilentAim.Settings.IgnoreFOV,
		HitPart = SilentAim.Settings.HitPart,
	}) ~= nil
end

return SilentAim
