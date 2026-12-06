-- config/defaults.lua
return {
	SilentAim = {
		Enabled = false,
		FOV = 120,
		ShowFOV = true,
		FOVColor = { 255, 80, 80 },
		HitPart = "Head",
		HitChance = 100,
		IgnoreFOV = false,
		AutoFire = false,
		BindMode = "Always",
		-- unbound by default
	},
	Aimbot = {
		Enabled = false,
		FOV = 150,
		ShowFOV = true,
		FOVColor = { 80, 180, 255 },
		HitPart = "Head",
		Smoothing = 0.25,
		BindMode = "Hold",
		-- Right mouse default handled in code
	},
	ESP = {
		Enabled = false,
		Chams = true,
		ChamsColor = { 120, 200, 255 },
		ChamsFill = 0.55,
		Skeleton = true,
		SkeletonColor = { 255, 255, 255 },
		Tracers = true,
		TracersColor = { 255, 120, 120 },
	},
	Speed = {
		Enabled = false,
		Multiplier = 2,
		BindMode = "Toggle",
	},
	Fly = {
		Enabled = false,
		Speed = 50,
		BindMode = "Toggle",
	},
	NoRecoil = { Enabled = false },
	NoSpread = { Enabled = false },
}
