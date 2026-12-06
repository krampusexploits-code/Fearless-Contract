-- core/Players.lua
-- Enemy enumeration and team filtering for Kasbah

local Services = (_G.__kasbah_req("core/Services"))
local Character = (_G.__kasbah_req("core/Character"))

local PlayersUtil = {}

local function sameTeam(a, b)
	if not a or not b then return false end
	-- Attribute / TeamObject based
	local ta = a.Team
	local tb = b.Team
	if ta and tb and ta == tb then
		return true
	end
	local attrA = a:GetAttribute("Team")
	local attrB = b:GetAttribute("Team")
	if attrA ~= nil and attrB ~= nil and attrA == attrB then
		return true
	end
	-- Agent / side attributes used by some modes
	local sideA = a:GetAttribute("Side") or a:GetAttribute("TeamId")
	local sideB = b:GetAttribute("Side") or b:GetAttribute("TeamId")
	if sideA ~= nil and sideB ~= nil and sideA == sideB then
		return true
	end
	return false
end

function PlayersUtil.getEnemies(opts)
	opts = opts or {}
	local lp = Services.LocalPlayer
	local list = {}
	for _, plr in ipairs(Services.Players:GetPlayers()) do
		if plr ~= lp then
			if opts.teamCheck and sameTeam(lp, plr) then
				continue
			end
			local char = plr.Character
			if char and Character.isAlive(char) then
				table.insert(list, {
					Player = plr,
					Character = char,
					Root = Character.getRoot(char),
					Humanoid = Character.getHumanoid(char),
				})
			end
		end
	end
	return list
end

function PlayersUtil.worldToScreen(worldPos)
	local cam = Services.Camera
	if not cam then return nil, false end
	local v, onScreen = cam:WorldToViewportPoint(worldPos)
	return Vector2.new(v.X, v.Y), onScreen, v.Z
end

function PlayersUtil.fovDistance(screenPos)
	local cam = Services.Camera
	if not cam then return math.huge end
	local center = cam.ViewportSize / 2
	return (screenPos - center).Magnitude
end

return PlayersUtil
