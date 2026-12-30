--[[
Copyright @ Jadeite Games Studios 2026 All Rights Reserved
--]]

ShopStand = S2D_Class("ShopStand", Actor)

ShopStand.Body = { x = 0, y = 0, width = 96, height = 16 }

local function Icon(name)
	local cell = ShopIcons.Cells[name]
	return { texture = ShopIcons.Texture, column = cell.column, row = cell.row }
end

ShopStand.Items =
{
	Heart =
	{
		pickup = "Heart",
		price = 10,
		title = "Heart",
		info = "Restores one heart.",
		icon = Icon("heart"),
	},
	Bomb =
	{
		pickup = "Bomb",
		price = 20,
		title = "Bombs",
		info = "Four bombs for cracked walls.",
		icon = Icon("bomb"),
	},
	Key =
	{
		pickup = "Key",
		price = 30,
		title = "Key",
		info = "Opens one locked door.",
		icon = Icon("key_small"),
	},
	HeartContainer =
	{
		pickup = "HeartContainer",
		price = 60,
		title = "Heart container",
		info = "Adds one heart to your health.",
		icon = Icon("heart_container"),
		bOnce = true,
	},
}

ShopStand.Shops =
{
	OverworldShop =
	{
		greeting = "Welcome!",
		items = { "Heart", { item = "Bomb", price = 15 }, "Key", "HeartContainer" },
	},
}

function ShopStand:Init(params)
	params = params or {}
	Actor.Init(self, { entity = params.entity, team = "none" })
	self.shop = ShopStand.Shops[params.shop]
	self.bInteractable = true
	self.sold = {}
end

function ShopStand:GetOffers()
	local offers = {}
	for _, entry in ipairs(self.shop.items) do
		local key = entry
		local price
		if type(entry) == "table" then
			key = entry.item
			price = entry.price
		end

		local def = ShopStand.Items[key]
		offers[#offers + 1] = { key = key, def = def, price = price or def.price }
	end
	return offers
end

function ShopStand:Buy(offer)
	if self.sold[offer.key] then
		return "Sold out."
	end

	local pickup = Pickup.Kinds[offer.def.pickup]
	if pickup.CanCollect and not pickup.CanCollect() then
		return "You cannot carry any more."
	end

	if not Inventory.SpendRupees(offer.price) then
		return "You do not have enough rupees."
	end

	pickup.OnCollect(pickup)
	if offer.def.bOnce then
		self:MarkSold(offer)
	end
	return "Thank you!"
end

function ShopStand:IsSold(offer)
	return self.sold[offer.key] == true
end

function ShopStand:MarkSold(offer)
	self.sold[offer.key] = true
	self:SetSaveFlag(offer.key)
end

function ShopStand:OnInteract(player)
	ShopWindow.Open(self)
	return true
end

function ShopStand:ApplySave()
	for _, offer in ipairs(self:GetOffers()) do
		if offer.def.bOnce and self:HasSaveFlag(offer.key) then
			self:MarkSold(offer)
		end
	end
end

for name in pairs(ShopStand.Shops) do
	World.RegisterFactory(name, function(entity)
		return ShopStand:Create({ entity = entity, shop = name })
	end)
end
