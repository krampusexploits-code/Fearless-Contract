-- visuals/FOV.lua
-- Aimbot FOV circle only (Silent Aim replaced by Ragebot)

local Services = (_G.__kasbah_req("core/Services"))
local Aimbot = (_G.__kasbah_req("combat/Aimbot"))

local FOV = {
	AimbotCircle = nil,
}

local function ensure()
	local gui = Services.PlayerGui:FindFirstChild("KasbahFOV")
	if not gui then
		gui = Instance.new("ScreenGui")
		gui.Name = "KasbahFOV"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.Parent = Services.PlayerGui
	end
	if not FOV.AimbotCircle then
		local c = Instance.new("Frame")
		c.Name = "AimbotFOV"
		c.AnchorPoint = Vector2.new(0.5, 0.5)
		c.BackgroundTransparency = 1
		c.Size = UDim2.fromOffset(100, 100)
		c.Parent = gui
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 1
		stroke.Parent = c
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = c
		FOV.AimbotCircle = c
	end
end

function FOV.start()
	Services.RunService.RenderStepped:Connect(function()
		ensure()
		local cam = Services.Camera
		local c = FOV.AimbotCircle
		if not c then return end
		local show = Aimbot.Enabled and Aimbot.Settings.ShowFOV
		c.Visible = show and true or false
		if not show then return end
		local fov = Aimbot.Settings.FOV or 150
		-- approximate pixel radius from FOV degrees at screen center
		local viewport = cam.ViewportSize
		local dist = viewport.Y * 0.5 / math.tan(math.rad(cam.FieldOfView * 0.5))
		local radius = dist * math.tan(math.rad(fov * 0.5))
		c.Position = UDim2.fromOffset(viewport.X * 0.5, viewport.Y * 0.5)
		c.Size = UDim2.fromOffset(radius * 2, radius * 2)
		local stroke = c:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Color = Aimbot.Settings.FOVColor or Color3.fromRGB(80, 180, 255)
		end
	end)
end

return FOV
