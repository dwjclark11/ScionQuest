--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Pickup = S2D_Class("Pickup", Actor)

Pickup.Range = 14
Pickup.DropLifetime = 9
Pickup.BlinkStart = 6
Pickup.BlinkTime = 0.1

local function AddRupees(def)
	Inventory.AddRupees(def.amount)
end

local function AddKeys(def)
	Inventory.AddKeys(def.amount)
end

local function AddBombs(def)
	Inventory.AddBombs(def.amount)
end

local function Heal()
	gPlayer:Heal(2)
end

local function CanHeal()
	return gPlayer.health < gPlayer.maxHealth
end

local function CanAddKey()
	return Inventory.keys < Inventory.MaxKeys
end

local function CanAddBomb()
	return Inventory.bombs < Inventory.MaxBombs
end

local function AddHeartContainer()
	gPlayer:AddMaxHealth(2)
end

local function CanAddHeartContainer()
	return gPlayer.maxHealth < gPlayer.MaxHealthCount
end

local function UnlockItem(def)
	Items.Unlock(def.item)
end

local function AddArrows(def)
	Inventory.AddArrows(def.amount)
end

local function CanAddArrows()
	return Inventory.arrows < Inventory.MaxArrows
end

local function UnlockBow(def)
	Items.Unlock(def.item)
	Inventory.AddArrows(def.amount)
end

Pickup.Kinds =
{
	Heart = { frame = 0, OnCollect = Heal, CanCollect = CanHeal },
	Rupee = { frame = 3, amount = 1, OnCollect = AddRupees },
	RupeeBlue = { frame = 3, amount = 5, tint = { 110, 170, 255 }, OnCollect = AddRupees },
	RupeeRed = { frame = 3, amount = 20, tint = { 255, 110, 110 }, OnCollect = AddRupees },
	Key = { frame = 4, amount = 1, OnCollect = AddKeys, CanCollect = CanAddKey },
	Bomb = { frame = 5, amount = 4, OnCollect = AddBombs, CanCollect = CanAddBomb },
	HeartContainer = { frame = 0, tint = { 255, 210, 90 }, OnCollect = AddHeartContainer, CanCollect = CanAddHeartContainer },
	ItemBoomerang = { icon = "boomerang", item = "Boomerang", OnCollect = UnlockItem },
	Arrows = { icon = "arrows", amount = 5, OnCollect = AddArrows, CanCollect = CanAddArrows },
	ItemBow = { icon = "bow", item = "Bow", amount = 10, OnCollect = UnlockBow },
}

Pickup.GetIcon = function(def)
	if def.icon then
		local cell = ShopIcons.Cells[def.icon]
		return ShopIcons.Texture, cell.column, cell.row
	end
	return "hud_icons", def.frame, 0
end

function Pickup:Init(params)
	params = params or {}
	Actor.Init(self, { entity = params.entity, team = "none" })
	self.kind = params.kind
	self.def = Pickup.Kinds[self.kind]
	self.lifetime = params.lifetime
	self.bTransient = params.lifetime ~= nil
	self.age = 0

	local _, column, row = Pickup.GetIcon(self.def)
	ActorUtils.SetFrame(self.entity, column, row)

	if self.def.tint then
		ActorUtils.SetTint(self.entity, self.def.tint[1], self.def.tint[2], self.def.tint[3], 255)
	end
end

function Pickup:CanCollect()
	local canCollect = self.def.CanCollect
	return not canCollect or canCollect()
end

function Pickup:Collect()
	self.def.OnCollect(self.def)

	S2D_log("Picked up %s", self.kind)
	World.Remove(self)
end

function Pickup:UpdateLifetime(dt)
	if not self.lifetime then
		return true
	end

	self.age = self.age + dt
	if self.age >= self.lifetime then
		World.Remove(self)
		return false
	end

	if self.age >= Pickup.BlinkStart then
		local tint = self.def.tint or { 255, 255, 255 }
		local alpha = 255
		if math.floor(self.age / Pickup.BlinkTime) % 2 == 0 then
			alpha = 90
		end
		ActorUtils.SetTint(self.entity, tint[1], tint[2], tint[3], alpha)
	end
	return true
end

function Pickup:OnBoomerang()
	if self:CanCollect() and gPlayer and not gPlayer.bDead then
		self:Collect()
	end
end

function Pickup:Update(dt)
	if not self:UpdateLifetime(dt) then
		return
	end

	if not gPlayer or gPlayer.bDead then
		return
	end

	if self:DistanceTo(gPlayer) < Pickup.Range then
		self:Collect()
	end
end

Pickup.Spawn = function(kind, x, y)
	local def = Pickup.Kinds[kind]
	local entity = ActorUtils.CreateWorldSprite("hud_icons", 16, 16, def.frame, 0, 2, x - 8, y - 8)
	World.Add(Pickup:Create({ entity = entity, kind = kind, lifetime = Pickup.DropLifetime }))
end

for kind in pairs(Pickup.Kinds) do
	World.RegisterFactory(kind, function(entity)
		return Pickup:Create({ entity = entity, kind = kind })
	end)
end
