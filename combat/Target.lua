-- combat/Target.lua
-- Shared target selection: FOV, visibility, hitchance, hitpart

local Services = (_G.__kasbah_req("core/Services"))
local PlayersUtil = (_G.__kasbah_req("core/Players"))
local Character = (_G.__kasbah_req("core/Character"))

local Target = {
	Settings = {
		FOV = 120,
		IgnoreFOV = false,
		HitPart = "Head", -- Head | Root | Body | Feet | Random | Closest
		HitChance = 100,
		TeamCheck = false,
		VisibleCheck = false,
		MaxDistance = 500,
	},
}

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local function isVisible(fromPos, toPos, character)
	local lpChar = Services.LocalPlayer.Character
	local filter = {}
	if lpChar then table.insert(filter, lpChar) end
	if character then table.insert(filter, character) end
	rayParams.FilterDescendantsInstances = filter
	local dir = toPos - fromPos
	local result = Services.Workspace:Raycast(fromPos, dir, rayParams)
	if not result then return true end
	-- allow hits on the target character itself
	if character and result.Instance:IsDescendantOf(character) then
		return true
	end
	return false
end

function Target.rollHitChance()
	local hc = Target.Settings.HitChance or 100
	if hc >= 100 then return true end
	if hc <= 0 then return false end
	return math.random(1, 100) <= hc
end

function Target.getBest(opts)
	opts = opts or {}
	local settings = Target.Settings
	local cam = Services.Camera
	if not cam then return nil end

	local origin = cam.CFrame.Position
	local fov = opts.FOV or settings.FOV
	local ignoreFOV = opts.IgnoreFOV
	if ignoreFOV == nil then ignoreFOV = settings.IgnoreFOV end
	local hitPartMode = opts.HitPart or settings.HitPart

	local enemies = PlayersUtil.getEnemies({ teamCheck = settings.TeamCheck })
	local best, bestScore = nil, math.huge

	for _, e in ipairs(enemies) do
		local aimPos, key = Character.pickHitPart(e.Character, hitPartMode)
		if not aimPos then continue end

		local dist = (aimPos - origin).Magnitude
		if dist > (settings.MaxDistance or 500) then continue end

		local screen, onScreen = PlayersUtil.worldToScreen(aimPos)
		if not screen then continue end

		local fovDist = PlayersUtil.fovDistance(screen)
		if not ignoreFOV then
			if not onScreen or fovDist > fov then
				continue
			end
		end

		if settings.VisibleCheck and not isVisible(origin, aimPos, e.Character) then
			continue
		end

		-- score: prefer closer to crosshair, then closer in world
		local score = (ignoreFOV and dist or fovDist) + dist * 0.001
		if score < bestScore then
			bestScore = score
			best = {
				Player = e.Player,
				Character = e.Character,
				Root = e.Root,
				Humanoid = e.Humanoid,
				Position = aimPos,
				HitPartKey = key,
				Screen = screen,
				Distance = dist,
				FOVDistance = fovDist,
			}
		end
	end

	return best
end

return Target
