-- misc/NoRecoil.lua
-- Attempts to neutralise client camera recoil / Recoil.offset usage.
-- Server still validates; this only cleans local view and prediction bias.

local Services = (_G.__kasbah_req("core/Services"))

local NoRecoil = {
	Enabled = false,
	_hooked = false,
}

local function tryPatchModule()
	-- Path used by the game: ReplicatedStorage.Shared.Logic.Recoil
	local shared = Services.ReplicatedStorage:FindFirstChild("Shared")
	if not shared then return end
	local logic = shared:FindFirstChild("Logic")
	if not logic then return end
	local mod = logic:FindFirstChild("Recoil")
	if not mod then return end
	local ok, recoil = pcall(require, mod)
	if not ok or type(recoil) ~= "table" then return end

	if recoil.offset then
		local old = recoil.offset
		recoil.offset = function(...)
			if NoRecoil.Enabled then
				return 0, 0
			end
			return old(...)
		end
	end
end

local function tryPatchCameraRecoil()
	local shared = Services.ReplicatedStorage:FindFirstChild("Shared")
	if not shared then return end
	local logic = shared:FindFirstChild("Logic")
	if not logic then return end
	local mod = logic:FindFirstChild("CameraRecoil")
	if not mod then return end
	local ok, camRecoil = pcall(require, mod)
	if not ok or type(camRecoil) ~= "table" then return end

	if camRecoil.kick then
		local old = camRecoil.kick
		camRecoil.kick = function(...)
			if NoRecoil.Enabled then
				return {
					state = {},
					pattern = {},
					tuning = {},
					seed = 0,
					aimed = false,
					pitchPop = 0,
					yawPop = 0,
				}
			end
			return old(...)
		end
	end
	if camRecoil.offsetAt then
		local old = camRecoil.offsetAt
		camRecoil.offsetAt = function(...)
			if NoRecoil.Enabled then
				return 0, 0
			end
			return old(...)
		end
	end
end

function NoRecoil.setEnabled(v)
	NoRecoil.Enabled = v and true or false
	if NoRecoil.Enabled and not NoRecoil._hooked then
		NoRecoil._hooked = true
		pcall(tryPatchModule)
		pcall(tryPatchCameraRecoil)
	end
end

return NoRecoil
