-- misc/NoRecoil.lua
-- hookfunction on the function objects (works even if module table is frozen)

local Services = (_G.__kasbah_req("core/Services"))

local NoRecoil = {
	Enabled = false,
	_hooked = false,
}

local function hookFn(fn, zeroArgs)
	if type(fn) ~= "function" or type(hookfunction) ~= "function" then return false end
	local ok = pcall(function()
		local old
		old = hookfunction(fn, function(...)
			if NoRecoil.Enabled then
				if zeroArgs == 2 then return 0, 0 end
				if zeroArgs == 1 then return 0 end
				return {
					state = {}, pattern = {}, tuning = {},
					seed = 0, aimed = false, pitchPop = 0, yawPop = 0,
				}
			end
			return old(...)
		end)
	end)
	return ok
end

local function tryPatch()
	local shared = Services.ReplicatedStorage:FindFirstChild("Shared")
	if not shared then return end
	local logic = shared:FindFirstChild("Logic")
	if not logic then return end

	for _, name in ipairs({ "Recoil", "CameraRecoil" }) do
		local mod = logic:FindFirstChild(name)
		if mod then
			local ok, api = pcall(require, mod)
			if ok and type(api) == "table" then
				if api.offset then hookFn(api.offset, 2) end
				if api.offsetAt then hookFn(api.offsetAt, 2) end
				if api.kick then hookFn(api.kick, 0) end
			end
		end
	end
end

function NoRecoil.setEnabled(v)
	NoRecoil.Enabled = v and true or false
	if NoRecoil.Enabled and not NoRecoil._hooked then
		NoRecoil._hooked = true
		pcall(tryPatch)
	end
end

return NoRecoil
