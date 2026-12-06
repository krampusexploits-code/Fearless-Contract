-- ui/Tabs/Combat.lua

local function build(Window, deps)
	local Ragebot = deps.Ragebot
	local Aimbot = deps.Aimbot
	local TriggerBot = deps.TriggerBot

	local tab = Window:AddTab("Assistance")

	local rb = tab:AddLeftGroupbox("Ragebot")
	rb:AddToggle("RB_Enabled", {
		Text = "Enabled",
		Default = false,
		Callback = function(v) Ragebot.setEnabled(v) end,
	})
	rb:AddLabel("Locks visible enemies, shoots, autostops")
	rb:AddDropdown("RB_HitPart", {
		Text = "Hit Part",
		Values = { "Head", "Root", "Body", "Feet", "Closest" },
		Default = 1,
		Callback = function(v) Ragebot.Settings.HitPart = v end,
	})
	rb:AddToggle("RB_TeamCheck", {
		Text = "Team Check",
		Default = false,
		Callback = function(v) Ragebot.Settings.TeamCheck = v end,
	})
	rb:AddToggle("RB_Autostop", {
		Text = "Autostop",
		Default = true,
		Callback = function(v) Ragebot.Settings.Autostop = v end,
	})

	local ab = tab:AddRightGroupbox("Aimbot")
	ab:AddToggle("AB_Enabled", {
		Text = "Enabled", Default = false,
		Callback = function(v) Aimbot.Enabled = v end,
	}):AddKeyPicker("AB_Key", {
		Default = "MB2", Mode = "Hold", Text = "Aimbot",
		Callback = function(v)
			if Aimbot.BindMode == "Toggle" then Aimbot.Active = v end
		end,
	})
	ab:AddDropdown("AB_BindMode", {
		Text = "Key Mode",
		Values = { "Hold", "Toggle", "Always" }, Default = 1,
		Callback = function(v) Aimbot.BindMode = v end,
	})
	ab:AddSlider("AB_FOV", {
		Text = "FOV", Default = 150, Min = 10, Max = 600, Rounding = 0,
		Callback = function(v) Aimbot.Settings.FOV = v end,
	})
	ab:AddToggle("AB_ShowFOV", {
		Text = "Show FOV", Default = true,
		Callback = function(v) Aimbot.Settings.ShowFOV = v end,
	}):AddColorPicker("AB_FOVColor", {
		Default = Color3.fromRGB(80, 180, 255), Title = "Aimbot FOV",
		Callback = function(c) Aimbot.Settings.FOVColor = c end,
	})
	ab:AddDropdown("AB_HitPart", {
		Text = "Hit Part",
		Values = { "Head", "Root", "Body", "Feet", "Random", "Closest" }, Default = 1,
		Callback = function(v) Aimbot.Settings.HitPart = v end,
	})
	ab:AddSlider("AB_Smooth", {
		Text = "Smoothing", Default = 0.25, Min = 0, Max = 0.95, Rounding = 2,
		Callback = function(v) Aimbot.Settings.Smoothing = v end,
	})
	ab:AddToggle("AB_Visible", {
		Text = "Visible Check", Default = false,
		Callback = function(v) Aimbot.Settings.VisibleCheck = v end,
	})

	local tb = tab:AddRightGroupbox("TriggerBot")
	tb:AddToggle("TB_Enabled", {
		Text = "Enabled", Default = false,
		Callback = function(v) TriggerBot.Enabled = v end,
	})
	tb:AddSlider("TB_Reaction", {
		Text = "Reaction (ms)", Default = 50, Min = 0, Max = 500, Rounding = 0,
		Callback = function(v) TriggerBot.Settings.ReactionMs = v end,
	})
	tb:AddDropdown("TB_Parts", {
		Text = "Hit Parts",
		Values = { "Head", "Body", "Root", "Legs", "Feet" },
		Default = { 1, 2, 3, 4, 5 },
		Multi = true,
		Callback = function(value)
			local parts = { Head = false, Body = false, Root = false, Legs = false, Feet = false }
			if typeof(value) == "table" then
				local anyKey = false
				for k, v in pairs(value) do
					if typeof(k) == "string" then
						anyKey = true
						if v then parts[k] = true end
					end
				end
				if not anyKey then
					for _, name in pairs(value) do
						if typeof(name) == "string" then parts[name] = true end
					end
				end
			end
			TriggerBot.Settings.Parts = parts
		end,
	})
end

return { build = build }
