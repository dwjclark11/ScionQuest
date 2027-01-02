--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Items = {}

Items.Order =
{
	"Bomb",
	"Boomerang",
	"Bow",
}

Items.NewOwned = function()
	return {}
end

Items.owned = Items.NewOwned()
Items.selected = nil
Items.cooldown = 0

Items.Defs =
{
	Bomb =
	{
		title = "Bombs",
		info = "Blows up cracked walls.",
		icon = "bomb",
		cooldown = 0.3,
		Count = function() return Inventory.bombs end,
		CanUse = function() return Inventory.bombs > 0 end,
		Use = function(player)
			Inventory.UseBomb()
			Bomb.Place(player)
		end,
	},
	Boomerang =
	{
		title = "Boomerang",
		info = "Hurts foes and fetches pickups.",
		icon = "boomerang",
		cooldown = 0.1,
		CanUse = function() return Boomerang.active == nil end,
		Use = function(player) Boomerang.Throw(player) end,
	},
	Bow =
	{
		title = "Bow",
		info = "Shoots arrows.",
		icon = "bow",
		cooldown = 0.35,
		Count = function() return Inventory.arrows end,
		CanUse = function() return Inventory.arrows > 0 end,
		Use = function(player)
			Inventory.UseArrow()
			Arrow.Shoot(player)
		end,
	},
}

Items.CopyOwned = function()
	local copy = {}
	for name in pairs(Items.owned) do
		copy[name] = true
	end
	return copy
end

Items.Restore = function(owned, selected)
	Items.owned = Items.NewOwned()
	for name in pairs(owned) do
		if Items.Defs[name] then
			Items.owned[name] = true
		end
	end
	Items.selected = nil
	if Items.owned[selected] then
		Items.selected = selected
	else
		for _, name in ipairs(Items.Order) do
			if Items.owned[name] then
				Items.selected = name
				break
			end
		end
	end
end

Items.Owns = function(name)
	return Items.owned[name] == true
end

Items.Unlock = function(name)
	if Items.owned[name] then
		return
	end

	Items.owned[name] = true
	Items.selected = name
end

Items.Select = function(name)
	if not Items.Owns(name) then
		return false
	end

	Items.selected = name
	return true
end

Items.Use = function(player)
	local def = Items.Defs[Items.selected]
	if Items.cooldown > 0 or not Items.Owns(Items.selected) then
		S2D_warn("Cooling down item: %s", Items.selected)
		return false
	end

	if def.CanUse and not def.CanUse(player) then
		return false
	end

	def.Use(player)
	Items.cooldown = def.cooldown
	return true
end

Items.Update = function(dt)
	Items.cooldown = math.max(0, Items.cooldown - dt)
end
