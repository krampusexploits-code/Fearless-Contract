-- misc/NoRecoil.lua
-- Soft wrap of Recoil/CameraRecoil. Never mutates frozen tables; no-ops if require fails.

local Services = (_G.__kasbah_req("core/Services"))

local NoRecoil = {
	Enabled = false,
	_hooked = false,
}

local function softWrap(tbl, key)
	if type(tbl) ~= "table" then return end
	local old = rawget(tbl, key) or tbl[key]
	if type(old) ~= "function" then return end
	-- if table is frozen, assignment will error — pcall it
	local ok = pcall(function()
		tbl[key] = function(...)
			if NoRecoil.Enabled then
				if key == "offset" or key == "offsetAt" then
					return 0, 0
				end
				-- kick: return inert table
				return {
					state = {}, pattern = {}, tuning = {},
					seed = 0, aimed = false, pitchPop = 0, yawPop = 0,
				}
			end
			return old(...)
		end
	end)
	if not ok then
		warn("[NoRecoil] could not wrap", key, "(module may be frozen)")
	end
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
				softWrap(api, "offset")
				softWrap(api, "offsetAt")
				softWrap(api, "kick")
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
