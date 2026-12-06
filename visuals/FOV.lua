-- visuals/FOV.lua
-- Draws FOV circles for Silent Aim and Aimbot

local Services = (_G.__kasbah_req("core/Services"))
local SilentAim = (_G.__kasbah_req("combat/SilentAim"))
local Aimbot = (_G.__kasbah_req("combat/Aimbot"))

local FOV = {
	SilentCircle = nil,
	AimbotCircle = nil,
}

local function ensureCircle(existing, color)
	if existing and existing.Parent then
		return existing
	end
	local g = Instance.new("ScreenGui")
	g.Name = "KasbahFOV"
	g.IgnoreGuiInset = true
	g.ResetOnSpawn = false
	pcall(function()
		g.Parent = Services.CoreGui
	end)
	if not g.Parent then
		g.Parent = Services.LocalPlayer:WaitForChild("PlayerGui")
	end
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Parent = g
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.5
	stroke.Color = color
	stroke.Parent = frame
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = frame
	return { Gui = g, Frame = frame, Stroke = stroke }
end

local function updateCircle(obj, enabled, radius, color)
	if not obj then return end
	obj.Gui.Enabled = enabled and true or false
	if not enabled then return end
	local cam = Services.Camera
	if not cam then return end
	local center = cam.ViewportSize / 2
	obj.Frame.Position = UDim2.fromOffset(center.X, center.Y)
	obj.Frame.Size = UDim2.fromOffset(radius * 2, radius * 2)
	obj.Stroke.Color = color
end

function FOV.start()
	FOV.SilentCircle = ensureCircle(FOV.SilentCircle, SilentAim.Settings.FOVColor)
	FOV.AimbotCircle = ensureCircle(FOV.AimbotCircle, Aimbot.Settings.FOVColor)

	Services.RunService.RenderStepped:Connect(function()
		updateCircle(
			FOV.SilentCircle,
			SilentAim.Enabled and SilentAim.Settings.ShowFOV,
			SilentAim.Settings.FOV,
			SilentAim.Settings.FOVColor
		)
		updateCircle(
			FOV.AimbotCircle,
			Aimbot.Enabled and Aimbot.Settings.ShowFOV,
			Aimbot.Settings.FOV,
			Aimbot.Settings.FOVColor
		)
	end)
end

return FOV
