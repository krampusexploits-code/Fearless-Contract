-- ui/Tabs/Visuals.lua

local function build(Window, deps)
	local ESP = deps.ESP

	local tab = Window:AddTab("Visuals")
	local box = tab:AddLeftGroupbox("ESP")

	box:AddToggle("ESP_Enabled", {
		Text = "Enabled",
		Default = false,
		Callback = function(v) ESP.Enabled = v end,
	})
	box:AddToggle("ESP_Chams", {
		Text = "Chams",
		Default = true,
		Callback = function(v) ESP.Settings.Chams = v end,
	}):AddColorPicker("ESP_ChamsColor", {
		Default = Color3.fromRGB(120, 200, 255),
		Title = "Chams",
		Callback = function(c) ESP.Settings.ChamsColor = c end,
	})
	box:AddSlider("ESP_ChamsFill", {
		Text = "Chams Fill",
		Default = 0.55,
		Min = 0,
		Max = 1,
		Rounding = 2,
		Callback = function(v) ESP.Settings.ChamsFill = v end,
	})
	box:AddToggle("ESP_Skeleton", {
		Text = "Skeleton",
		Default = true,
		Callback = function(v) ESP.Settings.Skeleton = v end,
	}):AddColorPicker("ESP_SkelColor", {
		Default = Color3.fromRGB(255, 255, 255),
		Title = "Skeleton",
		Callback = function(c) ESP.Settings.SkeletonColor = c end,
	})
	box:AddToggle("ESP_Tracers", {
		Text = "Tracers",
		Default = true,
		Callback = function(v) ESP.Settings.Tracers = v end,
	}):AddColorPicker("ESP_TracerColor", {
		Default = Color3.fromRGB(255, 120, 120),
		Title = "Tracers",
		Callback = function(c) ESP.Settings.TracersColor = c end,
	})
	box:AddToggle("ESP_TeamCheck", {
		Text = "Team Check",
		Default = true,
		Callback = function(v) ESP.Settings.TeamCheck = v end,
	})
	box:AddSlider("ESP_MaxDist", {
		Text = "Max Distance",
		Default = 800,
		Min = 50,
		Max = 2000,
		Rounding = 0,
		Callback = function(v) ESP.Settings.MaxDistance = v end,
	})
end

return { build = build }
