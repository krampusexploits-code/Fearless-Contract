-- combat/SilentAim.lua
-- Redirects ONLY Remotes.Fire aimDir. Does not touch Melee/Equip/other remotes.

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
local fireRemote -- cached

local function resolveFireRemote()
	if fireRemote and fireRemote.Parent then
		return fireRemote
	end
	local remotes = Services.ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then return nil end
	fireRemote = remotes:FindFirstChild("Fire")
	return fireRemote
end

local function isFirePayload(args)
	-- Game Fire payload always has weaponId + origin + aimDir + shotTime
	if typeof(args[1]) ~= "table" then return false end
	local t = args[1]
	return t.weaponId ~= nil and typeof(t.aimDir) == "Vector3" and typeof(t.origin) == "Vector3"
end

local function applySilent(args)
	if not SilentAim.Enabled then return end
	if not Target.rollHitChance() then return end

	Target.Settings.FOV = SilentAim.Settings.FOV
	Target.Settings.IgnoreFOV = SilentAim.Settings.IgnoreFOV
	Target.Settings.HitPart = SilentAim.Settings.HitPart
	Target.Settings.HitChance = 100

	local best = Target.getBest({
		FOV = SilentAim.Settings.FOV,
		IgnoreFOV = SilentAim.Settings.IgnoreFOV,
		HitPart = SilentAim.Settings.HitPart,
	})
	if not best then return end

	local origin = args[1].origin
	local dir = best.Position - origin
	if dir.Magnitude < 0.05 then return end
	args[1].aimDir = dir.Unit
end

function SilentAim.hook()
	if hooked then return end
	if not hookmetamethod or not getnamecallmethod then
		warn("[SilentAim] executor missing hookmetamethod — silent aim disabled")
		return
	end
	hooked = true

	oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
		local method = getnamecallmethod()
		if method == "FireServer" then
			-- only intercept the exact Fire remote, never others
			local fire = resolveFireRemote()
			if fire and self == fire then
				local args = { ... }
				if isFirePayload(args) and SilentAim.Enabled then
					local ok, err = pcall(applySilent, args)
					if not ok then
						warn("[SilentAim] apply error:", err)
					end
					return oldNamecall(self, unpack(args))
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
	-- never report a target if local character is dead / loading
	local char = Services.LocalPlayer.Character
	if not char then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end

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
