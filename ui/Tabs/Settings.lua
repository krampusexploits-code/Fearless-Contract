-- ui/Tabs/Settings.lua
-- Theme + Linoria SaveManager only (no custom config system)

local function build(Window, deps)
	local Library = deps.Library
	local ThemeManager = deps.ThemeManager
	local SaveManager = deps.SaveManager

	local tab = Window:AddTab("Settings")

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

	if SaveManager then
		SaveManager:SetLibrary(Library)
		SaveManager:IgnoreThemeSettings()
		SaveManager:SetFolder("FearlessContract")
		SaveManager:BuildConfigSection(tab)
		SaveManager:LoadAutoloadConfig()
	end
end

return { build = build }
