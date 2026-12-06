-- combat/SilentAim.lua
-- Prefer hookfunction on Remotes.Fire.FireServer (isolated to that remote).
-- Falls back to namecall only if hookfunction is missing.
-- When disabled or no target, zero mutation — passthrough only.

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
		VisibleCheck = false,
		RecoilComp = 0,
	},
}

local hooked = false

local function isFirePayload(tbl)
	if typeof(tbl) ~= "table" then return false end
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
	if not best then return end -- critical: leave payload alone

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

local function getFireRemote()
	local remotes = Services.ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then return nil end
	return remotes:FindFirstChild("Fire")
end

function SilentAim.hook()
	if hooked then return end

	local remote = getFireRemote()
	if not remote then
		-- retry shortly; remotes may not exist at inject time
		task.delay(1, function()
			if not hooked then SilentAim.hook() end
		end)
		return
	end

	-- Preferred: hook only this remote's FireServer
	if type(hookfunction) == "function" then
		local ok, err = pcall(function()
			local old
			old = hookfunction(remote.FireServer, function(self, payload, ...)
				if SilentAim.Enabled and isFirePayload(payload) then
					pcall(applySilent, payload)
				end
				return old(self, payload, ...)
			end)
		end)
		if ok then
			hooked = true
			return
		end
		warn("[SilentAim] hookfunction failed:", err)
	end

	-- Fallback: namecall, still gated hard
	if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
		local newcc = newcclosure or function(f) return f end
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", newcc(function(self, ...)
			if SilentAim.Enabled and getnamecallmethod() == "FireServer" then
				local fire = getFireRemote()
				if fire and self == fire then
					local payload = ...
					if isFirePayload(payload) then
						pcall(applySilent, payload)
					end
				end
			end
			return oldNamecall(self, ...)
		end))
		hooked = true
		return
	end

	warn("[SilentAim] no hookfunction/hookmetamethod — silent aim unavailable")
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
