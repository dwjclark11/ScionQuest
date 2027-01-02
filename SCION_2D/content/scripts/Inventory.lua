
Inventory = {}

Inventory.MaxRupees = 99
Inventory.MaxKeys = 9
Inventory.MaxBombs = 20
Inventory.MaxArrows = 30

Inventory.rupees = 0
Inventory.keys = 0
Inventory.bombs = 0
Inventory.arrows = 0


Inventory.AddRupees = function(amount)
	Inventory.rupees = math.min(Inventory.MaxRupees, Inventory.rupees + amount)
end

Inventory.AddKeys = function(amount)
	Inventory.keys = math.min(Inventory.MaxKeys, Inventory.keys + amount)
end

Inventory.AddBombs = function(amount)
	Inventory.bombs = math.min(Inventory.MaxBombs, Inventory.bombs + amount)
	Items.Unlock("Bomb")
end

Inventory.AddArrows = function(amount)
	Inventory.arrows = math.min(Inventory.MaxArrows, Inventory.arrows + amount)
end

Inventory.UseKey = function()
	if Inventory.keys <= 0 then
		return false
	end

	Inventory.keys = Inventory.keys - 1
	return true
end

Inventory.UseBomb = function()
	if Inventory.bombs <= 0 then
		return false
	end

	Inventory.bombs = Inventory.bombs - 1
	return true
end

Inventory.SpendRupees = function(amount)
	if Inventory.rupees < amount then
		return false
	end

	Inventory.rupees = Inventory.rupees - amount
	return true
end

Inventory.UseArrow = function()
	if Inventory.arrows <= 0 then
		return false
	end

	Inventory.arrows = Inventory.arrows - 1
	return true
end
