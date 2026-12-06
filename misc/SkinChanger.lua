-- misc/SkinChanger.lua
-- SkinAction Equip/Retry/Sync + force local SkinState snapshot when possible
-- so viewmodel refreshes without dying.

local Services = (_G.__kasbah_req("core/Services"))

local SkinChanger = {
	Weapons = {},
	SkinsByWeapon = {},
	Loaded = false,
}

local function getRemote(name)
	local remotes = Services.ReplicatedStorage:FindFirstChild("Remotes")
	if remotes then
		local r = remotes:FindFirstChild(name)
		if r then return r end
	end
	local shared = Services.ReplicatedStorage:FindFirstChild("Shared")
	if shared and shared:FindFirstChild("Net") then
		local ok, Net = pcall(require, shared.Net)
		if ok and Net and Net.event then
			local ok2, r = pcall(function() return Net.event(name) end)
			if ok2 then return r end
		end
	end
	return nil
end

local function loadCatalog()
	local shared = Services.ReplicatedStorage:FindFirstChild("Shared")
	if not shared then return false end
	local config = shared:FindFirstChild("Config")
	if not config then return false end

	local catalog
	for _, name in ipairs({ "SkinCatalog", "SkinsData" }) do
		local mod = config:FindFirstChild(name)
		if mod then
			local ok, c = pcall(require, mod)
			if ok and type(c) == "table" then
				if c.byWeapon then
					catalog = c
					break
				elseif c.all then
					local byWeapon = {}
					for _, skin in ipairs(c.all) do
						local w = skin.weaponId
						if w then
							byWeapon[w] = byWeapon[w] or {}
							table.insert(byWeapon[w], skin)
						end
					end
					catalog = { all = c.all, byWeapon = byWeapon }
					break
				end
			end
		end
	end
	if not catalog or not catalog.byWeapon then return false end

	local weapons = {}
	for weaponId, list in pairs(catalog.byWeapon) do
		table.insert(weapons, weaponId)
		local skins = {}
		for _, s in ipairs(list) do
			table.insert(skins, {
				id = s.id,
				name = s.displayName or tostring(s.id),
			})
		end
		table.sort(skins, function(a, b) return a.name < b.name end)
		SkinChanger.SkinsByWeapon[weaponId] = skins
	end
	table.sort(weapons)
	SkinChanger.Weapons = weapons
	SkinChanger.Loaded = #weapons > 0
	return SkinChanger.Loaded
end

function SkinChanger.ensure()
	if SkinChanger.Loaded then return true end
	return loadCatalog()
end

function SkinChanger.skinNames(weaponId)
	SkinChanger.ensure()
	local list = SkinChanger.SkinsByWeapon[weaponId] or {}
	local names = {}
	for _, s in ipairs(list) do table.insert(names, s.name) end
	return names, list
end

local function tryForceLocalSkinState(weaponId, skinId)
	-- SkinState.changed:Connect(refreshViewmodel) — if we can write the
	-- internal snapshot and fire changed, the gun updates client-side.
	local shared = Services.ReplicatedStorage:FindFirstChild("Shared")
	-- SkinState lives under client Controllers, not Shared — find via getloadedmodules
	local skinStateMod
	for _, m in ipairs(getloadedmodules and getloadedmodules() or {}) do
		if m.Name == "SkinState" then
			skinStateMod = m
			break
		end
	end
	if not skinStateMod then return false end
	local ok, api = pcall(require, skinStateMod)
	if not ok or type(api) ~= "table" or not api.get then return false end

	local snap = api.get()
	if type(snap) ~= "table" then
		snap = { equipped = {}, chromas = {}, loaded = true, saving = false }
	end
	snap.equipped = type(snap.equipped) == "table" and snap.equipped or {}
	snap.equipped[weaponId] = skinId
	snap.loaded = true

	-- try upvalues on get/subscribe to replace internal u1 and fire changed
	if debug and debug.getupvalue then
		for i = 1, 12 do
			local name, val = debug.getupvalue(api.get, i)
			if type(val) == "table" and val.equipped then
				val.equipped[weaponId] = skinId
				val.loaded = true
				pcall(debug.setupvalue, api.get, i, val)
			end
		end
		if api.changed and api.changed.Fire then
			pcall(function()
				api.changed:Fire(api.get())
			end)
		end
		-- also poke subscribe upvalues for the Signal
		for i = 1, 12 do
			local name, val = debug.getupvalue(api.subscribe, i)
			if type(val) == "table" and val.Fire then
				pcall(function()
					val:Fire(api.get())
				end)
			end
		end
	end
	return true
end

local function refreshSlots()
	local eq = getRemote("EquipSlot")
	if not eq then return end
	for _, slot in ipairs({ 1, 2, 1 }) do
		pcall(function()
			eq:FireServer({ slot = slot })
		end)
		task.wait(0.06)
	end
end

function SkinChanger.equip(weaponId, skinId)
	if not weaponId or not skinId then return end
	local remote = getRemote("SkinAction")
	if not remote then
		warn("[SkinChanger] SkinAction missing")
		return
	end

	-- same order as SkinInventory
	pcall(function() remote:FireServer("Equip", weaponId, skinId) end)
	task.wait(0.05)
	pcall(function() remote:FireServer("Retry", weaponId, skinId) end)
	task.wait(0.05)
	pcall(function() remote:FireServer("Sync") end)

	-- client-side force for immediate viewmodel
	task.spawn(function()
		task.wait(0.1)
		tryForceLocalSkinState(weaponId, skinId)
		task.wait(0.15)
		refreshSlots()
		task.wait(0.2)
		tryForceLocalSkinState(weaponId, skinId)
	end)
end

function SkinChanger.equipByName(weaponId, skinName)
	local _, list = SkinChanger.skinNames(weaponId)
	for _, s in ipairs(list) do
		if s.name == skinName then
			SkinChanger.equip(weaponId, s.id)
			return true
		end
	end
	return false
end

return SkinChanger
