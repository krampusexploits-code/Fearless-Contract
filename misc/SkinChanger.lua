-- misc/SkinChanger.lua
-- Server Equip (if owned) + client SkinState.get hook so viewmodel
-- always sees the chosen skin, then EquipSlot refresh.

local Services = (_G.__kasbah_req("core/Services"))

local SkinChanger = {
	Weapons = {},
	SkinsByWeapon = {},
	Loaded = false,
	-- persistent client overrides: weaponId -> skinId
	Overrides = {},
}

local _hookedGet = false
local _skinStateApi = nil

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

local function findSkinState()
	if _skinStateApi then return _skinStateApi end
	if type(getloadedmodules) ~= "function" then return nil end
	for _, m in ipairs(getloadedmodules()) do
		if m.Name == "SkinState" then
			local ok, api = pcall(require, m)
			if ok and type(api) == "table" and type(api.get) == "function" then
				_skinStateApi = api
				return api
			end
		end
	end
	return nil
end

local function applyOverridesToSnapshot(snap)
	if type(snap) ~= "table" then
		snap = { equipped = {}, chromas = {}, loaded = true, saving = false }
	end
	local out = {
		equipped = type(snap.equipped) == "table" and table.clone(snap.equipped) or {},
		chromas = type(snap.chromas) == "table" and table.clone(snap.chromas) or {},
		loaded = true,
		saving = false,
		error = snap.error,
	}
	for weaponId, skinId in pairs(SkinChanger.Overrides) do
		out.equipped[weaponId] = skinId
	end
	return out
end

local function hookSkinStateGet()
	if _hookedGet then return true end
	local api = findSkinState()
	if not api then return false end

	if type(hookfunction) == "function" then
		local ok = pcall(function()
			local old = api.get
			hookfunction(old, function()
				local snap = nil
				pcall(function() snap = old() end)
				return applyOverridesToSnapshot(snap)
			end)
		end)
		if ok then
			_hookedGet = true
			return true
		end
	end

	-- fallback: replace api.get if table not frozen
	local ok2 = pcall(function()
		local old = api.get
		api.get = function()
			local snap = nil
			pcall(function() snap = old() end)
			return applyOverridesToSnapshot(snap)
		end
	end)
	if ok2 then
		_hookedGet = true
		return true
	end
	return false
end

local function patchInternalSnapshot(weaponId, skinId)
	local api = findSkinState()
	if not api or not debug or not debug.getupvalue then return end
	for _, fn in ipairs({ api.get, api.start, api.subscribe }) do
		if type(fn) ~= "function" then continue end
		for i = 1, 16 do
			local ok, name, val = pcall(debug.getupvalue, fn, i)
			if not ok then break end
			if type(val) == "table" and type(val.equipped) == "table" then
				val.equipped[weaponId] = skinId
				val.loaded = true
				pcall(debug.setupvalue, fn, i, val)
			end
			-- Signal object with Fire
			if type(val) == "table" and type(val.Fire) == "function" and type(val.Connect) == "function" then
				pcall(function()
					val:Fire(applyOverridesToSnapshot(api.get and api.get() or { equipped = {} }))
				end)
			end
		end
	end
	if api.changed and type(api.changed.Fire) == "function" then
		pcall(function()
			api.changed:Fire(applyOverridesToSnapshot(api.get and api.get() or { equipped = {} }))
		end)
	end
end

local function scanGcForEquipped(weaponId, skinId)
	if type(getgc) ~= "function" then return end
	pcall(function()
		for _, o in ipairs(getgc(true)) do
			if type(o) == "table" and type(o.equipped) == "table" and o.loaded ~= nil then
				pcall(function()
					o.equipped[weaponId] = skinId
					o.loaded = true
				end)
			end
			-- ClientWeaponState slot tables
			if type(o) == "table" and type(o.id) == "string" and o.id == weaponId and o.magazine ~= nil then
				pcall(function()
					o.skinId = skinId
				end)
			end
		end
	end)
end

local function refreshSlots()
	local eq = getRemote("EquipSlot")
	if not eq then return end
	-- cycle current gun slots so Weapon.refreshViewmodel runs
	for _, slot in ipairs({ 1, 2, 1 }) do
		pcall(function()
			eq:FireServer({ slot = slot })
		end)
		task.wait(0.08)
	end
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

function SkinChanger.equip(weaponId, skinId)
	if not weaponId or not skinId then return end

	SkinChanger.Overrides[weaponId] = skinId

	-- 1) ask server (works for skins you own)
	local remote = getRemote("SkinAction")
	if remote then
		pcall(function() remote:FireServer("Equip", weaponId, skinId) end)
		task.wait(0.05)
		pcall(function() remote:FireServer("Retry", weaponId, skinId) end)
		task.wait(0.05)
		pcall(function() remote:FireServer("Sync") end)
	end

	-- 2) client override so viewmodel always reads our skin
	hookSkinStateGet()
	patchInternalSnapshot(weaponId, skinId)
	scanGcForEquipped(weaponId, skinId)

	-- 3) fire SkinState.changed if possible
	local api = findSkinState()
	if api and api.changed and api.changed.Fire then
		pcall(function()
			api.changed:Fire(applyOverridesToSnapshot(api.get and api.get() or { equipped = {} }))
		end)
	end

	-- 4) re-equip slots → Weapon.refreshViewmodel
	task.spawn(function()
		task.wait(0.1)
		refreshSlots()
		task.wait(0.2)
		patchInternalSnapshot(weaponId, skinId)
		scanGcForEquipped(weaponId, skinId)
		if api and api.changed and api.changed.Fire then
			pcall(function()
				api.changed:Fire(applyOverridesToSnapshot({ equipped = SkinChanger.Overrides }))
			end)
		end
		refreshSlots()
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
