-- ui/Tabs/Misc.lua
-- Movement + NoSpread / NoRecoil / Fly warn

local function build(Window, deps)
	local Speed = deps.Speed
	local Fly = deps.Fly
	local NoRecoil = deps.NoRecoil
	local NoSpread = deps.NoSpread

	local tab = Window:AddTab("Miscellaneous")

	local mov = tab:AddLeftGroupbox("Movement")
	mov:AddToggle("Speed_Enabled", {
		Text = "Speed (CFrame)",
		Default = false,
		Callback = function(v) Speed.Enabled = v end,
	}):AddKeyPicker("Speed_Key", {
		Default = "V",
		Mode = "Toggle",
		Text = "Speed",
		Callback = function(v)
			if Speed.BindMode == "Toggle" then Speed.Active = v end
		end,
	})
	mov:AddDropdown("Speed_Mode", {
		Text = "Speed Mode",
		Values = { "Toggle", "Hold", "Always" },
		Default = 1,
		Callback = function(v) Speed.BindMode = v end,
	})
	mov:AddSlider("Speed_Mult", {
		Text = "Multiplier",
		Default = 2,
		Min = 1,
		Max = 8,
		Rounding = 1,
		Callback = function(v) Speed.Settings.Multiplier = v end,
	})

	mov:AddToggle("Fly_Enabled", {
		Text = "Fly (BAN RISK)",
		Default = false,
		Callback = function(v) Fly.setEnabled(v) end,
	}):AddKeyPicker("Fly_Key", {
		Default = "F",
		Mode = "Toggle",
		Text = "Fly",
		Callback = function(v)
			if Fly.BindMode == "Toggle" then
				Fly.Active = v
				if v then Fly.warnOnce() end
			end
		end,
	})
	mov:AddDropdown("Fly_Mode", {
		Text = "Fly Mode",
		Values = { "Toggle", "Hold", "Always" },
		Default = 1,
		Callback = function(v) Fly.BindMode = v end,
	})
	mov:AddSlider("Fly_Speed", {
		Text = "Fly Speed",
		Default = 50,
		Min = 10,
		Max = 200,
		Rounding = 0,
		Callback = function(v) Fly.Settings.Speed = v end,
	})

	local gun = tab:AddRightGroupbox("Gun Helpers")
	gun:AddToggle("NoRecoil", {
		Text = "No Recoil (client)",
		Default = false,
		Callback = function(v) NoRecoil.setEnabled(v) end,
	})
	gun:AddToggle("NoSpread", {
		Text = "No Spread (client)",
		Default = false,
		Callback = function(v) NoSpread.setEnabled(v) end,
	})
	gun:AddLabel("Client camera/prediction only.")
	gun:AddLabel("Server spread: use Silent Aim on target.")
	gun:AddLabel("Server recoil: SA Recoil Comp slider.")
end

return { build = build }
