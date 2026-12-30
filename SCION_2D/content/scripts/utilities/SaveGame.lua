--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
SaveGame = {}

SaveGame.Path = "savegame.txt"
SaveGame.Fields = { "version", "health", "maxHealth", "rupees", "keys", "bombs" }

SaveGame.Defaults = function()
	return { version = 1, health = 6, maxHealth = 6, rupees = 0, keys = 0, bombs = 0, flags = {} }
end

SaveGame.data = SaveGame.Defaults()

SaveGame.Serialize = function()
	local lines = {}
	for _, field in ipairs(SaveGame.Fields) do
		lines[#lines + 1] = field .. "=" .. tostring(SaveGame.data[field])
	end

	local names = {}
	for name in pairs(SaveGame.data.flags) do
		names[#names + 1] = name
	end
	table.sort(names)
	for _, name in ipairs(names) do
		lines[#lines + 1] = "flag." .. name .. "=1"
	end

	return table.concat(lines, "\n") .. "\n"
end

SaveGame.Parse = function(text)
	local data = SaveGame.Defaults()
	for rawLine in string.gmatch(text, "[^\n]+") do
		local line = (string.gsub(rawLine, "\r", ""))
		local key, value = string.match(line, "^([^=]+)=(.*)$")
		if key then
			local flagName = string.match(key, "^flag%.(.+)$")
			if flagName then
				data.flags[flagName] = true
			elseif type(data[key]) == "number" then
				data[key] = tonumber(value) or data[key]
			end
		end
	end
	return data
end

SaveGame.SetFlag = function(name)
	SaveGame.data.flags[name] = true
end

SaveGame.HasFlag = function(name)
	return SaveGame.data.flags[name] == true
end

SaveGame.Capture = function()
	local data = SaveGame.data
	data.health = gPlayer.health
	data.maxHealth = gPlayer.maxHealth
	data.rupees = Inventory.rupees
	data.keys = Inventory.keys
	data.bombs = Inventory.bombs
end

SaveGame.Apply = function()
	local data = SaveGame.data
	gPlayer.maxHealth = data.maxHealth
	gPlayer.health = data.health
	Inventory.rupees = data.rupees
	Inventory.keys = data.keys
	Inventory.bombs = data.bombs
end

SaveGame.Save = function()
	SaveGame.Capture()
	return Filesystem.write_file(SaveGame.Path, SaveGame.Serialize())
end

SaveGame.Load = function()
	if not Filesystem.file_exists(SaveGame.Path) then
		return false
	end

	SaveGame.data = SaveGame.Parse(Filesystem.read_file(SaveGame.Path))
	return true
end
