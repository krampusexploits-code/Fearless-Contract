-- combat/SilentAim.lua
-- Redirects Net Fire aimDir toward selected hit part.
-- Game fires via ReplicatedStorage.Remotes.Fire with { origin, aimDir, ... }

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
	},
}

local hooked = false
local oldNamecall

local function getFireRemote()
	local remotes = Services.ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then return nil end
	return remotes:FindFirstChild("Fire")
end

local function shouldRedirect(args)
	-- FireServer(table) where table has aimDir / origin
	if typeof(args[1]) ~= "table" then return false end
	local t = args[1]
	return t.aimDir ~= nil and t.origin ~= nil
end

local function applySilent(args)
	if not SilentAim.Enabled then return end
	if not Target.rollHitChance() then return end

	-- sync target settings from silent settings
	Target.Settings.FOV = SilentAim.Settings.FOV
	Target.Settings.IgnoreFOV = SilentAim.Settings.IgnoreFOV
	Target.Settings.HitPart = SilentAim.Settings.HitPart
	Target.Settings.HitChance = 100 -- already rolled

	local best = Target.getBest({
		FOV = SilentAim.Settings.FOV,
		IgnoreFOV = SilentAim.Settings.IgnoreFOV,
		HitPart = SilentAim.Settings.HitPart,
	})
	if not best then return end

	local origin = args[1].origin
	if typeof(origin) ~= "Vector3" then
		origin = Services.Camera and Services.Camera.CFrame.Position
	end
	if not origin then return end

	local dir = (best.Position - origin)
	if dir.Magnitude < 0.05 then return end
	args[1].aimDir = dir.Unit
end

function SilentAim.hook()
	if hooked then return end
	hooked = true

	-- namecall hook covers FireServer on the Fire remote
	oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
		local method = getnamecallmethod()
		local args = { ... }
		if method == "FireServer" and not checkcaller() then
			local fire = getFireRemote()
			if fire and self == fire and shouldRedirect(args) then
				applySilent(args)
				return oldNamecall(self, unpack(args))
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

-- AutoFire helper: returns whether a valid silent target exists right now
function SilentAim.hasValidTarget()
	Target.Settings.FOV = SilentAim.Settings.FOV
	Target.Settings.IgnoreFOV = SilentAim.Settings.IgnoreFOV
	Target.Settings.HitPart = SilentAim.Settings.HitPart
	return Target.getBest({
		FOV = SilentAim.Settings.FOV,
		IgnoreFOV = SilentAim.Settings.IgnoreFOV,
		HitPart = SilentAim.Settings.HitPart,
	}) ~= nil
end

return SilentAim
