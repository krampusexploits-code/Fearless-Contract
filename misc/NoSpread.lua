-- misc/NoSpread.lua
-- Zeroes client Spread.totalError / shotBloom when enabled.
-- Server may still apply its own cone; this removes local prediction error.

local Services = (_G.__kasbah_req("core/Services"))

local NoSpread = {
	Enabled = false,
	_hooked = false,
}

local function tryPatch()
	local shared = Services.ReplicatedStorage:FindFirstChild("Shared")
	if not shared then return end
	local logic = shared:FindFirstChild("Logic")
	if not logic then return end
	local mod = logic:FindFirstChild("Spread")
	if not mod then return end
	local ok, spread = pcall(require, mod)
	if not ok or type(spread) ~= "table" then return end

	if spread.totalError then
		local old = spread.totalError
		spread.totalError = function(...)
			if NoSpread.Enabled then
				return 0, 0
			end
			return old(...)
		end
	end
	if spread.shotBloom then
		local old = spread.shotBloom
		spread.shotBloom = function(...)
			if NoSpread.Enabled then
				return 0, 0
			end
			return old(...)
		end
	end
	if spread.bloomAt then
		local old = spread.bloomAt
		spread.bloomAt = function(...)
			if NoSpread.Enabled then
				return 0
			end
			return old(...)
		end
	end
end

function NoSpread.setEnabled(v)
	NoSpread.Enabled = v and true or false
	if NoSpread.Enabled and not NoSpread._hooked then
		NoSpread._hooked = true
		pcall(tryPatch)
	end
end

return NoSpread
