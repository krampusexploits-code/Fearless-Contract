-- misc/NoSpread.lua
-- hookfunction on Spread functions (frozen-table safe)

local Services = (_G.__kasbah_req("core/Services"))

local NoSpread = {
	Enabled = false,
	_hooked = false,
}

local function hookFn(fn, nRet)
	if type(fn) ~= "function" or type(hookfunction) ~= "function" then return end
	pcall(function()
		local old
		old = hookfunction(fn, function(...)
			if NoSpread.Enabled then
				if nRet == 2 then return 0, 0 end
				return 0
			end
			return old(...)
		end)
	end)
end

local function tryPatch()
	local shared = Services.ReplicatedStorage:FindFirstChild("Shared")
	if not shared then return end
	local logic = shared:FindFirstChild("Logic")
	if not logic then return end
	local mod = logic:FindFirstChild("Spread")
	if not mod then return end
	local ok, spread = pcall(require, mod)
	if not ok or type(spread) ~= "table" then return end
	if spread.totalError then hookFn(spread.totalError, 2) end
	if spread.shotBloom then hookFn(spread.shotBloom, 2) end
	if spread.bloomAt then hookFn(spread.bloomAt, 1) end
end

function NoSpread.setEnabled(v)
	NoSpread.Enabled = v and true or false
	if NoSpread.Enabled and not NoSpread._hooked then
		NoSpread._hooked = true
		pcall(tryPatch)
	end
end

return NoSpread
