-- misc/NoSpread.lua
-- Soft wrap of Spread API. Safe on frozen modules.

local Services = (_G.__kasbah_req("core/Services"))

local NoSpread = {
	Enabled = false,
	_hooked = false,
}

local function softWrap(tbl, key, zeroRet)
	if type(tbl) ~= "table" then return end
	local old = rawget(tbl, key) or tbl[key]
	if type(old) ~= "function" then return end
	pcall(function()
		tbl[key] = function(...)
			if NoSpread.Enabled then
				return table.unpack(zeroRet)
			end
			return old(...)
		end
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
	softWrap(spread, "totalError", { 0, 0 })
	softWrap(spread, "shotBloom", { 0, 0 })
	softWrap(spread, "bloomAt", { 0 })
end

function NoSpread.setEnabled(v)
	NoSpread.Enabled = v and true or false
	if NoSpread.Enabled and not NoSpread._hooked then
		NoSpread._hooked = true
		pcall(tryPatch)
	end
end

return NoSpread
