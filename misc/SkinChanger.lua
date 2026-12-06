-- misc/SkinChanger.lua
-- Uses SkinAction "Equip" / "Retry" like SkinInventory.
-- After equip, re-sends EquipSlot for the current slot so viewmodel refreshes
-- without dying.

local Services = (_G.__kasbah_req("core/Services"))

local SkinChanger = {
	Weapons = {},
	SkinsByWeapon = {}, -- weaponId -> { {id, name}, ... }
	Loaded = false,
}

local function netEvent(name)
	local remotes = Services.ReplicatedStorage:FindFirstChild("Remotes")
	if remotes then
		local r = remotes:FindFirstChild(name)
		if r then return r end
	end
	-- fallback Shared.Net
	local shared = Services.ReplicatedStorage:FindFirstChild("Shared")
	if shared then
		local ok, Net = pcall(require, shared:FindFirstChild("Net"))
		if ok and Net and Net.event then
			return Net.event(name)
		end
	end
	return nil
end

local function loadCatalog()
	local shared = Services.ReplicatedStorage:FindFirstChild("Shared")
	if not shared then return false end
	local config = shared:FindFirstChild("Config")
	if not config then return false end

	local catMod = config:FindFirstChild("SkinCatalog")
	local dataMod = config:FindFirstChild("SkinsData")
	local catalog
	if catMod then
		local ok, c = pcall(require, catMod)
		if ok then catalog = c end
	end
	if not catalog and dataMod then
		local ok, d = pcall(require, dataMod)
		if ok and d and d.all then
			catalog = { all = d.all, byWeapon = {} }
			for _, skin in ipairs(d.all) do
				local w = skin.weaponId
				catalog.byWeapon[w] = catalog.byWeapon[w] or {}
				table.insert(catalog.byWeapon[w], skin)
			end
		end
	end
	if not catalog then return false end

	local byW = catalog.byWeapon or {}
	local weapons = {}
	for weaponId, list in pairs(byW) do
		table.insert(weapons, weaponId)
		local skins = {}
		for _, s in ipairs(list) do
			table.insert(skins, {
				id = s.id,
				name = s.displayName or s.id,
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
	for _, s in ipairs(list) do
		table.insert(names, s.name)
	end
	return names, list
end

function SkinChanger.equip(weaponId, skinId)
	if not weaponId or not skinId then return end
	local remote = netEvent("SkinAction")
	if not remote then
		warn("[SkinChanger] SkinAction remote missing")
		return
	end
	-- match SkinInventory: Equip if loaded else Retry
	remote:FireServer("Equip", weaponId, skinId)
	-- second attempt Retry for unloaded state
	task.delay(0.15, function()
		pcall(function()
			remote:FireServer("Retry", weaponId, skinId)
		end)
	end)
	-- refresh viewmodel: re-equip current slots 1 and 2 (primary/sidearm)
	task.delay(0.35, function()
		local eq = netEvent("EquipSlot")
		if not eq then return end
		-- re-fire whatever slot is likely active; cycle 1 then restore
		-- PRIMARY=1 SIDEARM=2 — fire both lightly so presentation rebuilds
		pcall(function()
			eq:FireServer({ slot = 1 })
		end)
		task.wait(0.05)
		pcall(function()
			eq:FireServer({ slot = 2 })
		end)
		task.wait(0.05)
		pcall(function()
			eq:FireServer({ slot = 1 })
		end)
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
