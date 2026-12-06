-- ui/Config.lua
-- Config create / overwrite / delete / autoload for Linoria SaveManager bridge

local HttpService = game:GetService("HttpService")

local Config = {
	Folder = "KasbahCheat",
	AutoLoadName = nil,
	Current = "default",
}

local function ensureFolder()
	if isfolder and not isfolder(Config.Folder) then
		makefolder(Config.Folder)
	end
end

local function path(name)
	return Config.Folder .. "/" .. name .. ".json"
end

function Config.list()
	ensureFolder()
	if not listfiles then return { "default" } end
	local out = {}
	for _, f in ipairs(listfiles(Config.Folder)) do
		local n = f:match("([^/\\]+)%.json$")
		if n then table.insert(out, n) end
	end
	if #out == 0 then table.insert(out, "default") end
	return out
end

function Config.save(name, data)
	ensureFolder()
	name = name or Config.Current or "default"
	Config.Current = name
	local payload = HttpService:JSONEncode(data)
	if writefile then
		writefile(path(name), payload)
	end
end

function Config.load(name)
	name = name or Config.Current or "default"
	Config.Current = name
	if not readfile or not isfile or not isfile(path(name)) then
		return nil
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(readfile(path(name)))
	end)
	if ok then return data end
	return nil
end

function Config.delete(name)
	name = name or Config.Current
	if not name then return end
	if isfile and isfile(path(name)) and delfile then
		delfile(path(name))
	end
	if Config.AutoLoadName == name then
		Config.AutoLoadName = nil
		Config.setAutoLoad(nil)
	end
end

function Config.setAutoLoad(name)
	Config.AutoLoadName = name
	ensureFolder()
	if writefile then
		if name then
			writefile(Config.Folder .. "/autoload.txt", name)
		elseif isfile and isfile(Config.Folder .. "/autoload.txt") and delfile then
			delfile(Config.Folder .. "/autoload.txt")
		end
	end
end

function Config.getAutoLoad()
	if Config.AutoLoadName then return Config.AutoLoadName end
	if readfile and isfile and isfile(Config.Folder .. "/autoload.txt") then
		local n = readfile(Config.Folder .. "/autoload.txt")
		Config.AutoLoadName = n
		return n
	end
	return nil
end

return Config
