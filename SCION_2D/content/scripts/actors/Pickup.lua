--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]
Pickup = S2D_Class("Pickup", Actor)

Pickup.Range = 14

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

Pickup.Kinds =
{
	Heart = { frame = 0, OnCollect = Heal },
	Rupee = { frame = 3, amount = 1, OnCollect = AddRupees },
	RupeeBlue = { frame = 3, amount = 5, tint = { 110, 170, 255 }, OnCollect = AddRupees },
	RupeeRed = { frame = 3, amount = 20, tint = { 255, 110, 110 }, OnCollect = AddRupees },
	Key = { frame = 4, amount = 1, OnCollect = AddKeys },
	Bomb = { frame = 5, amount = 4, OnCollect = AddBombs },
}

function Pickup:Init(params)
	params = params or {}
	Actor.Init(self, { entity = params.entity, team = "none" })
	self.kind = params.kind
	self.def = Pickup.Kinds[self.kind]
	ActorUtils.SetFrame(self.entity, self.def.frame, 0)
	if self.def.tint then
		ActorUtils.SetTint(self.entity, self.def.tint[1], self.def.tint[2], self.def.tint[3], 255)
	end
end

function Pickup:Collect()
	self.def.OnCollect(self.def)

	S2D_log("Picked up %s", self.kind)
	World.Remove(self)
end

function Pickup:Update(dt)
	if not gPlayer or gPlayer.bDead then
		return
	end

	if self:DistanceTo(gPlayer) < Pickup.Range then
		self:Collect()
	end
end

for kind in pairs(Pickup.Kinds) do
	World.RegisterFactory(kind, function(entity)
		return Pickup:Create({ entity = entity, kind = kind })
	end)
end
