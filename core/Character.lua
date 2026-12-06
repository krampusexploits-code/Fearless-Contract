-- core/Character.lua
-- Character / hit-part resolution for Kasbah
-- Game hit zones (from HitboxConfig): Head, Body, Legs
-- We map aim targets onto real parts + zone centers.

local Services = (_G.__kasbah_req("core/Services"))

local Character = {}

local HITPART_MAP = {
	Head = { "Head" },
	Root = { "HumanoidRootPart", "RootPart" },
	Body = { "UpperTorso", "Torso", "Body" },
	Feet = { "LeftFoot", "RightFoot", "Left Leg", "Right Leg" },
	Legs = { "LowerTorso", "LeftUpperLeg", "RightUpperLeg" },
}

local ALL_ORDER = { "Head", "Root", "Body", "Feet", "Legs" }

function Character.getHumanoid(model)
	if not model then return nil end
	return model:FindFirstChildOfClass("Humanoid")
end

function Character.getRoot(model)
	if not model then return nil end
	return model:FindFirstChild("HumanoidRootPart")
		or model:FindFirstChild("RootPart")
		or model.PrimaryPart
end

function Character.isAlive(model)
	local hum = Character.getHumanoid(model)
	return hum ~= nil and hum.Health > 0
end

function Character.resolvePart(model, key)
	local names = HITPART_MAP[key]
	if not names then return nil end
	for _, n in ipairs(names) do
		local p = model:FindFirstChild(n, true)
		if p and p:IsA("BasePart") then
			return p
		end
	end
	-- fallback: approximate from root + zone offsets (Standing)
	local root = Character.getRoot(model)
	if not root then return nil end
	if key == "Head" then
		return root -- caller uses Position + Vector3.new(0, 2.0, 0) if needed
	end
	return root
end

function Character.getAimPosition(model, key)
	local part = Character.resolvePart(model, key)
	if not part then return nil end
	local pos = part.Position
	-- Head bias when we only got root
	if key == "Head" and part.Name ~= "Head" then
		pos = pos + Vector3.new(0, 2.05, 0)
	elseif key == "Feet" and (part.Name == "HumanoidRootPart" or part.Name == "RootPart") then
		pos = pos + Vector3.new(0, -2.8, 0)
	elseif key == "Body" and part.Name == "HumanoidRootPart" then
		pos = pos + Vector3.new(0, 0.6, 0)
	end
	return pos
end

function Character.pickHitPart(model, mode)
	-- mode: "Random" | "Head" | "Root" | "Body" | "Feet" | "Closest"
	if mode == "Random" then
		local pool = { "Head", "Root", "Body", "Feet" }
		local key = pool[math.random(1, #pool)]
		return Character.getAimPosition(model, key), key
	end
	if mode == "Closest" then
		local cam = Services.Camera
		if not cam then return nil, nil end
		local best, bestKey, bestDist = nil, nil, math.huge
		for _, key in ipairs(ALL_ORDER) do
			local pos = Character.getAimPosition(model, key)
			if pos then
				local d = (cam.CFrame.Position - pos).Magnitude
				if d < bestDist then
					best, bestKey, bestDist = pos, key, d
				end
			end
		end
		return best, bestKey
	end
	return Character.getAimPosition(model, mode), mode
end

return Character
