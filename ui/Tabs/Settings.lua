-- ui/Tabs/Settings.lua
-- Theme colours + config system

local function build(Window, deps)
	local Library = deps.Library
	local ThemeManager = deps.ThemeManager
	local SaveManager = deps.SaveManager
	local Config = deps.Config

	local tab = Window:AddTab("Settings")

	-- Theme
	local theme = tab:AddLeftGroupbox("UI Theme")
	theme:AddLabel("Accent"):AddColorPicker("Theme_Accent", {
		Default = Color3.fromRGB(255, 80, 80),
		Title = "Accent",
		Callback = function(c)
			Library.AccentColor = c
			Library.AccentColorDark = Library:GetDarkerColor(c)
			pcall(function() Library:UpdateColorsUsingRegistry() end)
		end,
	})
	theme:AddLabel("Background"):AddColorPicker("Theme_BG", {
		Default = Color3.fromRGB(20, 20, 24),
		Title = "Background",
		Callback = function(c)
			Library.MainColor = c
			pcall(function() Library:UpdateColorsUsingRegistry() end)
		end,
	})
	theme:AddLabel("Outline"):AddColorPicker("Theme_Outline", {
		Default = Color3.fromRGB(40, 40, 48),
		Title = "Outline",
		Callback = function(c)
			Library.OutlineColor = c
			pcall(function() Library:UpdateColorsUsingRegistry() end)
		end,
	})
	if ThemeManager then
		ThemeManager:SetLibrary(Library)
		ThemeManager:ApplyToTab(tab)
	end

	-- Config
	local cfg = tab:AddRightGroupbox("Config")
	local selected = { name = Config.Current or "default" }

	cfg:AddInput("Cfg_Name", {
		Default = selected.name,
		Numeric = false,
		Finished = false,
		Text = "Config Name",
		Callback = function(v) selected.name = v end,
	})

	cfg:AddButton({
		Text = "Create / Overwrite",
		Func = function()
			if SaveManager then
				SaveManager:Save(selected.name)
			end
			Config.Current = selected.name
			Library:Notify("Saved config: " .. tostring(selected.name), 3)
		end,
	})
	cfg:AddButton({
		Text = "Load",
		Func = function()
			if SaveManager then
				SaveManager:Load(selected.name)
			end
			Config.Current = selected.name
			Library:Notify("Loaded config: " .. tostring(selected.name), 3)
		end,
	})
	cfg:AddButton({
		Text = "Delete",
		Func = function()
			Config.delete(selected.name)
			if SaveManager and SaveManager.Delete then
				pcall(function() SaveManager:Delete(selected.name) end)
			end
			Library:Notify("Deleted: " .. tostring(selected.name), 3)
		end,
	})
	cfg:AddToggle("Cfg_AutoLoad", {
		Text = "Auto Load Selected",
		Default = Config.getAutoLoad() ~= nil,
		Callback = function(v)
			if v then
				Config.setAutoLoad(selected.name)
				Library:Notify("AutoLoad set: " .. tostring(selected.name), 3)
			else
				Config.setAutoLoad(nil)
				Library:Notify("AutoLoad cleared", 3)
			end
		end,
	})
	cfg:AddButton({
		Text = "Set AutoLoad = Current",
		Func = function()
			Config.setAutoLoad(selected.name)
			Library:Notify("AutoLoad → " .. tostring(selected.name), 3)
		end,
	})

	if SaveManager then
		SaveManager:SetLibrary(Library)
		SaveManager:IgnoreThemeSettings()
		SaveManager:SetFolder("KasbahCheat")
		SaveManager:BuildConfigSection(tab)
		local auto = Config.getAutoLoad()
		if auto then
			pcall(function() SaveManager:Load(auto) end)
		end
	end
end

return { build = build }
