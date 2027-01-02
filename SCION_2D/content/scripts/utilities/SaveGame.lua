--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
SaveGame = {}

SaveGame.Path = "savegame.txt"
SaveGame.Fields = { "version", "health", "maxHealth", "rupees", "keys", "bombs", "arrows" }

local SetPrefixes <const> = { flag = "flags", item = "items" }

local function SortedNames(set)
	local names = {}
	for name in pairs(set) do
		names[#names + 1] = name
	end
	table.sort(names)
	return names
end


SaveGame.Defaults = function()
	return
	{
		version = 1, health = 6, maxHealth = 6, rupees = 0, keys = 0, bombs = 0, arrows = 0,
		flags = {}, items = Items.NewOwned(),
	}
end

SaveGame.data = SaveGame.Defaults()

SaveGame.Serialize = function()
	local lines = {}
	for _, field in ipairs(SaveGame.Fields) do
		lines[#lines + 1] = field .. "=" .. tostring(SaveGame.data[field])
	end

	for _, prefix in ipairs(SortedNames(SetPrefixes)) do
		for _, name in ipairs(SortedNames(SaveGame.data[SetPrefixes[prefix]])) do
			lines[#lines + 1] = prefix .. "." .. name .. "=1"
		end
	end
	lines[#lines + 1] = "selected=" .. SaveGame.data.selected

	return table.concat(lines, "\n") .. "\n"
end

SaveGame.Parse = function(text)
	local data = SaveGame.Defaults()
	for rawLine in string.gmatch(text, "[^\n]+") do
		local line = (string.gsub(rawLine, "\r", ""))
		local key, value = string.match(line, "^([^=]+)=(.*)$")
		if key then
			local prefix, name = string.match(key, "^(%a+)%.(.+)$")
			local field = SetPrefixes[prefix]
			if field then
				data[field][name] = true
			elseif key == "selected" then
				data.selected = value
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
	data.arrows = Inventory.arrows
	data.items = Items.CopyOwned()
	data.selected = Items.selected
end

SaveGame.Apply = function()
	local data = SaveGame.data
	gPlayer.maxHealth = data.maxHealth
	gPlayer.health = data.health
	Inventory.rupees = data.rupees
	Inventory.keys = data.keys
	Inventory.bombs = data.bombs
	Inventory.arrows = data.arrows
	Items.Restore(data.items, data.selected)
end

SaveGame.Save = function(bFullHealth)
	SaveGame.Capture()
	if bFullHealth then
		SaveGame.data.health = SaveGame.data.maxHealth
	end
	return Filesystem.write_file(SaveGame.Path, SaveGame.Serialize())
end

SaveGame.Load = function()
	if not Filesystem.file_exists(SaveGame.Path) then
		return false
	end

	SaveGame.data = SaveGame.Parse(Filesystem.read_file(SaveGame.Path))
	return true
end
