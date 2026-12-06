-- ui/Tabs/Combat.lua
-- Assistance tab: Silent Aim + Aimbot + TriggerBot

local function build(Window, deps)
	local SilentAim = deps.SilentAim
	local Aimbot = deps.Aimbot
	local AutoFire = deps.AutoFire
	local TriggerBot = deps.TriggerBot

	local tab = Window:AddTab("Assistance")

	-- Silent Aim
	local sa = tab:AddLeftGroupbox("Silent Aim")
	sa:AddToggle("SA_Enabled", {
		Text = "Enabled",
		Default = false,
		Callback = function(v) SilentAim.setEnabled(v) end,
	}):AddKeyPicker("SA_Key", {
		Default = "None",
		Mode = "Toggle",
		Text = "Silent Aim",
		Callback = function(v)
			if SilentAim.Settings._keyMode == "Toggle" then
				SilentAim.setEnabled(v)
			end
		end,
	})

	sa:AddDropdown("SA_BindMode", {
		Text = "Key Mode",
		Values = { "Always", "Toggle", "Hold" },
		Default = 1,
		Callback = function(v) SilentAim.Settings._keyMode = v end,
	})

	sa:AddSlider("SA_FOV", {
		Text = "FOV",
		Default = 120,
		Min = 10,
		Max = 600,
		Rounding = 0,
		Callback = function(v) SilentAim.Settings.FOV = v end,
	})
	sa:AddToggle("SA_ShowFOV", {
		Text = "Show FOV",
		Default = true,
		Callback = function(v) SilentAim.Settings.ShowFOV = v end,
	}):AddColorPicker("SA_FOVColor", {
		Default = Color3.fromRGB(255, 80, 80),
		Title = "Silent FOV",
		Callback = function(c) SilentAim.Settings.FOVColor = c end,
	})

	sa:AddDropdown("SA_HitPart", {
		Text = "Hit Part",
		Values = { "Head", "Root", "Body", "Feet", "Random", "Closest" },
		Default = 1,
		Callback = function(v) SilentAim.Settings.HitPart = v end,
	})
	sa:AddSlider("SA_HitChance", {
		Text = "Hit Chance %",
		Default = 100,
		Min = 0,
		Max = 100,
		Rounding = 0,
		Callback = function(v) SilentAim.Settings.HitChance = v end,
	})
	sa:AddToggle("SA_IgnoreFOV", {
		Text = "Ignore FOV",
		Default = false,
		Callback = function(v) SilentAim.Settings.IgnoreFOV = v end,
	})
	sa:AddToggle("SA_Visible", {
		Text = "Visible Check",
		Default = false,
		Callback = function(v) SilentAim.Settings.VisibleCheck = v end,
	})
	sa:AddToggle("SA_AutoFire", {
		Text = "Auto Fire",
		Default = false,
		Callback = function(v)
			SilentAim.Settings.AutoFire = v
			AutoFire.Enabled = v
		end,
	})
	sa:AddSlider("SA_RecoilComp", {
		Text = "Recoil Comp (pitch)",
		Default = 0,
		Min = 0,
		Max = 5,
		Rounding = 2,
		Callback = function(v) SilentAim.Settings.RecoilComp = v end,
	})

	-- Aimbot
	local ab = tab:AddRightGroupbox("Aimbot")
	ab:AddToggle("AB_Enabled", {
		Text = "Enabled",
		Default = false,
		Callback = function(v) Aimbot.Enabled = v end,
	}):AddKeyPicker("AB_Key", {
		Default = "MB2",
		Mode = "Hold",
		Text = "Aimbot",
		Callback = function(v)
			if Aimbot.BindMode == "Toggle" then
				Aimbot.Active = v
			end
		end,
	})
	ab:AddDropdown("AB_BindMode", {
		Text = "Key Mode",
		Values = { "Hold", "Toggle", "Always" },
		Default = 1,
		Callback = function(v) Aimbot.BindMode = v end,
	})
	ab:AddSlider("AB_FOV", {
		Text = "FOV",
		Default = 150,
		Min = 10,
		Max = 600,
		Rounding = 0,
		Callback = function(v) Aimbot.Settings.FOV = v end,
	})
	ab:AddToggle("AB_ShowFOV", {
		Text = "Show FOV",
		Default = true,
		Callback = function(v) Aimbot.Settings.ShowFOV = v end,
	}):AddColorPicker("AB_FOVColor", {
		Default = Color3.fromRGB(80, 180, 255),
		Title = "Aimbot FOV",
		Callback = function(c) Aimbot.Settings.FOVColor = c end,
	})
	ab:AddDropdown("AB_HitPart", {
		Text = "Hit Part",
		Values = { "Head", "Root", "Body", "Feet", "Random", "Closest" },
		Default = 1,
		Callback = function(v) Aimbot.Settings.HitPart = v end,
	})
	ab:AddSlider("AB_Smooth", {
		Text = "Smoothing",
		Default = 0.25,
		Min = 0,
		Max = 0.95,
		Rounding = 2,
		Callback = function(v) Aimbot.Settings.Smoothing = v end,
	})
	ab:AddToggle("AB_Visible", {
		Text = "Visible Check",
		Default = false,
		Callback = function(v) Aimbot.Settings.VisibleCheck = v end,
	})

	-- TriggerBot under aimbot column
	local tb = tab:AddRightGroupbox("TriggerBot")
	tb:AddToggle("TB_Enabled", {
		Text = "Enabled",
		Default = false,
		Callback = function(v) TriggerBot.Enabled = v end,
	})
	tb:AddSlider("TB_Reaction", {
		Text = "Reaction (ms)",
		Default = 50,
		Min = 0,
		Max = 500,
		Rounding = 0,
		Callback = function(v) TriggerBot.Settings.ReactionMs = v end,
	})
	tb:AddToggle("TB_Head", {
		Text = "Head",
		Default = true,
		Callback = function(v) TriggerBot.Settings.Parts.Head = v end,
	})
	tb:AddToggle("TB_Body", {
		Text = "Body",
		Default = true,
		Callback = function(v) TriggerBot.Settings.Parts.Body = v end,
	})
	tb:AddToggle("TB_Root", {
		Text = "Root",
		Default = true,
		Callback = function(v) TriggerBot.Settings.Parts.Root = v end,
	})
	tb:AddToggle("TB_Legs", {
		Text = "Legs",
		Default = true,
		Callback = function(v) TriggerBot.Settings.Parts.Legs = v end,
	})
	tb:AddToggle("TB_Feet", {
		Text = "Feet",
		Default = true,
		Callback = function(v) TriggerBot.Settings.Parts.Feet = v end,
	})
end

return { build = build }
