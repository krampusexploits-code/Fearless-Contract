-- main.lua
-- Fearless-Contract / Kasbah Linoria loader
-- Modules are fetched from this repo's raw paths.

local REPO = "https://raw.githubusercontent.com/krampusexploits-code/Fearless-Contract/main/"

local cache = {}
local function req(path)
	if cache[path] ~= nil then
		return cache[path]
	end
	local url = REPO .. path .. ".lua"
	local src = game:HttpGet(url)
	local fn, err = loadstring(src, path)
	if not fn then
		error("[Kasbah] compile failed " .. path .. ": " .. tostring(err))
	end
	local mod = fn()
	cache[path] = mod
	return mod
end
_G.__kasbah_req = req
_G.__kasbah_repo = REPO

local linoria = "https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/"
local Library = loadstring(game:HttpGet(linoria .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(linoria .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(linoria .. "addons/SaveManager.lua"))()

local Services = req("core/Services")
local SilentAim = req("combat/SilentAim")
local Aimbot = req("combat/Aimbot")
local AutoFire = req("combat/AutoFire")
local TriggerBot = req("combat/TriggerBot")
local SkinChanger = req("misc/SkinChanger")
local ESP = req("visuals/ESP")
local FOV = req("visuals/FOV")
local Speed = req("movement/Speed")
local Fly = req("movement/Fly")
local NoRecoil = req("misc/NoRecoil")
local NoSpread = req("misc/NoSpread")

local Window = Library:CreateWindow({
	Title = "Fearless Contract  |  Kasbah",
	Center = true,
	AutoShow = true,
	TabPadding = 8,
	MenuFadeTime = 0.15,
})

local UIS = Services.UserInputService
local function applyCursor(open)
	if open then
		UIS.MouseIconEnabled = true
		UIS.MouseBehavior = Enum.MouseBehavior.Default
	else
		UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
	end
end

task.spawn(function()
	local last = true
	applyCursor(true)
	while true do
		task.wait(0.15)
		local open = Library.Toggled ~= false and not Library.Unloaded
		if open ~= last then
			applyCursor(open)
			last = open
		end
		if Library.Unloaded then break end
	end
end)

local deps = {
	Library = Library,
	ThemeManager = ThemeManager,
	SaveManager = SaveManager,
	SilentAim = SilentAim,
	Aimbot = Aimbot,
	AutoFire = AutoFire,
	TriggerBot = TriggerBot,
	SkinChanger = SkinChanger,
	ESP = ESP,
	Speed = Speed,
	Fly = Fly,
	NoRecoil = NoRecoil,
	NoSpread = NoSpread,
}

req("ui/Tabs/Combat").build(Window, deps)
req("ui/Tabs/Visuals").build(Window, deps)
req("ui/Tabs/Misc").build(Window, deps)
req("ui/Tabs/Skins").build(Window, deps)
req("ui/Tabs/Settings").build(Window, deps)

-- SilentAim.hook() deferred until toggle
Aimbot.start()
AutoFire.start()
TriggerBot.start()
ESP.start()
FOV.start()
Speed.start()
Fly.start()

Aimbot.BindMode = "Hold"
Aimbot.BoundKey = Enum.UserInputType.MouseButton2
SilentAim.Settings._keyMode = "Always"

Library:Notify("Fearless Contract loaded. Menu unlocks cursor.", 4)

Library:OnUnload(function()
	ESP.Enabled = false
	SilentAim.setEnabled(false)
	Aimbot.Enabled = false
	Fly.setEnabled(false)
	Speed.Enabled = false
	applyCursor(false)
	print("Fearless Contract unloaded")
end)
