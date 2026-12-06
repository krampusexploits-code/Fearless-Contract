-- visuals/ESP.lua
-- Chams (Highlight), Skeleton, Tracers — all colour configurable

local Services = (_G.__kasbah_req("core/Services"))
local PlayersUtil = (_G.__kasbah_req("core/Players"))
local Character = (_G.__kasbah_req("core/Character"))

local ESP = {
	Enabled = false,
	Settings = {
		Chams = true,
		ChamsColor = Color3.fromRGB(120, 200, 255),
		ChamsFill = 0.55,
		Skeleton = true,
		SkeletonColor = Color3.fromRGB(255, 255, 255),
		Tracers = true,
		TracersColor = Color3.fromRGB(255, 120, 120),
		TeamCheck = true,
		MaxDistance = 800,
	},
}

local drawings = {} -- [player] = { highlight, lines = {}, tracer }

local SKELETON = {
	{ "Head", "UpperTorso" },
	{ "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" },
	{ "LeftUpperArm", "LeftLowerArm" },
	{ "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" },
	{ "RightUpperArm", "RightLowerArm" },
	{ "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" },
	{ "LeftUpperLeg", "LeftLowerLeg" },
	{ "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" },
	{ "RightUpperLeg", "RightLowerLeg" },
	{ "RightLowerLeg", "RightFoot" },
}

local function makeLine(color)
	-- Drawing API if present, else skip gracefully
	if Drawing and Drawing.new then
		local l = Drawing.new("Line")
		l.Thickness = 1
		l.Color = color
		l.Visible = false
		return l
	end
	return nil
end

local function clearPlayer(plr)
	local d = drawings[plr]
	if not d then return end
	if d.highlight then d.highlight:Destroy() end
	if d.lines then
		for _, l in ipairs(d.lines) do
			pcall(function() l:Remove() end)
		end
	end
	if d.tracer then pcall(function() d.tracer:Remove() end) end
	drawings[plr] = nil
end

local function ensure(plr, char)
	local d = drawings[plr]
	if d and d.char == char then return d end
	clearPlayer(plr)
	d = { char = char, lines = {} }
	if ESP.Settings.Chams then
		local h = Instance.new("Highlight")
		h.Name = "KasbahChams"
		h.Adornee = char
		h.FillColor = ESP.Settings.ChamsColor
		h.OutlineColor = ESP.Settings.ChamsColor
		h.FillTransparency = ESP.Settings.ChamsFill
		h.OutlineTransparency = 0.2
		h.Parent = char
		d.highlight = h
	end
	if Drawing and Drawing.new then
		for _ = 1, #SKELETON do
			table.insert(d.lines, makeLine(ESP.Settings.SkeletonColor))
		end
		d.tracer = makeLine(ESP.Settings.TracersColor)
	end
	drawings[plr] = d
	return d
end

local function partPos(char, name)
	local p = char:FindFirstChild(name, true)
	if p and p:IsA("BasePart") then return p.Position end
	return nil
end

function ESP.step()
	if not ESP.Enabled then
		for plr in pairs(drawings) do clearPlayer(plr) end
		return
	end
	local cam = Services.Camera
	if not cam then return end
	local enemies = PlayersUtil.getEnemies({ teamCheck = ESP.Settings.TeamCheck })
	local seen = {}

	for _, e in ipairs(enemies) do
		local root = e.Root
		if not root then continue end
		local dist = (root.Position - cam.CFrame.Position).Magnitude
		if dist > ESP.Settings.MaxDistance then continue end
		seen[e.Player] = true
		local d = ensure(e.Player, e.Character)

		if d.highlight then
			d.highlight.FillColor = ESP.Settings.ChamsColor
			d.highlight.OutlineColor = ESP.Settings.ChamsColor
			d.highlight.FillTransparency = ESP.Settings.ChamsFill
			d.highlight.Enabled = ESP.Settings.Chams
		end

		if ESP.Settings.Skeleton and d.lines then
			for i, pair in ipairs(SKELETON) do
				local a = partPos(e.Character, pair[1])
				local b = partPos(e.Character, pair[2])
				local line = d.lines[i]
				if line and a and b then
					local sa, oa = cam:WorldToViewportPoint(a)
					local sb, ob = cam:WorldToViewportPoint(b)
					if oa and ob and sa.Z > 0 and sb.Z > 0 then
						line.From = Vector2.new(sa.X, sa.Y)
						line.To = Vector2.new(sb.X, sb.Y)
						line.Color = ESP.Settings.SkeletonColor
						line.Visible = true
					else
						line.Visible = false
					end
				elseif line then
					line.Visible = false
				end
			end
		elseif d.lines then
			for _, l in ipairs(d.lines) do l.Visible = false end
		end

		if ESP.Settings.Tracers and d.tracer then
			local sp, on = cam:WorldToViewportPoint(root.Position)
			if on and sp.Z > 0 then
				local origin = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
				d.tracer.From = origin
				d.tracer.To = Vector2.new(sp.X, sp.Y)
				d.tracer.Color = ESP.Settings.TracersColor
				d.tracer.Visible = true
			else
				d.tracer.Visible = false
			end
		elseif d.tracer then
			d.tracer.Visible = false
		end
	end

	for plr in pairs(drawings) do
		if not seen[plr] then clearPlayer(plr) end
	end
end

function ESP.start()
	Services.RunService.RenderStepped:Connect(ESP.step)
	Services.Players.PlayerRemoving:Connect(clearPlayer)
end

return ESP
