-- ui/Tabs/Skins.lua

local function build(Window, deps)
	local SkinChanger = deps.SkinChanger
	local Library = deps.Library

	local tab = Window:AddTab("Skins")
	local box = tab:AddLeftGroupbox("Skin Changer")

	if not SkinChanger.ensure() then
		box:AddLabel("Skin catalog not found yet.")
		box:AddButton({
			Text = "Retry load catalog",
			Func = function()
				if SkinChanger.ensure() then
					Library:Notify("Catalog loaded — re-open menu / re-execute", 4)
				else
					Library:Notify("Still missing Shared.Config.SkinCatalog", 4)
				end
			end,
		})
		return
	end

	local state = {
		weapon = SkinChanger.Weapons[1],
		skinName = nil,
	}

	local skinNames = {}
	if state.weapon then
		skinNames = SkinChanger.skinNames(state.weapon)
		state.skinName = skinNames[1]
	end

	local skinDrop
	box:AddDropdown("Skin_Weapon", {
		Text = "Weapon",
		Values = SkinChanger.Weapons,
		Default = 1,
		Callback = function(weaponId)
			state.weapon = weaponId
			local names = SkinChanger.skinNames(weaponId)
			state.skinName = names[1]
			if skinDrop and skinDrop.SetValues then
				skinDrop:SetValues(names)
				if names[1] and skinDrop.SetValue then
					pcall(function() skinDrop:SetValue(names[1]) end)
				end
			end
		end,
	})

	skinDrop = box:AddDropdown("Skin_Skin", {
		Text = "Skin",
		Values = #skinNames > 0 and skinNames or { "(none)" },
		Default = 1,
		Callback = function(name)
			state.skinName = name
		end,
	})

	box:AddButton({
		Text = "Apply Skin",
		Func = function()
			if not state.weapon or not state.skinName then
				Library:Notify("Pick a weapon and skin", 3)
				return
			end
			local ok = SkinChanger.equipByName(state.weapon, state.skinName)
			if ok then
				Library:Notify("Equipped " .. state.skinName .. " — refreshing viewmodel", 3)
			else
				Library:Notify("Skin id not found", 3)
			end
		end,
	})
	box:AddLabel("Applies via SkinAction + re-equips slots")
	box:AddLabel("so the gun updates without dying.")
end

return { build = build }
