-- core/Services.lua
-- Shared service handles for Kasbah cheat

local Services = {
	Players = game:GetService("Players"),
	RunService = game:GetService("RunService"),
	UserInputService = game:GetService("UserInputService"),
	ReplicatedStorage = game:GetService("ReplicatedStorage"),
	Workspace = game:GetService("Workspace"),
	HttpService = game:GetService("HttpService"),
	TweenService = game:GetService("TweenService"),
	CoreGui = game:GetService("CoreGui"),
}

Services.LocalPlayer = Services.Players.LocalPlayer
Services.Camera = Services.Workspace.CurrentCamera

Services.Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	Services.Camera = Services.Workspace.CurrentCamera
end)

return Services
